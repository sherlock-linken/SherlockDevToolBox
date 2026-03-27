import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../viewmodels/json_formatter_view_model.dart';

/// JSON格式化页面
class JsonFormatterPage extends StatefulWidget {
  const JsonFormatterPage({super.key});

  @override
  State<JsonFormatterPage> createState() => _JsonFormatterPageState();
}

class _JsonFormatterPageState extends State<JsonFormatterPage> {
  late final JsonFormatterViewModel viewModel;
  late final TextEditingController characterLimitController;
  late final TextEditingController inputController;
  late final List<Worker> workers;

  @override
  void initState() {
    super.initState();
    viewModel = Get.find<JsonFormatterViewModel>();
    characterLimitController = TextEditingController(
      text: viewModel.characterLimit.value.toString(),
    );
    inputController = TextEditingController(text: viewModel.inputText.value);

    characterLimitController.addListener(_handleCharacterLimitChanged);
    inputController.addListener(_handleInputChanged);

    workers = [
      ever<int>(
        viewModel.characterLimit,
        (value) =>
            _updateControllerText(characterLimitController, value.toString()),
      ),
      ever<String>(
        viewModel.inputText,
        (value) => _updateControllerText(inputController, value),
      ),
      ever<JsonFormatterUiEvent?>(viewModel.uiEvent, _handleUiEvent),
    ];
  }

  @override
  void dispose() {
    for (final worker in workers) {
      worker.dispose();
    }
    characterLimitController
      ..removeListener(_handleCharacterLimitChanged)
      ..dispose();
    inputController
      ..removeListener(_handleInputChanged)
      ..dispose();
    super.dispose();
  }

  void _handleCharacterLimitChanged() {
    final limit = int.tryParse(characterLimitController.text);
    if (limit != null && limit > 0 && viewModel.characterLimit.value != limit) {
      viewModel.setCharacterLimit(limit);
    }
  }

  void _handleInputChanged() {
    if (viewModel.inputText.value != inputController.text) {
      viewModel.setInputText(inputController.text);
    }
  }

