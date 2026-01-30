/// JSON格式化结果
class JsonFormatResult {
  /// 格式化后的JSON字符串
  final String? formattedJson;
  
  /// 错误信息
  final String? error;
  
  /// 是否成功
  final bool isSuccess;
  
  /// 私有构造函数
  const JsonFormatResult._({
    this.formattedJson,
    this.error,
    required this.isSuccess,
  });
  
  /// 创建成功结果
  JsonFormatResult.success(String formattedJson)
      : this._(formattedJson: formattedJson, isSuccess: true);
  
  /// 创建失败结果
  JsonFormatResult.error(String error)
      : this._(error: error, isSuccess: false);
  
  @override
  String toString() {
    if (isSuccess) {
      return 'JsonFormatResult.success(length: ${formattedJson?.length ?? 0})';
    } else {
      return 'JsonFormatResult.error($error)';
    }
  }
}