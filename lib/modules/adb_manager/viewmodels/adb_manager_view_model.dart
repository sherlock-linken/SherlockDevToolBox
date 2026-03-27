import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../core/models/android_device.dart';
import '../../../core/services/config_service.dart';
import '../services/adb_service.dart';

/// ADB 管理模块的 ViewModel。
/// 负责维护页面状态，并协调 ADB 路径、设备列表和 APK 安装流程。
class AdbManagerViewModel extends GetxController {
  final AdbService _adbService;
  final ConfigService _configService;

  AdbManagerViewModel(AdbService adbService, ConfigService configService)
    : _adbService = adbService,
      _configService = configService;

  final RxString adbPath = ''.obs;
  final RxList<AndroidDevice> devices = <AndroidDevice>[].obs;
  final Rx<AndroidDevice?> selectedDevice = Rx<AndroidDevice?>(null);
  final RxString apkPath = ''.obs;
  final RxBool isLoading = false.obs;
  final RxString statusMessage = ''.obs;
  final RxBool isAdbPathValid = false.obs;

  final RxString errorMessage = ''.obs;
  final RxBool hasError = false.obs;

  @override
  void onInit() {
    super.onInit();
    _initializeAdbPath();
  }

  Future<void> _initializeAdbPath() async {
    final savedPath = _configService.config.lastAdbPath;
    if (savedPath != null && savedPath.isNotEmpty) {
      adbPath.value = savedPath;
      await _validateCurrentPath();
    } else {
      await detectAdbPath();
    }
  }

