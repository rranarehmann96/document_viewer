import 'dart:io';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:excel/excel.dart';
import 'package:share_plus/share_plus.dart';

class ViewerController extends GetxController {
  final RxString filePath = ''.obs;
  final RxString fileName = ''.obs;
  final RxString fileType = ''.obs;
  final RxString docType = 'text'.obs; // 'text', 'docx'
  
  // 🆕 Excel multi-sheet support
  final RxList<String> excelSheets = <String>[].obs;
  final RxString excelSheetName = ''.obs;
  final RxList<String> excelHeaders = <String>[].obs;
  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;
  final RxBool showPdfViewer = false.obs;
  final RxBool showExcelViewer = false.obs;
  final RxBool showTextViewer = false.obs;
  final RxList<List<dynamic>> excelData = <List<dynamic>>[].obs;
  final RxString textContent = ''.obs;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadDocumentFromArguments();
    });
  }

  void loadDocumentFromArguments() {
    final arguments = Get.arguments;
    String path = '';
    if (arguments is String) {
      path = arguments;
    } else if (arguments is Map<String, dynamic>) {
      path = arguments['path'] ?? arguments['filePath'] ?? '';
    }
    if (path.isNotEmpty) {
      loadDocument(path);
    } else {
      errorMessage.value = 'No file path provided';
      isLoading.value = false;
    }
  }

  Future<void> loadDocument(String path) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      filePath.value = path;
      final file = File(path);
      if (!await file.exists()) {
        throw Exception('File not found: $path');
      }

      fileName.value = path.split('/').last;
      fileType.value = path.split('.').last.toLowerCase();
      
      switch (fileType.value) {
        case 'pdf':
          showPdfViewer.value = true;
          break;
        case 'xlsx':
        case 'xls':
          await _loadExcel(file);
          showExcelViewer.value = true;
          break;
        case 'doc':
        case 'docx':
        case 'txt':
          await _loadText(file);
          showTextViewer.value = true;
          break;
        default:
          errorMessage.value = 'Unsupported file type: ${fileType.value.toUpperCase()}';
      }
      
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // 🆕 Switch to different Excel sheet
  Future<void> switchSheet(String sheetName) async {
    try {
      isLoading.value = true;
      final file = File(filePath.value);
      final bytes = await file.readAsBytes();
      final excel = Excel.decodeBytes(bytes);
      
      if (excel.tables.containsKey(sheetName)) {
        final table = excel.tables[sheetName]!;
        excelSheetName.value = sheetName;
        
        // Reuse header detection logic
        int headerRowIndex = 0;
        for (int i = 0; i < math.min(table.maxRows, 5); i++) {
          final row = table.rows[i] ?? [];
          final nonEmptyCount = row.where((cell) => 
            cell?.value != null && 
            cell!.value.toString().trim().isNotEmpty
          ).length;
          
          if (nonEmptyCount >= 2) {
            headerRowIndex = i;
            break;
          }
        }
        
        final headerRow = table.rows[headerRowIndex] ?? [];
        final List<String> headers = [];
        for (int j = 0; j < math.min(headerRow.length, 20); j++) {
          final cell = headerRow[j];
          final cellValue = cell?.value?.toString() ?? '';
          headers.add(cellValue.trim().isEmpty ? 'Column ${j + 1}' : cellValue);
        }
        excelHeaders.value = headers;
        
        final maxDataRows = math.min(table.maxRows - headerRowIndex - 1, 1000);
        excelData.clear();
        for (int r = headerRowIndex + 1; r < headerRowIndex + 1 + maxDataRows; r++) {
          if (r >= table.maxRows) break;
          final row = table.rows[r] ?? [];
          final rowData = List.generate(
            math.min(row.length, headers.length), 
            (j) => row[j]?.value?.toString() ?? ''
          );
          if (rowData.any((cell) => cell.toString().trim().isNotEmpty)) {
            excelData.add(rowData);
          }
        }
      }
    } catch (e) {
      errorMessage.value = 'Failed to load sheet: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _loadExcel(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final excel = Excel.decodeBytes(bytes);
      
      if (excel.tables.isNotEmpty) {
        // 🆕 Populate all available sheets
        excelSheets.value = excel.tables.keys.toList();
        
        // 🆕 Load first sheet
        final firstSheetName = excelSheets.first;
        await switchSheet(firstSheetName);
      } else {
        throw Exception('No sheets found in Excel file');
      }
    } catch (e) {
      // 🆕 Better error messages
      if (e.toString().contains('FormatException')) {
        throw Exception('❌ Invalid Excel format. Try opening in Excel first.');
      } else if (e.toString().contains('Unsupported')) {
        throw Exception('❌ Excel version not supported. Use .xlsx format.');
      }
      throw Exception('Excel load failed: ${e.toString().split(':').last.trim()}');
    }
  }

  Future<void> _loadText(File file) async {
    try {
      final bytes = await file.readAsBytes();
      
      if (fileType.value == 'docx') {
        // 📄 Professional DOCX handling
        docType.value = 'docx';
        final zipSig = bytes.sublist(0, 4);
        if (bytes.length > 4 && zipSig[0] == 80 && zipSig[1] == 75 && zipSig[2] == 3 && zipSig[3] == 4) {
          // ZIP signature confirmed
          final sizeKB = (bytes.length / 1024).toStringAsFixed(1);
          textContent.value = '''
🗎 PROFESSIONAL DOCX VIEWER

📁 File: ${fileName.value}
📊 Size: $sizeKB KB
📋 Type: Microsoft Word Document (.docx)

✨ FEATURES:
• ZIP-compressed XML format detected
• Preview limited (full rendering needs dedicated viewer)
• Safe binary handling - no corruption

💡 TIP: For full editing, use Microsoft Word or Google Docs.

---
Content preview unavailable in basic mode.
''';
          return;
        } else {
          throw Exception('Invalid DOCX format');
        }
      } else {
        // TXT or legacy DOC
        docType.value = 'text';
        final length = bytes.length;
        final end = length < 500000 ? length : 500000;
        final content = utf8.decode(bytes.sublist(0, end), allowMalformed: true);
        textContent.value = content.isEmpty ? 'Empty file' : content;
      }
    } catch (e) {
      throw Exception('Document load failed: $e');
    }
  }

  @override
  void onClose() {
    super.onClose();
  }

  Future<void> shareFile() async {
    try {
await Share.shareXFiles([XFile(filePath.value!)], text: 'Document: ${fileName.value}');
    } catch (e) {
      errorMessage.value = 'Share failed: $e';
    }
  }

  @override
  void refresh() {
    loadDocument(filePath.value);
  }
}
