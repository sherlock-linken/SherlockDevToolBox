import 'package:get/get.dart';
import 'home_controller.dart';
import '../../core/services/config_service.dart';
import '../../core/services/platform_service.dart';

/// 主页绑定
/// 负责主页相关的依赖注入
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // 注册核心服务（如果还没有注册的话）
    if (!Get.isRegistered<PlatformService>()) {
      Get.lazyPut<PlatformService>(() => PlatformService());
    }
    
    if (!Get.isRegistered<ConfigService>()) {
      Get.lazyPut<ConfigService>(() => ConfigService());
    }
    
    // 注册主页控制器
    Get.lazyPut<HomeController>(() => HomeController());
  }
}