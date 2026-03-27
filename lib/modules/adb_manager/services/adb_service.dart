import 'dart:io';
import '../../../core/base/i_platform_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/models/android_device.dart';

/// ADB服务
/// 提供Android调试桥接功能
class AdbService {
  final IPlatformService _platformService;

  AdbService(this._platformService);

  /// 检测ADB路径
  /// 返回检测到的ADB可执行文件完整路径，如果未找到则返回null
  Future<String?> detectAdbPath() async {
    return await _platformService.detectExecutablePath(
      AppConstants.adbExecutableName,
    );
  }

  /// 验证ADB路径是否有效
  /// [path] 要验证的ADB路径
  /// 返回路径是否有效
  Future<bool> validateAdbPath(String path) async {
    try {
      final file = File(path);
      if (!await file.exists()) {
        return false;
      }

      // 尝试执行 adb version 命令来验证
      final result = await _platformService.executeCommand(path, ['version']);
      return result.exitCode == 0 &&
          result.stdout.toString().contains('Android Debug Bridge');
    } catch (e) {
      return false;
    }
  }

  /// 获取连接的设备列表
  /// [adbPath] ADB可执行文件路径
  /// 返回连接的Android设备列表
  Future<List<AndroidDevice>> getConnectedDevices(String adbPath) async {
    try {
      final result = await _platformService.executeCommand(adbPath, [
        'devices',
      ]);

      if (result.exitCode != 0) {
        throw Exception('ADB命令执行失败: ${result.stderr}');
      }

      return _parseDevicesOutput(result.stdout.toString());
    } catch (e) {
      throw Exception('获取设备列表失败: ${e.toString()}');
    }
  }

  /// 获取设备的详细信息（包括真实型号）
  /// [adbPath] ADB可执行文件路径
  /// [deviceId] 设备ID
  /// 返回设备的真实型号，如果获取失败则返回null
  Future<String?> getDeviceModel(String adbPath, String deviceId) async {
    try {
      final result = await _platformService.executeCommand(adbPath, [
        '-s',
        deviceId,
        'shell',
        'getprop',
        'ro.product.model',
      ]);

      if (result.exitCode == 0) {
        final model = result.stdout.toString().trim();
        return model.isNotEmpty ? model : null;
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  /// 安装APK到指定设备
  /// [adbPath] ADB可执行文件路径
  /// [deviceId] 目标设备ID
  /// [apkPath] APK文件路径
  /// 返回安装是否成功
  Future<bool> installApk(
    String adbPath,
    String deviceId,
    String apkPath,
  ) async {
    try {
      // 验证APK文件是否存在
      final apkFile = File(apkPath);
      if (!await apkFile.exists()) {
        throw Exception('APK文件不存在: $apkPath');
      }

      // 执行安装命令
      final result = await _platformService.executeCommand(adbPath, [
        '-s',
        deviceId,
        'install',
        '-r',
        apkPath,
      ]);

      if (result.exitCode == 0) {
        final output = result.stdout.toString();
        return output.contains('Success') || output.contains('成功');
      } else {
        final error = result.stderr.toString();
        throw Exception('APK安装失败: $error');
      }
    } catch (e) {
      throw Exception('APK安装过程中发生错误: ${e.toString()}');
    }
  }

  /// 解析ADB devices命令的输出
  /// [output] ADB devices命令的输出
  /// 返回解析出的设备列表
  List<AndroidDevice> _parseDevicesOutput(String output) {
    final devices = <AndroidDevice>[];
    final lines = output.split('\n');

    // 跳过第一行（"List of devices attached"）
    for (int i = 1; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;

      try {
        final device = AndroidDevice.fromAdbOutput(line);
        devices.add(device);
      } catch (e) {
        // 忽略无法解析的行
        continue;
      }
    }

    return devices;
  }

  /// 获取带有真实型号的设备列表
  /// [adbPath] ADB可执行文件路径
  /// 返回包含真实型号信息的设备列表
  Future<List<AndroidDevice>> getConnectedDevicesWithModel(
    String adbPath,
  ) async {
    final devices = await getConnectedDevices(adbPath);
    final devicesWithModel = <AndroidDevice>[];

    for (final device in devices) {
      if (device.isOnline) {
        final realModel = await getDeviceModel(adbPath, device.id);
        if (realModel != null) {
          devicesWithModel.add(device.copyWithModel(realModel));
        } else {
          devicesWithModel.add(device);
        }
      } else {
        devicesWithModel.add(device);
      }
    }

    return devicesWithModel;
  }

  /// 检查ADB服务是否正在运行
  /// [adbPath] ADB可执行文件路径
  /// 返回ADB服务是否正在运行
  Future<bool> isAdbServerRunning(String adbPath) async {
    try {
      final result = await _platformService.executeCommand(adbPath, [
        'get-state',
      ]);
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }

  /// 启动ADB服务
  /// [adbPath] ADB可执行文件路径
  /// 返回启动是否成功
  Future<bool> startAdbServer(String adbPath) async {
    try {
      final result = await _platformService.executeCommand(adbPath, [
        'start-server',
      ]);
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }

  /// 停止ADB服务
  /// [adbPath] ADB可执行文件路径
  /// 返回停止是否成功
  Future<bool> stopAdbServer(String adbPath) async {
    try {
      final result = await _platformService.executeCommand(adbPath, [
        'kill-server',
      ]);
      return result.exitCode == 0;
    } catch (e) {
      return false;
    }
  }
}
