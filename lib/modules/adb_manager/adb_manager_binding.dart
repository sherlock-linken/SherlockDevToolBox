import 'package:get/get.dart';
import '../../core/services/config_service.dart';
import '../../core/services/platform_service.dart';
import 'controllers/adb_manager_controller.dart';
import 'services/adb_service.dart';

/// ADB管理模块依赖绑定
class AdbManagerBinding extends Bindings {
  @override
  void dependencies() {
    // 注册ADB服务
    Get.lazyPut<AdbService>(
      () => AdbService(Get.find<PlatformService>()),
    );
    
    // 注册ADB管理控制器
    Get.lazyPut<AdbManagerController>(
      () => AdbManagerController(
        Get.find<AdbService>(),
        Get.find<ConfigService>(),
      ),
    );
  }
}