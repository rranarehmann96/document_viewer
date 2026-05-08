import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../../../../../app/extensions.dart';
import '../controllers/viewer_controller.dart';

class ViewerView extends GetView<ViewerController> {
  const ViewerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.cs.surface,
      appBar: AppBar(
        backgroundColor: context.cs.surface,
        elevation: 0,
        title: Obx(() => Text(
          controller.fileName.value.isEmpty 
            ? 'Document Viewer' 
            : controller.fileName.value,
          style: const TextStyle(color: Colors.white, fontSize: 18),
        )),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: controller.refresh,
          ),
          IconButton(
            icon: const Icon(Icons.ios_share, color: Colors.white),
            onPressed: controller.shareFile,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.hourglass_empty, size: 80, color: Colors.blue),
                const SizedBox(height: 16),
                const CircularProgressIndicator(color: Colors.blue),
                const SizedBox(height: 16),
                const Text('Loading document...', style: TextStyle(color: Colors.white)),
              ],
            ),
          );
        }
        if (controller.errorMessage.value.isNotEmpty) {
          return _errorScreen(context);
        }

        if (controller.showPdfViewer.value) {
          return SfPdfViewer.file(
            File(controller.filePath.value),
            canShowScrollHead: true,
            canShowScrollStatus: true,
          );
        } else if (controller.showExcelViewer.value) {
          return _excelViewer(context);
        } else if (controller.showTextViewer.value) {
          return _textViewer(context);
        }

        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.help_outline, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('File type not supported yet', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back'),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _errorScreen(BuildContext context) {
    return Container(
      color: context.cs.surface,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 80, color: context.cs.error),
              const SizedBox(height: 24),
              Obx(() => Text(
                controller.errorMessage.value,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 16),
              )),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: controller.refresh,
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.cs.primary,
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => Get.back(),
                icon: Icon(Icons.arrow_back, color: context.cs.onSurfaceVariant),
                label: Text('Back to list', style: TextStyle(color: context.cs.onSurfaceVariant)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _excelViewer(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          color: context.cs.surfaceContainerHighest,
          child: Row(
            children: [
              Icon(Icons.table_chart, color: context.cs.secondary, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() => SizedBox(
                      width: double.infinity,
                      child: DropdownButtonFormField<String>(
                        initialValue: controller.excelSheetName.value.isEmpty 
                            ? null 
                            : controller.excelSheetName.value,
                        hint: const Text('Select Sheet', 
                            style: TextStyle(color: Colors.white70)),
                        icon: const Icon(Icons.keyboard_arrow_down, 
                            color: Colors.white70),
                        dropdownColor: context.cs.surfaceContainerHighest,
                        style: const TextStyle(color: Colors.white),
                        items: controller.excelSheets.map((sheet) {
                          return DropdownMenuItem(
                            value: sheet,
                            child: Text(sheet, 
                                style: const TextStyle(color: Colors.white)),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            controller.switchSheet(value);
                          }
                        },
                      ),
                    )),
                    const SizedBox(height: 8),
                    Obx(() => Text(
                      '${controller.excelData.length} rows • ${controller.excelHeaders.length} columns',
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    )),
                  ],
                ),
              ),
              const Icon(Icons.download, color: Colors.white70),
            ],
          ),
        ),
        Expanded(
          child: controller.excelData.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.table_chart_outlined, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('No Excel data found', style: TextStyle(color: Colors.white70)),
                  ],
                ),
              )
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  padding: const EdgeInsets.all(8),
                  child: Obx(() {
                    List<DataRow> rows = [];
                    
                    List<DataCell> headerCells = controller.excelHeaders.asMap().entries.map((entry) {
                      return DataCell(
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: context.cs.primary,
                            border: Border.all(color: Colors.grey.shade600),
                          ),
                          child: Text(
                            entry.value.isEmpty ? 'Col ${entry.key + 1}' : entry.value,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      );
                    }).toList();
                    
                    rows.add(DataRow(cells: headerCells));
                    
                    for (int i = 0; i < controller.excelData.length && i < 100; i++) {
                      final row = controller.excelData[i];
                      final numCols = controller.excelHeaders.length;
                      List<DataCell> cells = List.generate(numCols, (j) {
                        String cellValue = '';
                        if (j < row.length && row[j] != null) {
                          cellValue = row[j].toString();
                        }
                        return DataCell(
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: i % 2 == 0 
                                  ? context.cs.surfaceContainerHighest 
                                  : context.cs.surfaceContainerHighest.withValues(alpha: 0.8),
                              border: Border.all(color: Colors.grey.shade700),
                            ),
                            child: Text(
                              cellValue.isEmpty ? '' : cellValue,
                              style: const TextStyle(color: Colors.white, fontSize: 12),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        );
                      });
                      rows.add(DataRow(cells: cells));
                    }
                    
                    return DataTable(
                      headingRowColor: WidgetStateProperty.all(context.cs.primary),
                      dataRowMinHeight: 45,
                      dataRowMaxHeight: 45,
                      columns: List.generate(
                        controller.excelHeaders.length,
                        (index) => const DataColumn(label: SizedBox.shrink()),
                      ),
                      rows: rows,
                      horizontalMargin: 0,
                      columnSpacing: 0,
                      border: TableBorder.all(color: Colors.grey.shade700, width: 1),
                      headingRowHeight: 50,
                    );
                  }),
                ),
              ),
        ),
      ],
    );
  }

  Widget _textViewer(BuildContext context) {
    return Container(
      color: context.cs.surface,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: context.cs.surfaceContainerHighest,
            child: Row(
              children: [
                Obx(() => Icon(
                  controller.docType.value == 'docx' 
                    ? Icons.description_outlined 
                    : Icons.description,
                  color: controller.docType.value == 'docx' 
                    ? Colors.blue.shade300 
                    : Colors.blue,
                  size: 24,
                )),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(() => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.docType.value == 'docx' ? 'DOCX Document' : 'Text Document',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        controller.textContent.value.length > 1000 
                          ? '${(controller.textContent.value.length / 1000).toStringAsFixed(1)} KB'
                          : '${controller.textContent.value.length} characters',
                        style: const TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  )),
                ),
                const Icon(Icons.content_copy, color: Colors.white70),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Obx(() => SelectableText(
                controller.textContent.value.isEmpty 
                  ? 'No content available'
                  : controller.textContent.value,
                style: const TextStyle(
                  fontSize: 16.0,
                  fontFamily: 'serif',
                  color: Colors.white,
                  height: 1.4,
                ),
                toolbarOptions: const ToolbarOptions(
                  copy: true,
                  selectAll: true,
                ),
              )),
            ),
          ),
        ],
      ),
    );
  }
}

