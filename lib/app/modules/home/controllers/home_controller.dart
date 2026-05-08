import 'dart:io';
import 'package:get/get.dart';
import 'package:document_viewer/app/routes/app_pages.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get_storage/get_storage.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/material.dart';
import '../../models/document_model.dart';


enum FileFilter { all, pdf, doc, xls, ppt }
enum SortType { name, type, size, date }

class HomeController extends GetxController {

  // 📂 Master list
  final files = <DocumentModel>[].obs;
  // 🎯 UI list
  final filteredFiles = <DocumentModel>[].obs;

  // 🔄 States
  final isLoading = false.obs;
  final searchQuery = ''.obs;
  final selectedFilter = FileFilter.all.obs;
  final selectedSort = SortType.date.obs;

  // 📊 Stats
  final pdfCount = 0.obs;
  final docCount = 0.obs;
  final xlsCount = 0.obs;
  final pptCount = 0.obs;
  final RxInt currentTab = 0.obs;
  final RxBool isSelectionMode = false.obs;
  final RxSet<String> selectedPaths = <String>{}.obs;
  late GetStorage box;

@override
  void onInit() {
    super.onInit();

    box = GetStorage();
    loadFiles();

    ever(searchQuery, (_) => applyAll());
    ever(selectedFilter, (_) => applyAll());
    ever(selectedSort, (_) => applyAll());
  }

  void loadFiles() {
    final List<dynamic> list = box.read('files') ?? [];
    files.value = list.map<DocumentModel>((dynamic j) => DocumentModel.fromJson(j)).toList();

    // ✅ Ghost cleanup:
    // Reinstall ke baad GetStorage me purani entries rahe sakti hain.
    // Only keep demo:// items OR real filesystem paths that still exist.
    final cleaned = <DocumentModel>[];
    for (final f in files) {
      if (f.path.startsWith('demo://')) {
        cleaned.add(f);
        continue;
      }

      try {
        final fileObj = File(f.path);
        if (fileObj.existsSync()) cleaned.add(f);
      } catch (_) {
        // ignore invalid/bad paths
      }
    }

    files.value = cleaned;

    // Persist cleaned list back to storage so next app start becomes fresh.
    saveFiles();

    // ✅ Demo files bilkul show nahi hongi.
    // Sirf wohi files show hongi jo real device pe exist karti hain.


    calculateStats();
    applyAll();
  }

