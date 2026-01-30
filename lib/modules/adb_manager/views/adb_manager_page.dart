import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/adb_manager_controller.dart';
import 'widgets/adb_path_config_widget.dart';
import 'widgets/device_list_widget.dart';
import 'widgets/apk_install_widget.dart';

/// ADB管理主页面
class AdbManagerPage extends GetView<AdbManagerController> {
  const AdbManagerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ADB管理'),
        backgroundColor: Colors.blue.shade50,
        foregroundColor: Colors.blue.shade800,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Container(
        color: Colors.grey.shade50,
        child: const Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ADB路径配置区域
              AdbPathConfigWidget(),
              
              SizedBox(height: 16),
              
              // 设备管理和APK安装区域
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 设备列表区域
                    Expanded(
                      flex: 1,
                      child: DeviceListWidget(),
                    ),
                    
                    SizedBox(width: 16),
                    
                    // APK安装区域
                    Expanded(
                      flex: 1,
                      child: ApkInstallWidget(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}