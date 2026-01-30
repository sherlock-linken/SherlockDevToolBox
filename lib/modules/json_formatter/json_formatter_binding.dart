import 'package:get/get.dart';
import 'controllers/json_formatter_controller.dart';

/// JSON格式化模块绑定
/// 负责依赖注入和控制器初始化
class JsonFormatterBinding extends Bindings {
  @override
  void dependencies() {
    // 注册JSON格式化控制器
    Get.lazyPut<JsonFormatterController>(
      () => JsonFormatterController(),
    );
  }
}