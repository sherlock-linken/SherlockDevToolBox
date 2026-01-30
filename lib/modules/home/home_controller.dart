import 'package:get/get.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/config_service.dart';

/// 主页控制器
class HomeController extends GetxController {
  /// 当前选中的模块索引
  final RxInt selectedModuleIndex = 0.obs;
  
  /// 可用的功能模块列表
  final List<ModuleInfo> modules = [
    ModuleInfo(
      name: 'JSON格式化',
      description: '格式化和美化JSON数据',
      icon: 'assets/icons/json.png',
      route: AppConstants.jsonFormatterRoute,
    ),
    ModuleInfo(
      name: 'ADB管理',
      description: 'Android设备管理和APK安装',
      icon: 'assets/icons/android.png',
      route: AppConstants.adbManagerRoute,
    ),
  ];
  
  @override
  void onInit() {
    super.onInit();
    _initializeApp();
  }
  
  /// 初始化应用程序
  void _initializeApp() {
    // 这里可以添加应用启动时的初始化逻辑
    // 程序员百宝箱启动完成
  }
  
  /// 选择模块
  void selectModule(int index) {
    if (index >= 0 && index < modules.length) {
      selectedModuleIndex.value = index;
    }
  }
  
  /// 导航到指定模块
  void navigateToModule(String route) {
    Get.toNamed(route);
  }
  
  /// 获取当前选中的模块
  ModuleInfo? get selectedModule {
    if (selectedModuleIndex.value >= 0 && selectedModuleIndex.value < modules.length) {
      return modules[selectedModuleIndex.value];
    }
    return null;
  }
  
  /// 重置应用配置
  Future<void> resetAppConfig() async {
    try {
      final configService = Get.find<ConfigService>();
      await configService.resetConfig();
      
      // 显示成功消息
      Get.snackbar(
        '配置重置',
        '应用配置已成功重置',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.primaryContainer,
        colorText: Get.theme.colorScheme.onPrimaryContainer,
      );
    } catch (e) {
      // 显示错误消息
      Get.snackbar(
        '重置失败',
        '配置重置失败：${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.colorScheme.errorContainer,
        colorText: Get.theme.colorScheme.onErrorContainer,
      );
    }
  }
}

/// 模块信息
class ModuleInfo {
  final String name;
  final String description;
  final String icon;
  final String route;
  
  ModuleInfo({
    required this.name,
    required this.description,
    required this.icon,
    required this.route,
  });
}