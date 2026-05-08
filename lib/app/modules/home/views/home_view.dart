import '../../../../widgets/file_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../app/extensions.dart';
import '../controllers/home_controller.dart';
// import '../../../../widgets/file_card.dart'; // Temporarily disabled due to DocumentModel conflict

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.cs.surface,
      appBar: AppBar(
        backgroundColor: context.cs.surface,
        elevation: 0,
        title: Obx(() => Text(
          controller.isSelectionMode.value 
            ? '${controller.selectedPaths.length} selected' 
            : 'Document Viewer',
          style: const TextStyle(color: Colors.white),
        )),
        centerTitle: true,
        actions: [
          Obx(() => Row(
            children: controller.isSelectionMode.value 
              ? [
                  IconButton(
                    icon: const Icon(Icons.select_all_outlined),
                    onPressed: controller.selectAll,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: controller.deleteSelected,
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: controller.exitSelection,
                  ),
                ]
              : <Widget>[],
          )),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _searchBar(context),
            _filterRow(context),
            _stats(context),
            Expanded(
              child: _fileGrid(context),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: controller.pickFiles,
        backgroundColor: context.cs.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Files', style: TextStyle(color: Colors.white)),
      ),
      );
  }

  Widget _searchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        onChanged: (v) => controller.searchQuery.value = v,
        style: TextStyle(color: context.cs.onSurface),
        decoration: InputDecoration(
          hintText: "Search your documents...",
          hintStyle: TextStyle(color: context.cs.onSurfaceVariant),
          prefixIcon: Icon(Icons.search, color: context.cs.onSurfaceVariant),
          filled: true,
          fillColor: context.cs.surfaceContainerHighest,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _filterRow(BuildContext context) {
    return Obx(() => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: FileFilter.values.map((filter) {
                      final selected = controller.selectedFilter.value == filter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(filter.name.toUpperCase()),
                          selected: selected,
                          onSelected: (_) => controller.selectedFilter.value = filter,
                          selectedColor: context.cs.primary,
                          backgroundColor: context.cs.surfaceContainerHighest,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : context.cs.onSurfaceVariant),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              PopupMenuButton(
                color: context.cs.surfaceContainerHighest,
                icon: const Icon(Icons.sort, color: Colors.white),
                onSelected: (value) => controller.selectedSort.value = value,
                itemBuilder: (context) => [
                  const PopupMenuItem(value: SortType.name, child: Text("Name")),
                  const PopupMenuItem(value: SortType.type, child: Text("Type")),
                  const PopupMenuItem(value: SortType.size, child: Text("Size")),
                  const PopupMenuItem(value: SortType.date, child: Text("Date")),
                ],
              )
            ],
          ),
        ));
  }

  Widget _stats(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Obx(() => Row(
            children: [
              _stat(Icons.picture_as_pdf, controller.pdfCount.value, context.cs.error),
              _stat(Icons.description, controller.docCount.value, context.cs.primary),
              _stat(Icons.table_chart, controller.xlsCount.value, context.cs.secondary),
              _stat(Icons.slideshow, controller.pptCount.value, context.cs.tertiary),
            ],
          )),
    );
  }

  Widget _stat(IconData icon, int count, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 5),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withValues(alpha: 0.2), color.withValues(alpha: 0.1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              "$count",
              style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Text("Files", style: TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _fileGrid(BuildContext context) {
    return Obx(() => controller.filteredFiles.isEmpty 
      ? _emptyState(context)
        : ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          itemCount: controller.filteredFiles.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final file = controller.filteredFiles[index];
            return PremiumFileCard(file: file);
          },
        )
    );
  }

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 360.0),
            duration: const Duration(seconds: 3),
            builder: (context, angle, child) {
              return Transform.rotate(
                angle: angle * 3.14159 / 180,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [context.cs.onSurfaceVariant.withValues(alpha: 0.3), Colors.transparent],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.folder_open,
                    size: 90,
                    color: context.cs.onSurfaceVariant,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          Text(
            "No Documents Yet",
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            "Add PDF, Word, Excel or PowerPoint files to get started",
            style: TextStyle(color: context.cs.onSurfaceVariant, fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: controller.clearDemoData,
            icon: const Icon(Icons.cleaning_services),
            label: const Text('Clear Demo Files'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  IconData _icon(String type) {
    switch (type) {
      case 'pdf':
        return Icons.picture_as_pdf_rounded;
      case 'doc':
      case 'docx':
        return Icons.description_rounded;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart_rounded;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow_rounded;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  Color _color(BuildContext context, String type) {
    switch (type) {
      case 'pdf':
        return context.cs.error;
      case 'doc':
      case 'docx':
        return context.cs.primary;
      case 'xls':
      case 'xlsx':
        return context.cs.secondary;
      case 'ppt':
      case 'pptx':
        return context.cs.tertiary;
      default:
        return context.cs.outlineVariant;
    }
  }
}

