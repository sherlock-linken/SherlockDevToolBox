/// 应用程序常量定义
class AppConstants {
  // 应用信息
  static const String appName = '程序员百宝箱';
  static const String appVersion = '1.0.0';
  
  // 路由名称
  static const String homeRoute = '/';
  static const String jsonFormatterRoute = '/json-formatter';
  static const String adbManagerRoute = '/adb-manager';
  
  // 配置键名
  static const String configKeyAdbPath = 'adb_path';
  static const String configKeyLastUsedModule = 'last_used_module';
  
  // ADB相关常量
  static const String adbExecutableName = 'adb';
  static const List<String> commonSdkPaths = [
    // Windows路径
    r'C:\Users\%USERNAME%\AppData\Local\Android\Sdk\platform-tools',
    r'C:\Android\Sdk\platform-tools',
    r'C:\Program Files\Android\Android Studio\sdk\platform-tools',
    // macOS路径
    '/Users/\$USER/Library/Android/sdk/platform-tools',
    '/Applications/Android Studio.app/Contents/sdk/platform-tools',
    '/usr/local/android-sdk/platform-tools',
  ];
  
  // UI相关常量
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  
  // JSON格式化相关
  static const int jsonIndentSpaces = 2;
  static const String jsonErrorMessage = '输入文本不包含有效的JSON格式';
  static const String jsonNotFoundMessage = '未能在文本中找到JSON数据';
  
  // ADB相关消息
  static const String adbNotFoundMessage = '未能自动检测到ADB，请手动指定路径';
  static const String noDevicesMessage = '未找到设备';
  static const String deviceSelectionRequiredMessage = '请先选择设备';
  static const String invalidApkPathMessage = '请检查APK文件路径';
}