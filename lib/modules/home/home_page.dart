import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'home_controller.dart';
import '../../core/constants/app_constants.dart';

/// 主页视图
class HomePage extends GetView<HomeController> {
  const HomePage({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        automaticallyImplyLeading: false, // 主页不显示返回按钮
        actions: [
          // 设置按钮
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              switch (value) {
                case 'reset_config':
                  _showResetConfigDialog(context);
                  break;
                case 'about':
                  _showAboutDialog(context);
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'reset_config',
                child: Row(
                  children: [
                    Icon(Icons.refresh),
                    SizedBox(width: 8),
                    Text('重置配置'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'about',
                child: Row(
                  children: [
                    Icon(Icons.info_outline),
                    SizedBox(width: 8),
                    Text('关于'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 欢迎文本
            Text(
              '欢迎使用程序员百宝箱',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.smallPadding),
            Text(
              '选择您需要的工具开始使用',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: AppConstants.largePadding),
            
            // 功能模块网格
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // 根据屏幕宽度调整网格列数
                  int crossAxisCount = constraints.maxWidth > 800 ? 3 : 2;
                  
                  return GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: AppConstants.defaultPadding,
                      mainAxisSpacing: AppConstants.defaultPadding,
                      childAspectRatio: 1.2,
                    ),
                    itemCount: controller.modules.length,
                    itemBuilder: (context, index) {
                      final module = controller.modules[index];
                      return _buildModuleCard(context, module, index);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  /// 构建模块卡片
  Widget _buildModuleCard(BuildContext context, ModuleInfo module, int index) {
    return Obx(() {
      final isSelected = controller.selectedModuleIndex.value == index;
      
      return Card(
        elevation: isSelected ? 8 : 2,
        color: isSelected ? Theme.of(context).colorScheme.primaryContainer : null,
        child: InkWell(
          onTap: () {
            controller.selectModule(index);
            controller.navigateToModule(module.route);
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 图标占位符
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(32),
                  ),
                  child: Icon(
                    _getModuleIcon(module.name),
                    size: 32,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: AppConstants.defaultPadding),
                
                // 模块名称
                Text(
                  module.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Theme.of(context).colorScheme.onPrimaryContainer : null,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppConstants.smallPadding),
                
                // 模块描述
                Text(
                  module.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isSelected 
                        ? Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.7)
                        : Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
  
  /// 获取模块图标
  IconData _getModuleIcon(String moduleName) {
    switch (moduleName) {
      case 'JSON格式化':
        return Icons.code;
      case 'ADB管理':
        return Icons.phone_android;
      default:
        return Icons.extension;
    }
  }
  
  /// 显示重置配置对话框
  void _showResetConfigDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('重置配置'),
        content: const Text('确定要重置所有应用配置吗？这将清除所有保存的设置，包括ADB路径等。'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.resetAppConfig();
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }
  
  /// 显示关于对话框
  void _showAboutDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('关于程序员百宝箱'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('版本: ${AppConstants.appVersion}'),
            const SizedBox(height: 8),
            const Text('程序员百宝箱是一个为程序员提供常用开发工具的桌面应用程序。'),
            const SizedBox(height: 8),
            const Text('功能包括：'),
            const Text('• JSON格式化和验证'),
            const Text('• Android设备管理和APK安装'),
            const SizedBox(height: 8),
            const Text('支持Mac和Windows平台。'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }
}