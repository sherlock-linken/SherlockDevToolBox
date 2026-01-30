import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// 工具模块接口
/// 定义所有工具模块必须实现的基本功能
abstract class IToolModule {
  /// 模块名称
  String get name;
  
  /// 模块描述
  String get description;
  
  /// 模块视图
  Widget get view;
  
  /// 模块控制器
  GetxController get controller;
  
  /// 初始化模块
  void initialize();
  
  /// 释放模块资源
  void dispose();
}