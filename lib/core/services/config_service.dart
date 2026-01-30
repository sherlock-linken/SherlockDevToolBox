import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_config.dart';

/// 配置服务
/// 负责应用程序配置的持久化存储和管理
class ConfigService extends GetxService {
  static const String _configKey = 'app_config';
  
  late SharedPreferences _prefs;
  final Rx<AppConfig> _config = AppConfig().obs;
  
  /// 当前配置
  AppConfig get config => _config.value;
  
  /// 配置变化流
  Rx<AppConfig> get configStream => _config;
  
  @override
  Future<void> onInit() async {
    super.onInit();
    await _initializePreferences();
    await _loadConfig();
  }
  
  /// 初始化SharedPreferences
  Future<void> _initializePreferences() async {
    _prefs = await SharedPreferences.getInstance();
  }
  
  /// 加载配置
  Future<void> _loadConfig() async {
    try {
      final configJson = _prefs.getString(_configKey);
      if (configJson != null) {
        _config.value = AppConfig.fromJsonString(configJson);
      } else {
        _config.value = AppConfig();
      }
    } catch (e) {
      // 加载配置失败，使用默认配置
      _config.value = AppConfig();
    }
  }
  
  /// 保存配置
  Future<void> saveConfig(AppConfig newConfig) async {
    try {
      await _prefs.setString(_configKey, newConfig.toJsonString());
      _config.value = newConfig;
    } catch (e) {
      // 保存配置失败
      throw Exception('配置保存失败');
    }
  }
  
  /// 更新ADB路径
  Future<void> updateAdbPath(String? adbPath) async {
    final newConfig = config.copyWith(lastAdbPath: adbPath);
    await saveConfig(newConfig);
  }
  
  /// 更新模块设置
  Future<void> updateModuleSetting(String moduleKey, String settingKey, dynamic value) async {
    final newConfig = config.updateModuleSetting(moduleKey, settingKey, value);
    await saveConfig(newConfig);
  }
  
  /// 获取模块设置
  T? getModuleSetting<T>(String moduleKey, String settingKey) {
    return config.getModuleSetting<T>(moduleKey, settingKey);
  }
  
  /// 重置配置
  Future<void> resetConfig() async {
    await saveConfig(AppConfig());
  }
  
  /// 清除所有配置
  Future<void> clearConfig() async {
    await _prefs.remove(_configKey);
    _config.value = AppConfig();
  }
}