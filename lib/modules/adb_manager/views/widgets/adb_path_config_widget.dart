import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import '../../viewmodels/adb_manager_view_model.dart';

/// ADB路径配置组件
class AdbPathConfigWidget extends GetView<AdbManagerViewModel> {
  const AdbPathConfigWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题
            Row(
              children: [
                Icon(Icons.settings, color: Colors.blue.shade600, size: 20),
                const SizedBox(width: 8),
                Text(
                  'ADB路径配置',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // ADB路径输入区域
            Row(
              children: [
                // 路径输入框
                Expanded(
                  child: Obx(
                    () => TextField(
                      controller: TextEditingController(
                        text: controller.adbPath.value,
                      ),
                      decoration: InputDecoration(
                        labelText: 'ADB可执行文件路径',
                        hintText: '请输入或选择ADB可执行文件路径',
                        border: const OutlineInputBorder(),
                        prefixIcon: Icon(
                          controller.isAdbPathValid.value
                              ? Icons.check_circle
                              : Icons.error,
                          color: controller.isAdbPathValid.value
                              ? Colors.green
                              : Colors.red,
                        ),
                        suffixIcon: controller.adbPath.value.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  controller.setCustomAdbPath('');
                                },
                              )
                            : null,
                      ),
                      onChanged: (value) {
                        // 实时验证路径
                        if (value.trim().isNotEmpty) {
                          controller.setCustomAdbPath(value);
                        }
                      },
                      onSubmitted: (value) {
                        if (value.trim().isNotEmpty) {
                          controller.setCustomAdbPath(value);
                        }
                      },
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // 浏览文件按钮
                Obx(
                  () => ElevatedButton.icon(
                    onPressed: controller.isLoading.value
                        ? null
                        : _selectAdbFile,
                    icon: const Icon(Icons.folder_open, size: 18),
                    label: const Text('浏览'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade600,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // 自动检测按钮
                Obx(
                  () => ElevatedButton.icon(
                    onPressed: controller.isLoading.value
                        ? null
                        : controller.detectAdbPath,
                    icon: controller.isLoading.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.search, size: 18),
                    label: const Text('自动检测'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade600,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 状态显示区域
            Obx(
              () => Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _getStatusBackgroundColor(),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _getStatusBorderColor(), width: 1),
                ),
                child: Row(
                  children: [
                    Icon(
                      _getStatusIcon(),
                      color: _getStatusIconColor(),
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        controller.currentStatusText,
                        style: TextStyle(
                          color: _getStatusTextColor(),
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (controller.isLoading.value)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                  ],
                ),
              ),
            ),

            // 帮助文本
            const SizedBox(height: 8),
            Text(
              '提示：ADB通常位于Android SDK的platform-tools目录中',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  /// 选择ADB文件
  Future<void> _selectAdbFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        dialogTitle: '选择ADB可执行文件',
      );

      if (result != null && result.files.isNotEmpty) {
        final filePath = result.files.first.path;
        if (filePath != null) {
          await controller.setCustomAdbPath(filePath);
        }
      }
    } catch (e) {
      Get.snackbar(
        '错误',
        '选择文件时发生错误: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade800,
      );
    }
  }

  /// 获取状态背景颜色
  Color _getStatusBackgroundColor() {
    if (controller.hasError.value) {
      return Colors.red.shade50;
    } else if (controller.isAdbPathValid.value) {
      return Colors.green.shade50;
    } else if (controller.isLoading.value) {
      return Colors.blue.shade50;
    } else {
      return Colors.grey.shade100;
    }
  }

  /// 获取状态边框颜色
  Color _getStatusBorderColor() {
    if (controller.hasError.value) {
      return Colors.red.shade200;
    } else if (controller.isAdbPathValid.value) {
      return Colors.green.shade200;
    } else if (controller.isLoading.value) {
      return Colors.blue.shade200;
    } else {
      return Colors.grey.shade300;
    }
  }

  /// 获取状态图标
  IconData _getStatusIcon() {
    if (controller.hasError.value) {
      return Icons.error;
    } else if (controller.isAdbPathValid.value) {
      return Icons.check_circle;
    } else if (controller.isLoading.value) {
      return Icons.hourglass_empty;
    } else {
      return Icons.info;
    }
  }

  /// 获取状态图标颜色
  Color _getStatusIconColor() {
    if (controller.hasError.value) {
      return Colors.red.shade600;
    } else if (controller.isAdbPathValid.value) {
      return Colors.green.shade600;
    } else if (controller.isLoading.value) {
      return Colors.blue.shade600;
    } else {
      return Colors.grey.shade600;
    }
  }

  /// 获取状态文本颜色
  Color _getStatusTextColor() {
    if (controller.hasError.value) {
      return Colors.red.shade800;
    } else if (controller.isAdbPathValid.value) {
      return Colors.green.shade800;
    } else if (controller.isLoading.value) {
      return Colors.blue.shade800;
    } else {
      return Colors.grey.shade800;
    }
  }
}
