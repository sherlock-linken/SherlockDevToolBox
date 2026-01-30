import 'dart:convert';

/// JSON工具类
/// 提供JSON处理相关的工具方法
class JsonUtils {
  /// 验证字符串是否为有效的JSON
  static bool isValidJson(String jsonString) {
    try {
      json.decode(jsonString);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// 格式化JSON字符串
  /// [jsonString] 要格式化的JSON字符串
  /// [indent] 缩进空格数，默认为2
  /// 返回格式化后的JSON字符串
  static String formatJson(String jsonString, {int indent = 2}) {
    try {
      final dynamic jsonObject = json.decode(jsonString);
      final encoder = JsonEncoder.withIndent(' ' * indent);
      return encoder.convert(jsonObject);
    } catch (e) {
      throw FormatException('JSON格式化失败: ${e.toString()}');
    }
  }

  /// 从文本中提取JSON
  /// 尝试从包含其他文本的字符串中提取JSON部分
  static String? extractJsonFromText(String text) {
    if (text.trim().isEmpty) return null;

    // 尝试直接解析整个文本
    if (isValidJson(text.trim())) {
      return text.trim();
    }

    // 查找可能的JSON开始和结束位置
    final trimmedText = text.trim();

    // 查找对象JSON: { ... }
    int objectStart = trimmedText.indexOf('{');
    if (objectStart != -1) {
      int braceCount = 0;
      int objectEnd = -1;

      for (int i = objectStart; i < trimmedText.length; i++) {
        if (trimmedText[i] == '{') {
          braceCount++;
        } else if (trimmedText[i] == '}') {
          braceCount--;
          if (braceCount == 0) {
            objectEnd = i;
            break;
          }
        }
      }

      if (objectEnd != -1) {
        final candidate = trimmedText.substring(objectStart, objectEnd + 1);
        if (isValidJson(candidate)) {
          return candidate;
        }
      }
    }

    // 查找数组JSON: [ ... ]
    int arrayStart = trimmedText.indexOf('[');
    if (arrayStart != -1) {
      int bracketCount = 0;
      int arrayEnd = -1;

      for (int i = arrayStart; i < trimmedText.length; i++) {
        if (trimmedText[i] == '[') {
          bracketCount++;
        } else if (trimmedText[i] == ']') {
          bracketCount--;
          if (bracketCount == 0) {
            arrayEnd = i;
            break;
          }
        }
      }

      if (arrayEnd != -1) {
        final candidate = trimmedText.substring(arrayStart, arrayEnd + 1);
        if (isValidJson(candidate)) {
          return candidate;
        }
      }
    }

    return null;
  }

  /// 压缩JSON字符串
  /// 移除所有不必要的空白字符
  static String compactJson(String jsonString) {
    try {
      final dynamic jsonObject = json.decode(jsonString);
      return json.encode(jsonObject);
    } catch (e) {
      throw FormatException('JSON压缩失败: ${e.toString()}');
    }
  }
}
