import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/models/android_device.dart';
import '../../controllers/adb_manager_controller.dart';

/// 设备列表组件
class DeviceListWidget extends GetView<AdbManagerController> {
  const DeviceListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题和刷新按钮
            Row(
              children: [
                Icon(
                  Icons.phone_android,
                  color: Colors.green.shade600,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  '设备管理',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                  ),
                ),
                const Spacer(),
                Obx(() => ElevatedButton.icon(
                  onPressed: controller.canPerformOperations 
                    ? controller.refreshDevices 
                    : null,
                  icon: controller.isLoading.value 
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh, size: 16),
                  label: const Text('刷新'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                )),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // 设备列表
            Expanded(
              child: Obx(() {
                if (!controller.isAdbPathValid.value) {
                  return _buildEmptyState(
                    icon: Icons.settings,
                    title: '请先配置ADB路径',
                    subtitle: '需要有效的ADB路径才能获取设备列表',
                  );
                }
                
                if (controller.isLoading.value && controller.devices.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('正在获取设备列表...'),
                      ],
                    ),
                  );
                }
                
                if (controller.devices.isEmpty) {
                  return _buildEmptyState(
                    icon: Icons.phone_android_outlined,
                    title: '未找到设备',
                    subtitle: '请确保设备已连接并启用USB调试',
                    showRefreshButton: true,
                  );
                }
                
                return ListView.builder(
                  itemCount: controller.devices.length,
                  itemBuilder: (context, index) {
                    final device = controller.devices[index];
                    return _buildDeviceItem(device);
                  },
                );
              }),
            ),
            
            // 选中设备信息
            Obx(() {
              final selectedDevice = controller.selectedDevice.value;
              if (selectedDevice == null) {
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.grey.shade600,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '未选择设备',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                );
              }
              
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.blue.shade200,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: Colors.blue.shade600,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '已选择: ${selectedDevice.model}',
                            style: TextStyle(
                              color: Colors.blue.shade800,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            'ID: ${selectedDevice.id}',
                            style: TextStyle(
                              color: Colors.blue.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: controller.deselectDevice,
                      child: const Text('取消选择'),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  /// 构建设备项
  Widget _buildDeviceItem(AndroidDevice device) {
    return Obx(() {
      final isSelected = controller.selectedDevice.value?.id == device.id;
      
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: isSelected ? Colors.blue.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => controller.selectDevice(device),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected 
                    ? Colors.blue.shade300 
                    : Colors.grey.shade300,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  // 设备图标
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getDeviceStatusColor(device).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      Icons.phone_android,
                      color: _getDeviceStatusColor(device),
                      size: 20,
                    ),
                  ),
                  
                  const SizedBox(width: 12),
                  
                  // 设备信息
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 设备型号
                        Text(
                          device.model,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.grey.shade800,
                          ),
                        ),
                        
                        const SizedBox(height: 2),
                        
                        // 设备ID
                        Text(
                          'ID: ${device.id}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // 状态标签
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getDeviceStatusColor(device).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      device.statusDisplayText,
                      style: TextStyle(
                        fontSize: 12,
                        color: _getDeviceStatusColor(device),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  
                  // 选中指示器
                  if (isSelected) ...[
                    const SizedBox(width: 8),
                    Icon(
                      Icons.check_circle,
                      color: Colors.blue.shade600,
                      size: 20,
                    ),
                  ],
                  
                  // 复制ID按钮
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => _copyDeviceId(device.id),
                    icon: Icon(
                      Icons.copy,
                      size: 16,
                      color: Colors.grey.shade600,
                    ),
                    tooltip: '复制设备ID',
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  /// 构建空状态
  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    bool showRefreshButton = false,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
            Icon(
              icon,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            if (showRefreshButton) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: controller.canPerformOperations 
                  ? controller.refreshDevices 
                  : null,
                icon: const Icon(Icons.refresh),
                label: const Text('重新获取'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
        ],
      );
  }

  /// 获取设备状态颜色
  Color _getDeviceStatusColor(AndroidDevice device) {
    if (device.isOnline) {
      return Colors.green.shade600;
    } else if (device.isUnauthorized) {
      return Colors.orange.shade600;
    } else {
      return Colors.red.shade600;
    }
  }

  /// 复制设备ID
  void _copyDeviceId(String deviceId) {
    Clipboard.setData(ClipboardData(text: deviceId));
    Get.snackbar(
      '已复制',
      '设备ID已复制到剪贴板',
      snackPosition: SnackPosition.TOP,
      backgroundColor: Colors.green.shade100,
      colorText: Colors.green.shade800,
      duration: const Duration(seconds: 2),
    );
  }
}