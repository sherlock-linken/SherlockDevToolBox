import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:desktop_drop/desktop_drop.dart';
import '../../viewmodels/adb_manager_view_model.dart';

/// APK安装组件
class ApkInstallWidget extends GetView<AdbManagerViewModel> {
  const ApkInstallWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // 标题
              Row(
                children: [
                  Icon(
                    Icons.install_mobile,
                    color: Colors.orange.shade600,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'APK安装',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // APK文件选择区域
              _buildApkFileSelector(),

              const SizedBox(height: 16),

              // 安装按钮和进度
              _buildInstallSection(),

              const SizedBox(height: 16),

              // 操作按钮区域
              _buildActionButtons(),

              const SizedBox(height: 16),

              // 帮助信息
              _buildHelpInfo(),
            ],
          ),
        ),
      ),
    );
  }

  /// 构建APK文件选择器
  Widget _buildApkFileSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'APK文件路径',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
          ),
        ),

        const SizedBox(height: 8),

        // 拖拽区域
        Obx(
          () => DropTarget(
            onDragDone: (detail) => _handleFileDrop(detail),
            child: Container(
              width: double.infinity,
              height: 120,
              decoration: BoxDecoration(
                border: Border.all(
                  color: controller.apkPath.value.isNotEmpty
                      ? Colors.green.shade300
                      : Colors.grey.shade300,
                  width: 2,
                  style: BorderStyle.solid,
                ),
                borderRadius: BorderRadius.circular(8),
                color: controller.apkPath.value.isNotEmpty
                    ? Colors.green.shade50
                    : Colors.grey.shade50,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: _selectApkFile,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          controller.apkPath.value.isNotEmpty
                              ? Icons.check_circle
                              : Icons.file_upload,
                          size: 32,
                          color: controller.apkPath.value.isNotEmpty
                              ? Colors.green.shade600
                              : Colors.grey.shade600,
                        ),

                        const SizedBox(height: 8),

                        if (controller.apkPath.value.isNotEmpty) ...[
                          Text(
                            '已选择文件:',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green.shade700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _getFileName(controller.apkPath.value),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.green.shade800,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ] else ...[
                          Text(
                            '拖拽APK文件到此处',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '或点击选择文件',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 8),

        // 文件路径输入框
        Obx(
          () => TextField(
            controller: TextEditingController(text: controller.apkPath.value),
            decoration: InputDecoration(
              labelText: '或直接输入APK文件路径',
              border: const OutlineInputBorder(),
              suffixIcon: controller.apkPath.value.isNotEmpty
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.copy, size: 18),
                          onPressed: () => _copyPath(controller.apkPath.value),
                          tooltip: '复制路径',
                        ),
                        IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () => controller.setApkPath(''),
                          tooltip: '清除路径',
                        ),
                      ],
                    )
                  : null,
            ),
            onChanged: controller.setApkPath,
            onSubmitted: controller.setApkPath,
          ),
        ),
      ],
    );
  }

  /// 构建安装区域
  Widget _buildInstallSection() {
    return Obx(() {
      final canInstall = controller.canInstallApk;
      final isLoading = controller.isLoading.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 安装按钮
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: canInstall && !isLoading
                  ? controller.installApk
                  : null,
              icon: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.install_mobile),
              label: Text(isLoading ? '正在安装...' : '安装APK'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade600,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey.shade300,
                disabledForegroundColor: Colors.grey.shade600,
              ),
            ),
          ),

          const SizedBox(height: 12),

          // 安装条件检查
          _buildInstallConditions(),
        ],
      );
    });
  }

  /// 构建安装条件检查
  Widget _buildInstallConditions() {
    return Obx(
      () => Column(
        children: [
          _buildConditionItem('✓ ADB路径已配置', controller.isAdbPathValid.value),
          _buildConditionItem(
            '✓ 设备已选择',
            controller.selectedDevice.value != null,
          ),
          _buildConditionItem(
            '✓ 设备在线',
            controller.selectedDevice.value?.isOnline ?? false,
          ),
          _buildConditionItem(
            '✓ APK文件已选择',
            controller.apkPath.value.trim().isNotEmpty,
          ),
        ],
      ),
    );
  }

  /// 构建条件项
  Widget _buildConditionItem(String text, bool isValid) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            isValid ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 16,
            color: isValid ? Colors.green.shade600 : Colors.grey.shade400,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: isValid ? Colors.green.shade700 : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  /// 构建操作按钮
  Widget _buildActionButtons() {
    return Obx(
      () => Row(
        children: [
          // 清除输入按钮
          Expanded(
            child: OutlinedButton.icon(
              onPressed: controller.isLoading.value
                  ? null
                  : controller.clearInputs,
              icon: const Icon(Icons.clear_all, size: 18),
              label: const Text('清除输入'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.grey.shade700,
              ),
            ),
          ),

          const SizedBox(width: 8),

          // 重启ADB服务按钮
          Expanded(
            child: OutlinedButton.icon(
              onPressed: controller.canPerformOperations
                  ? controller.restartAdbServer
                  : null,
              icon: const Icon(Icons.restart_alt, size: 18),
              label: const Text('重启ADB'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.blue.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 构建帮助信息
  Widget _buildHelpInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, size: 16, color: Colors.blue.shade600),
              const SizedBox(width: 8),
              Text(
                '安装提示',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.blue.shade800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '• 确保设备已启用USB调试\n'
            '• 首次连接需要在设备上确认调试授权\n'
            '• 安装可能需要在设备上确认权限',
            style: TextStyle(
              fontSize: 12,
              color: Colors.blue.shade700,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  /// 选择APK文件
  Future<void> _selectApkFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['apk'],
        dialogTitle: '选择APK文件',
      );

      if (result != null && result.files.isNotEmpty) {
        final filePath = result.files.first.path;
        if (filePath != null) {
          controller.setApkPath(filePath);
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

  /// 处理文件拖拽
  void _handleFileDrop(DropDoneDetails detail) {
    if (detail.files.isNotEmpty) {
      final file = detail.files.first;
      final filePath = file.path;

      // 检查文件扩展名
      if (filePath.toLowerCase().endsWith('.apk')) {
        controller.setApkPath(filePath);

        Get.snackbar(
          '文件已添加',
          '已选择APK文件: ${_getFileName(filePath)}',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade800,
          duration: const Duration(seconds: 2),
        );
      } else {
        Get.snackbar(
          '文件类型错误',
          '请选择APK文件',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade800,
        );
      }
    }
  }

  /// 获取文件名
  String _getFileName(String filePath) {
    // 处理不同平台的路径分隔符
    return filePath.split(RegExp(r'[/\\]')).last;
  }

  /// 复制路径
  void _copyPath(String path) {
    Clipboard.setData(ClipboardData(text: path));
    Get.snackbar(
      '已复制',
      '文件路径已复制到剪贴板',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green.shade100,
      colorText: Colors.green.shade800,
      duration: const Duration(seconds: 2),
    );
  }
}
