import '../../../core/models/json_format_result.dart';
import '../../../core/utils/json_utils.dart';

/// JSON格式化服务
/// 提供JSON提取、验证和格式化功能
class JsonFormatterService {
  /// 从文本中提取JSON并格式化
  /// [text] 输入文本，可能包含JSON数据
  /// 返回格式化结果
  JsonFormatResult formatJsonFromText(String text) {
    try {
      if (text.trim().isEmpty) {
        return JsonFormatResult.error('输入文本为空');
      }

      // 尝试从文本中提取JSON
      final extractedJson = extractJsonFromText(text);
      if (extractedJson == null) {
        return JsonFormatResult.error('输入文本不包含有效的JSON格式');
      }
      
      // 格式化JSON
      final formattedJson = formatJson(extractedJson);
      return JsonFormatResult.success(formattedJson);
    } catch (e) {
      return JsonFormatResult.error('JSON格式化过程中发生错误: ${e.toString()}');
    }
  }
  
  /// 从文本中提取JSON数据
  /// [text] 输入文本
  /// 返回提取的JSON字符串，如果未找到则返回null
  String? extractJsonFromText(String text) {
    return JsonUtils.extractJsonFromText(text);
  }
  
  /// 格式化JSON字符串
  /// [jsonString] 要格式化的JSON字符串
  /// [indent] 缩进空格数，默认为2
  /// 返回格式化后的JSON字符串
  String formatJson(String jsonString, {int indent = 2}) {
    return JsonUtils.formatJson(jsonString, indent: indent);
  }
  
  /// 验证字符串是否为有效的JSON
  /// [text] 要验证的字符串
  /// 返回是否为有效JSON
  bool isValidJson(String text) {
    return JsonUtils.isValidJson(text);
  }
  
  /// 压缩JSON字符串
  /// [jsonString] 要压缩的JSON字符串
  /// 返回压缩后的JSON字符串
  String compactJson(String jsonString) {
    return JsonUtils.compactJson(jsonString);
  }
}