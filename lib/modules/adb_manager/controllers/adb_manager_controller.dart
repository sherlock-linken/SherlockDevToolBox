import 'package:get/get.dart';
import '../../../core/models/android_device.dart';
import '../../../core/services/config_service.dart';
import '../services/adb_service.dart';

/// ADB管理控制器
/// 负责ADB路径管理、设备列表管理和APK安装流程控制
class AdbManagerController extends GetxController {
  final AdbService _adbService;
  final ConfigService _configService;
  
  AdbManagerController(this._adbService, this._configService);
  
  // 响应式状态
  final RxString adbPath = ''.obs;
  final RxList<AndroidDevice> devices = <AndroidDevice>[].obs;
  final Rx<AndroidDevice?> selectedDevice = Rx<AndroidDevice?>(null);
  final RxString apkPath = ''.obs;
  final RxBool isLoading = false.obs;
  final RxString statusMessage = ''.obs;
  final RxBool isAdbPathValid = false.obs;
  
  // 错误状态
  final RxString errorMessage = ''.obs;
  final RxBool hasError = false.obs;
  
  @override
  void onInit() {
    super.onInit();
    _initializeAdbPath();
  }
  
  /// 初始化ADB路径
  Future<void> _initializeAdbPath() async {
    // 从配置中加载上次使用的ADB路径
    final savedPath = _configService.config.lastAdbPath;
    if (savedPath != null && savedPath.isNotEmpty) {
      adbPath.value = savedPath;
      await _validateCurrentPath();
    } else {
      // 尝试自动检测ADB路径
      await detectAdbPath();
    }
  }
  
  /// 检测ADB路径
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
  
  /// 设置自定义ADB路径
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
        
        // 清空设备列表，因为路径已更改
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
  
  /// 验证当前路径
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
  
  /// 保存ADB路径到配置
  Future<void> _saveAdbPath(String path) async {
    try {
      await _configService.updateAdbPath(path);
    } catch (e) {
      // 保存失败不影响功能使用，只记录错误
      print('保存ADB路径失败: ${e.toString()}');
    }
  }
  
  /// 刷新设备列表
  Future<void> refreshDevices() async {
    if (!isAdbPathValid.value) {
      _setError('请先设置有效的ADB路径');
      return;
    }
    
    _setLoading(true, '正在获取设备列表...');
    _clearError();
    
    try {
      final deviceList = await _adbService.getConnectedDevicesWithModel(adbPath.value);
      devices.assignAll(deviceList);
      
      if (deviceList.isEmpty) {
        _setStatus('未找到连接的设备');
        selectedDevice.value = null;
      } else {
        _setStatus('找到 ${deviceList.length} 个设备');
        
        // 如果之前有选中的设备，尝试保持选中状态
        if (selectedDevice.value != null) {
          final previouslySelected = selectedDevice.value!;
          final stillExists = deviceList.any((device) => device.id == previouslySelected.id);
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
  
  /// 选择设备
  void selectDevice(AndroidDevice device) {
    selectedDevice.value = device;
    _setStatus('已选择设备: ${device.model} (${device.id})');
    _clearError();
  }
  
  /// 取消选择设备
  void deselectDevice() {
    selectedDevice.value = null;
    _setStatus('已取消选择设备');
  }
  
  /// 设置APK路径
  void setApkPath(String path) {
    apkPath.value = path.trim();
    _clearError();
    
    if (path.trim().isNotEmpty) {
      _setStatus('APK路径已设置: $path');
    }
  }
  
  /// 安装APK
  Future<void> installApk() async {
    // 验证前置条件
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
    
    // 检查设备状态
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
  
  /// 重启ADB服务
  Future<void> restartAdbServer() async {
    if (!isAdbPathValid.value) {
      _setError('请先设置有效的ADB路径');
      return;
    }
    
    _setLoading(true, '正在重启ADB服务...');
    _clearError();
    
    try {
      // 先停止ADB服务
      await _adbService.stopAdbServer(adbPath.value);
      
      // 等待一下再启动
      await Future.delayed(const Duration(milliseconds: 500));
      
      // 启动ADB服务
      final success = await _adbService.startAdbServer(adbPath.value);
      
      if (success) {
        _setStatus('ADB服务重启成功');
        
        // 清空设备列表，需要重新获取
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
  
  /// 清除输入
  void clearInputs() {
    apkPath.value = '';
    selectedDevice.value = null;
    _clearError();
    _setStatus('已清除输入');
  }
  
  /// 设置加载状态
  void _setLoading(bool loading, [String? message]) {
    isLoading.value = loading;
    if (loading && message != null) {
      statusMessage.value = message;
    }
  }
  
  /// 设置状态消息
  void _setStatus(String message) {
    statusMessage.value = message;
    hasError.value = false;
    errorMessage.value = '';
  }
  
  /// 设置错误消息
  void _setError(String message) {
    errorMessage.value = message;
    hasError.value = true;
    statusMessage.value = '';
  }
  
  /// 清除错误
  void _clearError() {
    hasError.value = false;
    errorMessage.value = '';
  }
  
  /// 获取当前状态显示文本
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
  
  /// 是否可以执行操作
  bool get canPerformOperations => isAdbPathValid.value && !isLoading.value;
  
  /// 是否可以安装APK
  bool get canInstallApk => canPerformOperations && 
                           selectedDevice.value != null && 
                           selectedDevice.value!.isOnline &&
                           apkPath.value.trim().isNotEmpty;
}