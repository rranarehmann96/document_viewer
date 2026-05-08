import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/modules/home/controllers/home_controller.dart';
import '../app/theme.dart';
import '../../app/modules/models/document_model.dart';

class PremiumFileCard extends StatelessWidget {
  final DocumentModel file;
  const PremiumFileCard({super.key, required this.file});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();
    final isSelected = controller.selectedPaths.contains(file.path);
    final gradient = _getFileGradient(file.type);

    return GestureDetector(
      onTap: () => controller.openFile(file),
      onLongPress: () => controller.enterSelection(file.path),
      child: AspectRatio(
        aspectRatio: 3, // 🔥 MORE COMPACT (file manager style)
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          transform: Matrix4.identity()..scale(isSelected ? 0.97 : 1.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: gradient,
            boxShadow: [
              BoxShadow(
                color: gradient.colors.last.withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: isSelected
                  ? Colors.white.withOpacity(0.5)
                  : Colors.transparent,
              width: 2,
            ),
          ),

          child: Stack(
            children: [
              Column(
                children: [
                  const SizedBox(height: 8), // 🔽 reduced

                  // 🔵 ICON
                  Center(
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.12,
                      height: MediaQuery.of(context).size.width * 0.12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withOpacity(0.15),
                            Colors.white.withOpacity(0.05),
                          ],
                        ),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        _getIcon(file.type),
                        color: Colors.white,
                        size: 26, // 🔽 reduced
                      ),
                    ),
                  ),

                  const Spacer(),

                  // 📄 TEXT
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          file.name.length > 20
                              ? '${file.name.substring(0, 20)}...'
                              : file.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13, // 🔽 reduced
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${file.type.toUpperCase()} • ${controller.formatSize(file.size)}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 10, // 🔽 reduced
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8), // 🔽 reduced
                ],
              ),

              // 🔘 MENU
              Positioned(
                top: 8,
                right: 8,
                child: PopupMenuButton(
                  icon: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.more_vert,
                      color: Colors.white70,
                      size: 16,
                    ),
                  ),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      onTap: () => controller.openFile(file),
                      child: const Row(
                        children: [
                          Icon(Icons.visibility),
                          SizedBox(width: 12),
                          Text('Open'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      onTap: () => controller.shareFile(file),
                      child: const Row(
                        children: [
                          Icon(Icons.share),
                          SizedBox(width: 12),
                          Text('Share'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      onTap: () => controller.convertToPdf(file),
                      child: const Row(
                        children: [
                          Icon(Icons.picture_as_pdf),
                          SizedBox(width: 12),
                          Text('Convert PDF'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      onTap: () => controller.removeFile(file),
                      child: const Row(
                        children: [
                          Icon(Icons.delete),
                          SizedBox(width: 12),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ✅ CHECKBOX
              if (controller.isSelectionMode.value)
                Positioned(
                  top: 6,
                  left: 6,
                  child: Obx(() => Checkbox(
                        value: controller.selectedPaths.contains(file.path),
                        onChanged: (v) =>
                            controller.toggleSelection(file.path),
                        activeColor: Colors.white,
                        checkColor: gradient.colors.first,
                      )),
                ),
            ],
          ),
        ),
      ),
    );
  }

  LinearGradient _getFileGradient(String type) {
    switch (type) {
      case 'pdf':
        return AppColors.pdfGradient;
      case 'doc':
      case 'docx':
        return AppColors.docGradient;
      case 'xls':
      case 'xlsx':
        return AppColors.xlsGradient;
      case 'ppt':
      case 'pptx':
        return AppColors.pptGradient;
      default:
        return AppColors.primaryGradient;
    }
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow;
      default:
        return Icons.insert_drive_file;
    }
  }
}