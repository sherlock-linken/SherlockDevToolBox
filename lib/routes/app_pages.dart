import 'package:get/get.dart';
import '../core/constants/app_constants.dart';
import '../modules/home/home_page.dart';
import '../modules/home/home_binding.dart';
import '../modules/json_formatter/views/json_formatter_page.dart';
import '../modules/json_formatter/json_formatter_binding.dart';
import '../modules/adb_manager/views/adb_manager_page.dart';
import '../modules/adb_manager/adb_manager_binding.dart';

/// 应用程序页面配置
class AppPages {
  /// 所有路由页面
  static final routes = [
    // 主页
    GetPage(
      name: AppConstants.homeRoute,
      page: () => const HomePage(),
      binding: HomeBinding(),
    ),
    
    // JSON格式化页面
    GetPage(
      name: AppConstants.jsonFormatterRoute,
      page: () => const JsonFormatterPage(),
      binding: JsonFormatterBinding(),
    ),
    
    // ADB管理页面
    GetPage(
      name: AppConstants.adbManagerRoute,
      page: () => const AdbManagerPage(),
      binding: AdbManagerBinding(),
    ),
  ];
}