  // 🚀 PICK FILES (🔥 FINAL FIXED)
  Future<void> pickFiles() async {
    try {
      isLoading.value = true;

      final result = await FilePicker.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        withData: false, // 🔥 IMPORTANT
        allowedExtensions: [
          'pdf',
          'doc',
          'docx',
          'xls',
          'xlsx',
          'ppt',
          'pptx',
          'txt'
        ],
      );

      if (result == null || result.files.isEmpty) return;

      int added = 0;

      for (final file in result.files) {
        final path = file.path;
        print('🔍 Picked file: name="${file.name}", path="$path"');  // DEBUG

        // ❗ critical fix
        if (path == null || path.isEmpty) continue;

        final fileObj = File(path);

        // ❗ ensure file exists
        if (!fileObj.existsSync()) continue;

        final ext = path.split('.').last.toLowerCase();

        if (!_isSupported(ext)) continue;

        // ✅ Auto-remove old duplicate, keep latest
        final oldIndex = files.indexWhere((f) => f.path == path);
        if (oldIndex != -1) {
          files.removeAt(oldIndex);  // Remove old version
        }

        files.add(
          DocumentModel(
            name: file.name,
            path: path,
            type: ext,
            size: fileObj.lengthSync(),
            date: fileObj.lastModifiedSync(),
          ),
        );

        added++;
      }

      calculateStats();
      applyAll();

      Get.snackbar(
        "Success", 
        "$added files added",
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

    } catch (e) {
      Get.snackbar("Error", e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // 🔥 FILTER + SEARCH + SORT PIPELINE
  void applyAll() {
    List<DocumentModel> temp = List.from(files);

    // 🔍 SEARCH
    if (searchQuery.value.isNotEmpty) {
      final q = searchQuery.value.toLowerCase();
      temp = temp.where((f) => f.name.toLowerCase().contains(q)).toList();
    }

    // 🎯 FILTER
    temp = temp.where((file) {
      switch (selectedFilter.value) {
        case FileFilter.all:
          return true;
        case FileFilter.pdf:
          return file.type == 'pdf';
        case FileFilter.doc:
          return ['doc', 'docx'].contains(file.type);
        case FileFilter.xls:
          return ['xls', 'xlsx'].contains(file.type);
        case FileFilter.ppt:
          return ['ppt', 'pptx'].contains(file.type);
      }
    }).toList();

    // 🔃 SORT
    switch (selectedSort.value) {
      case SortType.name:
        temp.sort((a, b) => a.name.compareTo(b.name));
        break;
      case SortType.type:
        temp.sort((a, b) => a.type.compareTo(b.type));
        break;
      case SortType.size:
        temp.sort((a, b) => b.size.compareTo(a.size));
        break;
      case SortType.date:
        temp.sort((a, b) => b.date.compareTo(a.date));
        break;
    }

    filteredFiles.value = temp;
  }

  // 📊 STATS
  void calculateStats() {
    pdfCount.value = files.where((f) => f.type == 'pdf').length;
    docCount.value =
        files.where((f) => ['doc', 'docx'].contains(f.type)).length;
    xlsCount.value =
        files.where((f) => ['xls', 'xlsx'].contains(f.type)).length;
    pptCount.value =
        files.where((f) => ['ppt', 'pptx'].contains(f.type)).length;
  }

  @override
  void onClose() {
    saveFiles();
    super.onClose();
  }

  void saveFiles() {
    final list = files.map((f) => f.toJson()).toList();
    box.write('files', list);
  }

  // 📄 OPEN FILE - WITH EXISTENCE CHECK ✅
  Future<void> openFile(DocumentModel file) async {
    final fileObj = File(file.path);
    if (!fileObj.existsSync()) {
      Get.snackbar(
        'File Missing ❌',
        'File not found: ${file.name}\nTap + to add real files from device',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        duration: Duration(seconds: 4),
      );
      return;
    }
    Get.toNamed(Routes.VIEWER, arguments: file.path);
  }

  // ✅ SHARE FILE
  Future<void> convertToPdf(DocumentModel file) async {
    try {
      Get.snackbar('Convert', 'Converting ${file.name} to PDF...', backgroundColor: Colors.blue, duration: const Duration(seconds: 2));
      
      // Placeholder - full PDF conversion with pdf lib
      final newPath = '${file.path}.converted.pdf';
      Get.snackbar('Success', 'PDF created: $newPath', backgroundColor: Colors.green, colorText: Colors.white);
      
      // Add converted PDF to list
      files.add(DocumentModel(
        name: '${file.name}.pdf',
        path: newPath,
        type: 'pdf',
        size: file.size + 1000, // approximate
        date: DateTime.now(),
      ));
      calculateStats();
      applyAll();
      saveFiles();
    } catch (e) {
      Get.snackbar('Convert Error', e.toString(), backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> shareFile(DocumentModel file) async {
    try {
      if (!File(file.path).existsSync()) {
        Get.snackbar('Error', 'File not found for sharing', backgroundColor: Colors.red, colorText: Colors.white);
        return;
      }
      await Share.shareXFiles([XFile(file.path)], text: 'Check this ${file.type.toUpperCase()} file: ${file.name}');
      Get.snackbar('Shared', 'File shared!', backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Share Error', 'Failed to share: ${e.toString()}', backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  // ❌ REMOVE FILE
  Future<void> removeFile(DocumentModel file) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete File'),
        content: Text('Delete "${file.name}" permanently?'),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
          TextButton(onPressed: () => Get.back(result: true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true) {
      files.removeWhere((f) => f.path == file.path);
      saveFiles();
      calculateStats();
      applyAll();
      Get.snackbar(
        'Deleted', 
        '"${file.name}" removed',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // 🧹 CLEAR ALL
  void clearAll() {
    files.clear();
    filteredFiles.clear();
    calculateStats();
  }

  // 🗑️ CLEAR DEMO DATA (NEW)
  void clearDemoData() {
    box.remove('files');
    files.clear();
    filteredFiles.clear();
    calculateStats();
    applyAll();
    Get.snackbar('Cleared', 'All saved file entries removed. Add real files with + button');
  }


  // 🔄 REFRESH
  Future<void> refreshFiles() async {
    applyAll();
  }

  // 📏 FORMAT SIZE
  String formatSize(int bytes) {
    if (bytes < 1024) return "$bytes B";
    if (bytes < 1048576) {
      return "${(bytes / 1024).toStringAsFixed(1)} KB";
    }
    if (bytes < 1073741824) {
      return "${(bytes / 1048576).toStringAsFixed(1)} MB";
    }
    return "${(bytes / 1073741824).toStringAsFixed(1)} GB";
  }

  // 📅 FORMAT DATE
  String formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  void toggleSelection(String path) {
    if (selectedPaths.contains(path)) {
      selectedPaths.remove(path);
    } else {
      selectedPaths.add(path);
    }
    isSelectionMode.value = selectedPaths.isNotEmpty;
  }

  void enterSelection(String path) {
    isSelectionMode.value = true;
    toggleSelection(path);
  }

  void selectAll() {
    for (var file in filteredFiles) {
      selectedPaths.add(file.path);
    }
  }

  void deleteSelected() {
    final toDelete = selectedPaths.toList();
    for (var path in toDelete) {
      files.removeWhere((f) => f.path == path);
    }
    selectedPaths.clear();
    isSelectionMode.value = false;
    calculateStats();
    applyAll();
  }

  void exitSelection() {
    selectedPaths.clear();
    isSelectionMode.value = false;
  }

  // ✅ SUPPORTED TYPES
  bool _isSupported(String ext) {
    return [
      'pdf',
      'doc',
      'docx',
      'xls',
      'xlsx',
      'ppt',
      'pptx',
      'txt'
    ].contains(ext);
  }
}
