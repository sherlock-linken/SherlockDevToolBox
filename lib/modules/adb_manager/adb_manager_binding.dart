import 'package:get/get.dart';
import '../../core/services/config_service.dart';
import '../../core/services/platform_service.dart';
import 'services/adb_service.dart';
import 'viewmodels/adb_manager_view_model.dart';

/// ADB管理模块依赖绑定
class AdbManagerBinding extends Bindings {
  @override
  void dependencies() {
    // 注册ADB服务
    Get.lazyPut<AdbService>(() => AdbService(Get.find<PlatformService>()));

    Get.lazyPut<AdbManagerViewModel>(
      () => AdbManagerViewModel(
        Get.find<AdbService>(),
        Get.find<ConfigService>(),
      ),
    );
  }
}
