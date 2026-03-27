import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../viewmodels/adb_manager_view_model.dart';
import 'widgets/adb_path_config_widget.dart';
import 'widgets/device_list_widget.dart';
import 'widgets/apk_install_widget.dart';

/// ADB管理主页面
class AdbManagerPage extends GetView<AdbManagerViewModel> {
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
              // 顶部配置区：设置或自动检测 ADB 可执行文件路径。
              AdbPathConfigWidget(),

              SizedBox(height: 16),

              // 主工作区：左侧管理设备，右侧处理 APK 安装。
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 设备区域：刷新设备、查看状态并选择目标设备。
                    Expanded(flex: 1, child: DeviceListWidget()),

                    SizedBox(width: 16),

                    // 安装区域：选择 APK 文件并执行安装或清理操作。
                    Expanded(flex: 1, child: ApkInstallWidget()),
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
