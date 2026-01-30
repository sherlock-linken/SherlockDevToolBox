import 'dart:convert';

/// 应用程序配置
class AppConfig {
  /// 上次使用的ADB路径
  final String? lastAdbPath;
  
  /// 模块设置
  final Map<String, dynamic> moduleSettings;
  
  AppConfig({
    this.lastAdbPath,
    this.moduleSettings = const {},
  });
  
  /// 从JSON创建配置对象
  factory AppConfig.fromJson(Map<String, dynamic> json) {
    return AppConfig(
      lastAdbPath: json['lastAdbPath'] as String?,
      moduleSettings: Map<String, dynamic>.from(json['moduleSettings'] ?? {}),
    );
  }
  
  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'lastAdbPath': lastAdbPath,
      'moduleSettings': moduleSettings,
    };
  }
  
  /// 从JSON字符串创建配置对象
  factory AppConfig.fromJsonString(String jsonString) {
    try {
      final Map<String, dynamic> json = jsonDecode(jsonString);
      return AppConfig.fromJson(json);
    } catch (e) {
      // 如果解析失败，返回默认配置
      return AppConfig();
    }
  }
  
  /// 转换为JSON字符串
  String toJsonString() {
    return jsonEncode(toJson());
  }
  
  /// 创建配置副本，可选择性更新某些字段
  AppConfig copyWith({
    String? lastAdbPath,
    Map<String, dynamic>? moduleSettings,
  }) {
    return AppConfig(
      lastAdbPath: lastAdbPath ?? this.lastAdbPath,
      moduleSettings: moduleSettings ?? Map<String, dynamic>.from(this.moduleSettings),
    );
  }
  
  /// 更新模块设置
  AppConfig updateModuleSetting(String moduleKey, String settingKey, dynamic value) {
    final newModuleSettings = Map<String, dynamic>.from(moduleSettings);
    final moduleConfig = Map<String, dynamic>.from(newModuleSettings[moduleKey] ?? {});
    moduleConfig[settingKey] = value;
    newModuleSettings[moduleKey] = moduleConfig;
    
    return copyWith(moduleSettings: newModuleSettings);
  }
  
  /// 获取模块设置
  T? getModuleSetting<T>(String moduleKey, String settingKey) {
    final moduleConfig = moduleSettings[moduleKey] as Map<String, dynamic>?;
    return moduleConfig?[settingKey] as T?;
  }
  
  @override
  String toString() {
    return 'AppConfig(lastAdbPath: $lastAdbPath, moduleSettings: $moduleSettings)';
  }
}