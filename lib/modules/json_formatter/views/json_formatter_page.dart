import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../controllers/json_formatter_controller.dart';
import '../../../core/constants/app_constants.dart';

/// JSON格式化页面
class JsonFormatterPage extends GetView<JsonFormatterController> {
  const JsonFormatterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('JSON格式化'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 字符限制配置区域
            _buildCharacterLimitConfig(context),
            const SizedBox(height: AppConstants.defaultPadding),

            // 主要布局区域：左右文本框 + 中间按钮
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 左侧输入区域
                  Expanded(flex: 2, child: _buildInputSection(context)),

                  const SizedBox(width: AppConstants.defaultPadding),

                  // 中间按钮区域
                  _buildCenterButtonColumn(context),

                  const SizedBox(width: AppConstants.defaultPadding),

                  // 右侧输出区域
                  Expanded(flex: 2, child: _buildOutputSection(context)),
                ],
              ),
            ),

            const SizedBox(height: AppConstants.smallPadding),

            // 状态栏
            _buildStatusBar(context),
          ],
        ),
      ),
    );
  }

  /// 构建字符限制配置区域
  Widget _buildCharacterLimitConfig(BuildContext context) {
    return Row(
      children: [
        Text(
          '每行字符限制：',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(width: AppConstants.smallPadding),
        SizedBox(
          width: 80,
          child: Obx(
            () => TextField(
              controller:
                  TextEditingController(
                      text: controller.characterLimit.value.toString(),
                    )
                    ..selection = TextSelection.collapsed(
                      offset: controller.characterLimit.value.toString().length,
                    ),
              onChanged: (value) {
                final limit = int.tryParse(value);
                if (limit != null && limit > 0) {
                  controller.setCharacterLimit(limit);
                }
              },
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
                isDense: true,
              ),
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ),
        const SizedBox(width: AppConstants.smallPadding),
        Text('字符', style: Theme.of(context).textTheme.bodySmall),
        const Spacer(),
        Obx(
          () => Text(
            controller.statusText,
            style: TextStyle(color: _getStatusTextColor(context), fontSize: 12),
          ),
        ),
      ],
    );
  }

  /// 构建中间按钮列
  Widget _buildCenterButtonColumn(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // 格式化按钮
        Obx(
          () => SizedBox(
            width: 120,
            child: ElevatedButton.icon(
              onPressed: controller.canPerformAction
                  ? controller.formatJson
                  : null,
              icon: controller.isLoading.value
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_fix_high, size: 18),
              label: Text(controller.isLoading.value ? '处理中...' : '格式化'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),

        const SizedBox(height: AppConstants.smallPadding),

        // 压缩按钮
        Obx(
          () => SizedBox(
            width: 120,
            child: ElevatedButton.icon(
              onPressed: controller.canPerformAction
                  ? controller.compactJson
                  : null,
              icon: const Icon(Icons.compress, size: 18),
              label: const Text('压缩'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),

        const SizedBox(height: AppConstants.smallPadding),

        // 验证按钮
        Obx(
          () => SizedBox(
            width: 120,
            child: ElevatedButton.icon(
              onPressed: controller.canPerformAction
                  ? controller.validateJson
                  : null,
              icon: const Icon(Icons.check_circle_outline, size: 18),
              label: const Text('验证'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),

        const SizedBox(height: AppConstants.defaultPadding),

        // 清除按钮
        Obx(
          () => SizedBox(
            width: 120,
            child: TextButton.icon(
              onPressed: controller.inputText.value.isNotEmpty
                  ? controller.clearInput
                  : null,
              icon: const Icon(Icons.clear, size: 18),
              label: const Text('清除'),
              style: TextButton.styleFrom(foregroundColor: Colors.grey[600]),
            ),
          ),
        ),

        const SizedBox(height: AppConstants.smallPadding),

        // 复制按钮
        Obx(
          () => SizedBox(
            width: 120,
            child: TextButton.icon(
              onPressed: controller.canCopyOutput ? _copyToClipboard : null,
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('复制'),
              style: TextButton.styleFrom(foregroundColor: Colors.grey[600]),
            ),
          ),
        ),
      ],
    );
  }

  /// 构建输入区域
  Widget _buildInputSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 输入标题
        Text(
          '输入JSON文本',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppConstants.smallPadding),

        // 输入文本框
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Obx(
              () => TextField(
                controller:
                    TextEditingController(text: controller.inputText.value)
                      ..selection = TextSelection.collapsed(
                        offset: controller.inputText.value.length,
                      ),
                onChanged: controller.setInputText,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  hintText: '请粘贴或输入包含JSON数据的文本...',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(AppConstants.defaultPadding),
                ),
                style: const TextStyle(fontFamily: 'monospace', fontSize: 14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 构建输出区域
  Widget _buildOutputSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 输出标题
        Text(
          '输出结果',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppConstants.smallPadding),

        // 输出文本框
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey[50],
            ),
            child: Obx(() {
              if (controller.hasError.value) {
                return _buildErrorDisplay(context);
              } else if (controller.hasOutput.value) {
                return _buildOutputDisplay(context);
              } else {
                return _buildEmptyDisplay(context);
              }
            }),
          ),
        ),
      ],
    );
  }

  /// 构建错误显示
  Widget _buildErrorDisplay(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red[600], size: 20),
              const SizedBox(width: AppConstants.smallPadding),
              Text(
                '错误',
                style: TextStyle(
                  color: Colors.red[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.smallPadding),
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                controller.errorMessage.value,
                style: TextStyle(
                  color: Colors.red[700],
                  fontFamily: 'monospace',
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 构建输出显示
  Widget _buildOutputDisplay(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: SelectableText(
        controller.outputText.value,
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 14,
          color: Colors.black, // 黑色文本
        ),
      ),
    );
  }

  /// 构建空显示
  Widget _buildEmptyDisplay(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.code, size: 48, color: Colors.grey[400]),
          const SizedBox(height: AppConstants.defaultPadding),
          Text(
            '格式化结果将在这里显示',
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
        ],
      ),
    );
  }

  /// 构建状态栏
  Widget _buildStatusBar(BuildContext context) {
    return Obx(
      () => Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.defaultPadding,
          vertical: AppConstants.smallPadding,
        ),
        decoration: BoxDecoration(
          color: _getStatusColor(context),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Icon(
              _getStatusIcon(),
              size: 16,
              color: _getStatusTextColor(context),
            ),
            const SizedBox(width: AppConstants.smallPadding),
            Expanded(
              child: Text(
                controller.statusText,
                style: TextStyle(
                  color: _getStatusTextColor(context),
                  fontSize: 12,
                ),
              ),
            ),
            if (controller.isLoading.value)
              SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _getStatusTextColor(context),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 获取状态颜色
  Color _getStatusColor(BuildContext context) {
    if (controller.isLoading.value) {
      return Colors.blue[50]!;
    } else if (controller.hasError.value) {
      return Colors.red[50]!;
    } else if (controller.hasOutput.value) {
      return Colors.green[50]!;
    } else {
      return Colors.grey[100]!;
    }
  }

  /// 获取状态图标
  IconData _getStatusIcon() {
    if (controller.isLoading.value) {
      return Icons.hourglass_empty;
    } else if (controller.hasError.value) {
      return Icons.error_outline;
    } else if (controller.hasOutput.value) {
      return Icons.check_circle_outline;
    } else {
      return Icons.info_outline;
    }
  }

  /// 获取状态文本颜色
  Color _getStatusTextColor(BuildContext context) {
    if (controller.isLoading.value) {
      return Colors.blue[700]!;
    } else if (controller.hasError.value) {
      return Colors.red[700]!;
    } else if (controller.hasOutput.value) {
      return Colors.green[700]!;
    } else {
      return Colors.grey[600]!;
    }
  }

  /// 复制到剪贴板
  void _copyToClipboard() {
    if (controller.outputText.value.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: controller.outputText.value));
      Get.snackbar(
        '成功',
        '已复制到剪贴板',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.green[100],
        colorText: Colors.green[800],
        icon: const Icon(Icons.check_circle, color: Colors.green),
      );
    }
  }
}