  void _updateControllerText(TextEditingController controller, String value) {
    if (controller.text == value) {
      return;
    }

    final previousOffset = controller.selection.baseOffset;
    final safeOffset = math.min(value.length, math.max(previousOffset, 0));
    controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: safeOffset),
    );
  }

  void _handleUiEvent(JsonFormatterUiEvent? event) {
    if (event == null || !mounted) {
      return;
    }

    switch (event.type) {
      case JsonFormatterUiEventType.copy:
        final payload = event.payload;
        if (payload != null && payload.isNotEmpty) {
          Clipboard.setData(ClipboardData(text: payload));
        }
        break;
      case JsonFormatterUiEventType.success:
        break;
    }

    Get.snackbar(
      '成功',
      event.message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: Colors.green[100],
      colorText: Colors.green[800],
      icon: const Icon(Icons.check_circle, color: Colors.green),
    );
    viewModel.clearUiEvent();
  }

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
            // 顶部参数区：控制多行日志裁剪时每行要去掉的字符数。
            _buildCharacterLimitConfig(context),
            const SizedBox(height: AppConstants.defaultPadding),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 左侧输入区：粘贴原始文本、日志或待提取 JSON 的内容。
                  Expanded(flex: 2, child: _buildInputSection(context)),
                  const SizedBox(width: AppConstants.defaultPadding),
                  // 中间操作区：执行格式化、压缩、校验和清空等命令。
                  _buildCenterButtonColumn(context),
                  const SizedBox(width: AppConstants.defaultPadding),
                  // 右侧输出区：展示格式化结果、校验结果和复制入口。
                  Expanded(flex: 2, child: _buildOutputSection(context)),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.smallPadding),
            // 底部状态栏：统一反馈当前处理状态或错误信息。
            _buildStatusBar(context),
          ],
        ),
      ),
    );
  }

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
          child: TextField(
            controller: characterLimitController,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              isDense: true,
            ),
            style: const TextStyle(fontSize: 14),
          ),
        ),
        const SizedBox(width: AppConstants.smallPadding),
        Text('字符', style: Theme.of(context).textTheme.bodySmall),
        const Spacer(),
        Obx(
          () => Text(
            viewModel.statusText,
            style: TextStyle(color: _getStatusTextColor(context), fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildCenterButtonColumn(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Obx(
          () => SizedBox(
            width: 120,
            child: ElevatedButton.icon(
              onPressed: viewModel.canPerformAction
                  ? viewModel.formatJson
                  : null,
              icon: viewModel.isLoading.value
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_fix_high, size: 18),
              label: Text(viewModel.isLoading.value ? '处理中...' : '格式化'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        Obx(
          () => SizedBox(
            width: 120,
            child: ElevatedButton.icon(
              onPressed: viewModel.canPerformAction
                  ? viewModel.compactJson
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
        Obx(
          () => SizedBox(
            width: 120,
            child: ElevatedButton.icon(
              onPressed: viewModel.canPerformAction
                  ? viewModel.validateJson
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
        Obx(
          () => SizedBox(
            width: 120,
            child: TextButton.icon(
              onPressed: viewModel.inputText.value.isNotEmpty
                  ? viewModel.clearInput
                  : null,
              icon: const Icon(Icons.clear, size: 18),
              label: const Text('清除'),
              style: TextButton.styleFrom(foregroundColor: Colors.grey[600]),
            ),
          ),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        Obx(
          () => SizedBox(
            width: 120,
            child: TextButton.icon(
              onPressed: viewModel.canCopyOutput
                  ? viewModel.requestCopyOutput
                  : null,
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('复制'),
              style: TextButton.styleFrom(foregroundColor: Colors.grey[600]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInputSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '输入JSON文本',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: TextField(
              controller: inputController,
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
      ],
    );
  }

  Widget _buildOutputSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '输出结果',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppConstants.smallPadding),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
              color: Colors.grey[50],
            ),
            child: Obx(() {
              if (viewModel.hasError.value) {
                return _buildErrorDisplay(context);
              } else if (viewModel.hasOutput.value) {
                return _buildOutputDisplay();
              } else {
                return _buildEmptyDisplay();
              }
            }),
          ),
        ),
      ],
    );
  }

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
              child: Obx(
                () => Text(
                  viewModel.errorMessage.value,
                  style: TextStyle(
                    color: Colors.red[700],
                    fontFamily: 'monospace',
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutputDisplay() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Obx(
        () => SizedBox(
          width: double.infinity,
          child: SelectableText(
            viewModel.outputText.value,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 14,
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyDisplay() {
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
                viewModel.statusText,
                style: TextStyle(
                  color: _getStatusTextColor(context),
                  fontSize: 12,
                ),
              ),
            ),
            if (viewModel.isLoading.value)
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

  Color _getStatusColor(BuildContext context) {
    if (viewModel.isLoading.value) {
      return Colors.blue[50]!;
    } else if (viewModel.hasError.value) {
      return Colors.red[50]!;
    } else if (viewModel.hasOutput.value) {
      return Colors.green[50]!;
    } else {
      return Colors.grey[100]!;
    }
  }

  IconData _getStatusIcon() {
    if (viewModel.isLoading.value) {
      return Icons.hourglass_empty;
    } else if (viewModel.hasError.value) {
      return Icons.error_outline;
    } else if (viewModel.hasOutput.value) {
      return Icons.check_circle_outline;
    } else {
      return Icons.info_outline;
    }
  }

  Color _getStatusTextColor(BuildContext context) {
    if (viewModel.isLoading.value) {
      return Colors.blue[700]!;
    } else if (viewModel.hasError.value) {
      return Colors.red[700]!;
    } else if (viewModel.hasOutput.value) {
      return Colors.green[700]!;
    } else {
      return Colors.grey[600]!;
    }
  }
}
