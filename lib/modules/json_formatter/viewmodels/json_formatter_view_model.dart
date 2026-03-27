import 'package:get/get.dart';
import '../services/json_formatter_service.dart';
import '../../../core/constants/app_constants.dart';

enum JsonFormatterUiEventType { success, copy }

class JsonFormatterUiEvent {
  const JsonFormatterUiEvent({
    required this.type,
    required this.message,
    this.payload,
  });

  final JsonFormatterUiEventType type;
  final String message;
  final String? payload;
}

/// JSON 格式化模块的 ViewModel。
/// 仅负责维护界面状态和执行业务命令，UI 副作用由页面消费 `uiEvent` 后处理。
class JsonFormatterViewModel extends GetxController {
  JsonFormatterViewModel([JsonFormatterService? service])
    : _jsonFormatterService = service ?? JsonFormatterService();

  final JsonFormatterService _jsonFormatterService;

  final RxString inputText = ''.obs;
  final RxString outputText = ''.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool hasError = false.obs;
  final RxBool hasOutput = false.obs;
  final RxInt characterLimit = 107.obs;
  final Rxn<JsonFormatterUiEvent> uiEvent = Rxn<JsonFormatterUiEvent>();

  @override
  void onInit() {
    super.onInit();
    _loadCharacterLimitSetting();

    inputText.listen((text) {
      if (hasError.value && text.isNotEmpty) {
        clearError();
      }
    });
  }

  void formatJson() {
    if (inputText.value.trim().isEmpty) {
      _showError('输入文本为空');
      return;
    }

    if (isLoading.value) {
      return;
    }

    _setLoading(true);

    try {
      final result = _jsonFormatterService.formatJsonFromText(
        _prepareInputText(inputText.value),
      );

      if (result.isSuccess) {
        _setOutput(result.formattedJson!);
        _emitUiEvent(
          const JsonFormatterUiEvent(
            type: JsonFormatterUiEventType.success,
            message: 'JSON格式化成功',
          ),
        );
      } else {
        _showError(result.error!);
      }
    } catch (e) {
      _showError('JSON格式化过程中发生错误: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  void clearInput() {
    inputText.value = '';
    clearOutput();
    clearError();
  }

  void clearOutput() {
    outputText.value = '';
    hasOutput.value = false;
  }

  void clearError() {
    errorMessage.value = '';
    hasError.value = false;
  }

  void compactJson() {
    if (inputText.value.trim().isEmpty) {
      _showError('输入文本为空');
      return;
    }

    if (isLoading.value) {
      return;
    }

    _setLoading(true);

    try {
      final extractedJson = _jsonFormatterService.extractJsonFromText(
        _prepareInputText(inputText.value),
      );
      if (extractedJson == null) {
        _showError(AppConstants.jsonNotFoundMessage);
        return;
      }

      final compactedJson = _jsonFormatterService.compactJson(extractedJson);
      _setOutput(compactedJson);
      _emitUiEvent(
        const JsonFormatterUiEvent(
          type: JsonFormatterUiEventType.success,
          message: 'JSON压缩成功',
        ),
      );
    } catch (e) {
      _showError('JSON压缩过程中发生错误: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  void validateJson() {
    if (inputText.value.trim().isEmpty) {
      _showError('输入文本为空');
      return;
    }

    if (isLoading.value) {
      return;
    }

    _setLoading(true);

    try {
      final extractedJson = _jsonFormatterService.extractJsonFromText(
        _prepareInputText(inputText.value),
      );
      if (extractedJson == null) {
        _showError(AppConstants.jsonNotFoundMessage);
      } else {
        final isValid = _jsonFormatterService.isValidJson(extractedJson);
        if (isValid) {
          _setOutput('JSON格式验证通过 ✓');
          _emitUiEvent(
            const JsonFormatterUiEvent(
              type: JsonFormatterUiEventType.success,
              message: 'JSON格式有效',
            ),
          );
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

  void setCharacterLimit(int limit) {
    if (limit > 0) {
      characterLimit.value = limit;
      _saveCharacterLimitSetting(limit);
    }
  }

  void setInputText(String text) {
    inputText.value = text;
    if (text.isNotEmpty && hasError.value) {
      clearError();
    }
  }

  void requestCopyOutput() {
    if (!canCopyOutput) {
      return;
    }

    _emitUiEvent(
      JsonFormatterUiEvent(
        type: JsonFormatterUiEventType.copy,
        message: '已复制到剪贴板',
        payload: outputText.value,
      ),
    );
  }

  void clearUiEvent() {
    uiEvent.value = null;
  }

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

  bool get canPerformAction =>
      !isLoading.value && inputText.value.trim().isNotEmpty;

  bool get canCopyOutput => hasOutput.value && outputText.value.isNotEmpty;

  void _saveCharacterLimitSetting(int limit) {
    // 后续接入统一配置存储。
  }

  void _loadCharacterLimitSetting() {
    characterLimit.value = 107;
  }

  String _prepareInputText(String text) {
    final inputLines = text.split('\n');
    if (inputLines.length <= 1) {
      return text;
    }

    return _processMultiLineText(text);
  }

  String _processMultiLineText(String text) {
    if (text.isEmpty) return text;

    final inputLines = text.split('\n');
    if (inputLines.isEmpty) return text;

    final buffer = StringBuffer();

    for (var i = 0; i < inputLines.length; i++) {
      final line = inputLines[i];

      if (i == 0) {
        buffer.write(line);
      } else {
        final trimmedLine = line.length > characterLimit.value
            ? line.substring(characterLimit.value)
            : '';
        buffer.write(trimmedLine);
      }
    }

    return buffer.toString();
  }

  void _setLoading(bool loading) {
    isLoading.value = loading;
  }

  void _setOutput(String output) {
    outputText.value = output;
    hasOutput.value = true;
    clearError();
  }

  void _showError(String message) {
    errorMessage.value = message;
    hasError.value = true;
    clearOutput();
  }

  void _emitUiEvent(JsonFormatterUiEvent event) {
    uiEvent.value = event;
  }
}
