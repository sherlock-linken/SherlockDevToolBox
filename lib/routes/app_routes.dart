import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/constants/app_constants.dart';
import 'app_pages.dart';

/// 应用程序路由配置
class AppRoutes {
  /// 初始路由
  static const String initial = AppConstants.homeRoute;
  
  /// 所有路由页面
  static final routes = AppPages.routes;
  
  /// 路由中间件
  static final middlewares = <GetMiddleware>[];
  
  /// 未知路由处理
  static GetPage unknownRoute = GetPage(
    name: '/unknown',
    page: () => const UnknownRoutePage(),
  );
}

/// 未知路由页面
class UnknownRoutePage extends StatelessWidget {
  const UnknownRoutePage({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('页面未找到'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              '页面未找到',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 8),
            Text(
              '请检查路由配置',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}