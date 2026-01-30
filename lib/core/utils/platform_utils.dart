import 'dart:io';

/// 平台工具类
/// 提供平台相关的工具方法
class PlatformUtils {
  /// 获取当前平台名称
  static String get platformName {
    if (Platform.isWindows) return 'Windows';
    if (Platform.isMacOS) return 'macOS';
    if (Platform.isLinux) return 'Linux';
    return 'Unknown';
  }
  
  /// 是否为桌面平台
  static bool get isDesktop {
    return Platform.isWindows || Platform.isMacOS || Platform.isLinux;
  }
  
  /// 获取路径分隔符
  static String get pathSeparator {
    return Platform.pathSeparator;
  }
  
  /// 规范化路径
  /// 将路径转换为当前平台的标准格式
  static String normalizePath(String path) {
    if (Platform.isWindows) {
      return path.replaceAll('/', '\\');
    } else {
      return path.replaceAll('\\', '/');
    }
  }
  
  /// 获取可执行文件扩展名
  static String getExecutableExtension() {
    return Platform.isWindows ? '.exe' : '';
  }
  
  /// 展开环境变量
  /// 将路径中的环境变量替换为实际值
  static String expandEnvironmentVariables(String path) {
    if (Platform.isWindows) {
      // Windows环境变量格式: %VARIABLE%
      final userProfile = Platform.environment['USERPROFILE'] ?? '';
      return path.replaceAll('%USERNAME%', Platform.environment['USERNAME'] ?? '')
                 .replaceAll('%USERPROFILE%', userProfile);
    } else {
      // Unix环境变量格式: $VARIABLE
      final home = Platform.environment['HOME'] ?? '';
      return path.replaceAll('\$USER', Platform.environment['USER'] ?? '')
                 .replaceAll('\$HOME', home);
    }
  }
}