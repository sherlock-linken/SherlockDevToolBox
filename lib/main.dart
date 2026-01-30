import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:window_manager/window_manager.dart';
import 'core/constants/app_constants.dart';
import 'core/services/config_service.dart';
import 'core/services/platform_service.dart';
import 'routes/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 初始化窗口管理器
  await windowManager.ensureInitialized();
  
  // 设置窗口选项
  const windowOptions = WindowOptions(
    size: Size(1200, 800),           // 设置默认窗口大小
    minimumSize: Size(800, 600),     // 设置最小窗口大小
    center: true,                    // 窗口居中显示
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.normal,
  );
  
  // 等待窗口准备就绪并应用选项
  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });
  
  // 初始化核心服务
  await _initializeServices();
  
  runApp(const ProgrammerToolboxApp());
}

/// 初始化核心服务
Future<void> _initializeServices() async {
  // 注册平台服务
  Get.put<PlatformService>(PlatformService(), permanent: true);
  
  // 注册并初始化配置服务
  final configService = ConfigService();
  await configService.onInit();
  Get.put<ConfigService>(configService, permanent: true);
}

class ProgrammerToolboxApp extends StatelessWidget {
  const ProgrammerToolboxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.appName,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
        cardTheme: const CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
        cardTheme: const CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
      ),
      themeMode: ThemeMode.system,
      initialRoute: AppRoutes.initial,
      getPages: AppRoutes.routes,
      unknownRoute: AppRoutes.unknownRoute,
      debugShowCheckedModeBanner: false,
    );
  }
}
