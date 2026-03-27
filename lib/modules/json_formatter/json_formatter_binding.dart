import 'package:get/get.dart';
import 'services/json_formatter_service.dart';
import 'viewmodels/json_formatter_view_model.dart';

/// JSON格式化模块绑定
/// 负责依赖注入和控制器初始化
class JsonFormatterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<JsonFormatterService>(() => JsonFormatterService());
    Get.lazyPut<JsonFormatterViewModel>(
      () => JsonFormatterViewModel(Get.find<JsonFormatterService>()),
    );
  }
}
