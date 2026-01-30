import 'dart:io';
import 'dart:convert';
import 'package:path/path.dart' as path;
import '../base/i_platform_service.dart';
import '../constants/app_constants.dart';
import '../utils/platform_utils.dart';

/// 平台服务实现
/// 提供跨平台的系统操作功能
class PlatformService implements IPlatformService {
  @override
  Future<String?> detectExecutablePath(String executableName) async {
    final executableWithExt = executableName + PlatformUtils.getExecutableExtension();
    
    // 首先检查PATH环境变量
    final pathFromEnv = await _findInPath(executableWithExt);
    if (pathFromEnv != null) {
      return pathFromEnv;
    }
    
    // 如果是ADB，检查常见的SDK路径
    if (executableName == AppConstants.adbExecutableName) {
      return await _findAdbInCommonPaths();
    }
    
    return null;
  }
  
  @override
  Future<ProcessResult> executeCommand(String command, List<String> args) async {
    try {
      return await Process.run(command, args);
    } catch (e) {
      if (e is ProcessException) {
        return ProcessResult(0, e.errorCode, '', 'ProcessException: ${e.message}\nCommand: $command ${args.join(' ')}');
      } else {
        return ProcessResult(0, 1, '', '命令执行失败：${e.toString()}\nCommand: $command ${args.join(' ')}');
      }
    }
  }
  
  @override
  bool get isWindows => Platform.isWindows;
  
  @override
  bool get isMacOS => Platform.isMacOS;
  
  /// 在PATH环境变量中查找可执行文件
  Future<String?> _findInPath(String executableName) async {
    final pathEnv = Platform.environment['PATH'];
    if (pathEnv == null) return null;
    
    final pathSeparator = Platform.isWindows ? ';' : ':';
    final paths = pathEnv.split(pathSeparator);
    
    for (final dirPath in paths) {
      if (dirPath.trim().isEmpty) continue;
      
      final executablePath = path.join(dirPath.trim(), executableName);
      final file = File(executablePath);
      
      if (await file.exists()) {
        return executablePath;
      }
    }
    
    return null;
  }
  
  /// 在常见的SDK路径中查找ADB
  Future<String?> _findAdbInCommonPaths() async {
    final executableName = AppConstants.adbExecutableName + PlatformUtils.getExecutableExtension();
    
    for (final sdkPath in AppConstants.commonSdkPaths) {
      final expandedPath = PlatformUtils.expandEnvironmentVariables(sdkPath);
      final normalizedPath = PlatformUtils.normalizePath(expandedPath);
      final adbPath = path.join(normalizedPath, executableName);
      
      final file = File(adbPath);
      if (await file.exists()) {
        return adbPath;
      }
    }
    
    return null;
  }
  
  /// 验证路径是否为有效的可执行文件
  Future<bool> validateExecutablePath(String executablePath) async {
    try {
      final file = File(executablePath);
      if (!await file.exists()) {
        return false;
      }
      
      // 尝试执行 --version 命令来验证可执行文件
      final result = await executeCommand(executablePath, ['--version']);
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }
}