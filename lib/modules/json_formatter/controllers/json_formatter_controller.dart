import 'package:get/get.dart';
import '../services/json_formatter_service.dart';
import '../../../core/constants/app_constants.dart';

/// JSON格式化控制器
/// 管理JSON格式化功能的状态和业务逻辑
class JsonFormatterController extends GetxController {
  /// JSON格式化服务
  final JsonFormatterService _jsonFormatterService = JsonFormatterService();

  /// 输入文本
  final RxString inputText = ''.obs;

  /// 输出文本
  final RxString outputText = ''.obs;

  /// 是否正在加载
  final RxBool isLoading = false.obs;

  /// 错误信息
  final RxString errorMessage = ''.obs;

  /// 是否有错误
  final RxBool hasError = false.obs;

  /// 是否有输出结果
  final RxBool hasOutput = false.obs;

  /// 字符限制（每行）
  final RxInt characterLimit = 107.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeController();
  }

  /// 初始化控制器
  void _initializeController() {
    // 加载字符限制设置
    _loadCharacterLimitSetting();

    // 监听输入文本变化，自动清除错误状态
    inputText.listen((text) {
      if (hasError.value && text.isNotEmpty) {
        clearError();
      }
    });
  }

  /// 格式化JSON
  void formatJson() {
    if (inputText.value.trim().isEmpty) {
      _showError('输入文本为空');
      return;
    }

    // 如果正在加载，则不执行操作
    if (isLoading.value) {
      return;
    }

    _setLoading(true);

    try {
      var tmpText = inputText.value;
      if (inputText.contains('\n')) {
        tmpText = _processMultiLineText(inputText.value);
      }

      // 使用服务格式化JSON
      final result = _jsonFormatterService.formatJsonFromText(tmpText);

      if (result.isSuccess) {
        _setOutput(result.formattedJson!);
        _showSuccess('JSON格式化成功');
      } else {
        _showError(result.error!);
      }
    } catch (e) {
      _showError('JSON格式化过程中发生错误: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// 清除输入
  void clearInput() {
    inputText.value = '';
    clearOutput();
    clearError();
  }

  /// 清除输出
  void clearOutput() {
    outputText.value = '';
    hasOutput.value = false;
  }

  /// 清除错误
  void clearError() {
    errorMessage.value = '';
    hasError.value = false;
  }

  /// 复制输出到剪贴板
  void copyOutput() {
    if (outputText.value.isNotEmpty) {
      // 这里应该使用剪贴板服务，暂时显示提示
      if (!Get.testMode) {
        Get.snackbar('成功', '已复制到剪贴板', snackPosition: SnackPosition.BOTTOM);
      }
    }
  }

  /// 压缩JSON
  void compactJson() {
    if (inputText.value.trim().isEmpty) {
      _showError('输入文本为空');
      return;
    }

    // 如果正在加载，则不执行操作
    if (isLoading.value) {
      return;
    }

    _setLoading(true);

    try {
      // 首先提取JSON
      final extractedJson = _jsonFormatterService.extractJsonFromText(
        inputText.value,
      );
      if (extractedJson == null) {
        _showError(AppConstants.jsonNotFoundMessage);
        return;
      }

      // 压缩JSON
      final compactedJson = _jsonFormatterService.compactJson(extractedJson);
      _setOutput(compactedJson);
      _showSuccess('JSON压缩成功');
    } catch (e) {
      _showError('JSON压缩过程中发生错误: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// 验证JSON
  void validateJson() {
    if (inputText.value.trim().isEmpty) {
      _showError('输入文本为空');
      return;
    }

    // 如果正在加载，则不执行操作
    if (isLoading.value) {
      return;
    }

    _setLoading(true);

    try {
      final extractedJson = _jsonFormatterService.extractJsonFromText(
        inputText.value,
      );
      if (extractedJson == null) {
        _showError(AppConstants.jsonNotFoundMessage);
      } else {
        final isValid = _jsonFormatterService.isValidJson(extractedJson);
        if (isValid) {
          _showSuccess('JSON格式有效');
          _setOutput('JSON格式验证通过 ✓');
        } else {
          _showError('JSON格式无效');
        }
      }
    } catch (e) {
      _showError('JSON验证过程中发生错误: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// 设置字符限制
  void setCharacterLimit(int limit) {
    if (limit > 0) {
      characterLimit.value = limit;
      // 保存设置到本地存储
      _saveCharacterLimitSetting(limit);
    }
  }

  /// 保存字符限制设置
  void _saveCharacterLimitSetting(int limit) {
    // 这里可以使用SharedPreferences或其他持久化方案
    // 暂时跳过实现，在实际项目中应该保存到本地存储
  }

  /// 加载字符限制设置
  void _loadCharacterLimitSetting() {
    // 这里可以从SharedPreferences或其他持久化方案加载
    // 暂时使用默认值107
    characterLimit.value = 107;
  }

  /// 处理多行文本（根据字符限制分行）
  String _processMultiLineText(String text) {
    if (text.isEmpty) return text;

    final inputLines = text.split('\n');
    if (inputLines.isEmpty) return text;

    String cache = '';

    for (int i = 0; i < inputLines.length; i++) {
      final line = inputLines[i];

      if (i == 0) {
        // 第一行直接缓存
        cache = line;
      } else {
        // 从第二行开始处理
        if (line.length < characterLimit.value) {
          // 字符数少于限制，直接拼接到缓存后面（不加换行符）
          cache += line;
        } else {
          // 字符数大于等于限制，删除前面n个字符
          final trimmedLine = line.substring(characterLimit.value);
          cache += trimmedLine;
        }
      }
    }
    print("cache");
    return cache;
  }

  /// 设置输入文本
  void setInputText(String text) {
    inputText.value = text;
    // 如果输入非空文本且当前有错误，清除错误状态
    if (text.isNotEmpty && hasError.value) {
      clearError();
    }
  }

  /// 处理多行输入文本（根据新的逻辑）
  void processMultiLineInput(String text) {
    final processedText = _processMultiLineText(text);
    setInputText(processedText);
  }

  /// 设置加载状态
  void _setLoading(bool loading) {
    isLoading.value = loading;
  }

  /// 设置输出结果
  void _setOutput(String output) {
    outputText.value = output;
    hasOutput.value = true;
    clearError();
  }

  /// 设置输出结果（应用多行处理）
  void _setOutputWithProcessing(String output) {
    // 应用多行处理逻辑
    final processedOutput = _processMultiLineText(output);
    outputText.value = processedOutput;
    hasOutput.value = true;
    clearError();
  }

  /// 显示错误
  void _showError(String message) {
    errorMessage.value = message;
    hasError.value = true;
    clearOutput();
  }

  /// 显示成功消息
  void _showSuccess(String message) {
    // 在测试模式下不显示snackbar
    if (!Get.testMode) {
      Get.snackbar('成功', message, snackPosition: SnackPosition.BOTTOM);
    }
  }

  /// 获取当前状态描述
  String get statusText {
    if (isLoading.value) {
      return '正在处理...';
    } else if (hasError.value) {
      return '错误: ${errorMessage.value}';
    } else if (hasOutput.value) {
      return '处理完成';
    } else {
      return '请输入JSON文本';
    }
  }

  /// 是否可以执行操作
  bool get canPerformAction =>
      !isLoading.value && inputText.value.trim().isNotEmpty;

  /// 是否可以复制输出
  bool get canCopyOutput => hasOutput.value && outputText.value.isNotEmpty;
}
