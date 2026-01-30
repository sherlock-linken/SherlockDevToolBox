import 'dart:io';

/// 平台服务接口
/// 定义跨平台操作的抽象接口
abstract class IPlatformService {
  /// 检测可执行文件路径
  /// [executableName] 可执行文件名称
  /// 返回检测到的完整路径，如果未找到则返回null
  Future<String?> detectExecutablePath(String executableName);
  
  /// 执行命令
  /// [command] 要执行的命令
  /// [args] 命令参数
  /// 返回命令执行结果
  Future<ProcessResult> executeCommand(String command, List<String> args);
  
  /// 是否为Windows平台
  bool get isWindows;
  
  /// 是否为macOS平台
  bool get isMacOS;
}