  Future<void> detectAdbPath() async {
    _setLoading(true, '正在检测ADB路径...');
    _clearError();

    try {
      final detectedPath = await _adbService.detectAdbPath();

      if (detectedPath != null) {
        adbPath.value = detectedPath;
        isAdbPathValid.value = true;
        await _saveAdbPath(detectedPath);
        _setStatus('ADB路径检测成功: $detectedPath');
      } else {
        _setError('未能自动检测到ADB路径，请手动指定路径');
        isAdbPathValid.value = false;
      }
    } catch (e) {
      _setError('ADB路径检测失败: ${e.toString()}');
      isAdbPathValid.value = false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> setCustomAdbPath(String path) async {
    if (path.trim().isEmpty) {
      _setError('ADB路径不能为空');
      return;
    }

    _setLoading(true, '正在验证ADB路径...');
    _clearError();

    try {
      final isValid = await _adbService.validateAdbPath(path);

      if (isValid) {
        adbPath.value = path;
        isAdbPathValid.value = true;
        await _saveAdbPath(path);
        _setStatus('ADB路径设置成功: $path');

        devices.clear();
        selectedDevice.value = null;
      } else {
        _setError('无效的ADB路径，请检查路径是否正确');
        isAdbPathValid.value = false;
      }
    } catch (e) {
      _setError('ADB路径验证失败: ${e.toString()}');
      isAdbPathValid.value = false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _validateCurrentPath() async {
    if (adbPath.value.isEmpty) {
      isAdbPathValid.value = false;
      return;
    }

    try {
      final isValid = await _adbService.validateAdbPath(adbPath.value);
      isAdbPathValid.value = isValid;

      if (!isValid) {
        _setError('当前ADB路径无效，请重新设置');
      }
    } catch (e) {
      isAdbPathValid.value = false;
      _setError('ADB路径验证失败: ${e.toString()}');
    }
  }

  Future<void> _saveAdbPath(String path) async {
    try {
      await _configService.updateAdbPath(path);
    } catch (e) {
      debugPrint('保存ADB路径失败: ${e.toString()}');
    }
  }

  Future<void> refreshDevices() async {
    if (!isAdbPathValid.value) {
      _setError('请先设置有效的ADB路径');
      return;
    }

    _setLoading(true, '正在获取设备列表...');
    _clearError();

    try {
      final deviceList = await _adbService.getConnectedDevicesWithModel(
        adbPath.value,
      );
      devices.assignAll(deviceList);

      if (deviceList.isEmpty) {
        _setStatus('未找到连接的设备');
        selectedDevice.value = null;
      } else {
        _setStatus('找到 ${deviceList.length} 个设备');

        if (selectedDevice.value != null) {
          final previouslySelected = selectedDevice.value!;
          final stillExists = deviceList.any(
            (device) => device.id == previouslySelected.id,
          );
          if (!stillExists) {
            selectedDevice.value = null;
          }
        }
      }
    } catch (e) {
      _setError('获取设备列表失败: ${e.toString()}');
      devices.clear();
      selectedDevice.value = null;
    } finally {
      _setLoading(false);
    }
  }

  void selectDevice(AndroidDevice device) {
    selectedDevice.value = device;
    _setStatus('已选择设备: ${device.model} (${device.id})');
    _clearError();
  }

  void deselectDevice() {
    selectedDevice.value = null;
    _setStatus('已取消选择设备');
  }

  void setApkPath(String path) {
    apkPath.value = path.trim();
    _clearError();

    if (path.trim().isNotEmpty) {
      _setStatus('APK路径已设置: $path');
    }
  }

  Future<void> installApk() async {
    if (!isAdbPathValid.value) {
      _setError('请先设置有效的ADB路径');
      return;
    }

    if (selectedDevice.value == null) {
      _setError('请先选择目标设备');
      return;
    }

    if (apkPath.value.trim().isEmpty) {
      _setError('请先选择APK文件');
      return;
    }

    final device = selectedDevice.value!;

    if (!device.isOnline) {
      _setError('设备 ${device.model} 未在线，当前状态: ${device.statusDisplayText}');
      return;
    }

    _setLoading(true, '正在安装APK到 ${device.model}...');
    _clearError();

    try {
      final success = await _adbService.installApk(
        adbPath.value,
        device.id,
        apkPath.value,
      );

      if (success) {
        _setStatus('APK安装成功到设备: ${device.model}');
      } else {
        _setError('APK安装失败，请检查APK文件和设备状态');
      }
    } catch (e) {
      _setError('APK安装过程中发生错误: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> restartAdbServer() async {
    if (!isAdbPathValid.value) {
      _setError('请先设置有效的ADB路径');
      return;
    }

    _setLoading(true, '正在重启ADB服务...');
    _clearError();

    try {
      await _adbService.stopAdbServer(adbPath.value);

      await Future.delayed(const Duration(milliseconds: 500));

      final success = await _adbService.startAdbServer(adbPath.value);

      if (success) {
        _setStatus('ADB服务重启成功');
        devices.clear();
        selectedDevice.value = null;
      } else {
        _setError('ADB服务启动失败');
      }
    } catch (e) {
      _setError('重启ADB服务失败: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  void clearInputs() {
    apkPath.value = '';
    selectedDevice.value = null;
    _clearError();
    _setStatus('已清除输入');
  }

  void _setLoading(bool loading, [String? message]) {
    isLoading.value = loading;
    if (loading && message != null) {
      statusMessage.value = message;
    }
  }

  void _setStatus(String message) {
    statusMessage.value = message;
    hasError.value = false;
    errorMessage.value = '';
  }

  void _setError(String message) {
    errorMessage.value = message;
    hasError.value = true;
    statusMessage.value = '';
  }

  void _clearError() {
    hasError.value = false;
    errorMessage.value = '';
  }

  String get currentStatusText {
    if (hasError.value) {
      return errorMessage.value;
    } else if (isLoading.value) {
      return statusMessage.value;
    } else if (statusMessage.value.isNotEmpty) {
      return statusMessage.value;
    } else {
      return '就绪';
    }
  }

  bool get canPerformOperations => isAdbPathValid.value && !isLoading.value;

  bool get canInstallApk =>
      canPerformOperations &&
      selectedDevice.value != null &&
      selectedDevice.value!.isOnline &&
      apkPath.value.trim().isNotEmpty;
}
