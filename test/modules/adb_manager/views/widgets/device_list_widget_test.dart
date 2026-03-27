import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:faker/faker.dart';

import '../../../../../lib/core/models/android_device.dart';
import '../../../../../lib/core/models/app_config.dart';
import '../../../../../lib/core/services/config_service.dart';
import '../../../../../lib/core/services/platform_service.dart';
import '../../../../../lib/modules/adb_manager/viewmodels/adb_manager_view_model.dart';
import '../../../../../lib/modules/adb_manager/services/adb_service.dart';
import '../../../../../lib/modules/adb_manager/views/widgets/device_list_widget.dart';

/// 设备UI属性测试
/// **Feature: programmer-toolbox, Property 10: 设备信息显示**
/// **验证：需求 3.3**
void main() {
  group('DeviceListWidget Property Tests', () {
    late AdbManagerViewModel controller;
    late AdbService mockAdbService;
    late ConfigService mockConfigService;
    late PlatformService mockPlatformService;

    setUp(() {
      // 初始化GetX
      Get.testMode = true;

      // 创建模拟服务
      mockPlatformService = MockPlatformService();
      mockAdbService = MockAdbService();
      mockConfigService = MockConfigService();

      // 注册依赖
      Get.put<PlatformService>(mockPlatformService);
      Get.put<AdbService>(mockAdbService);
      Get.put<ConfigService>(mockConfigService);

      // 创建控制器
      controller = AdbManagerViewModel(mockAdbService, mockConfigService);
      Get.put<AdbManagerViewModel>(controller);
    });

    tearDown(() {
      Get.reset();
    });

    /// **属性 10: 设备信息显示**
    /// *对于任何*Android设备，显示时应该包含设备的model名称和序列号
    /// **验证：需求 3.3**
    testWidgets(
      'Property 10: Device information display - should show model name and serial number for any Android device',
      (WidgetTester tester) async {
        // 生成随机设备数据进行属性测试
        final faker = Faker();

        for (int i = 0; i < 20; i++) {
          // 生成随机设备信息
          final deviceId = faker.guid.guid();
          final deviceModel = faker.randomGenerator.element([
            'Samsung Galaxy S21',
            'Google Pixel 6',
            'OnePlus 9',
            'Xiaomi Mi 11',
            'Huawei P40',
            'iPhone 13', // 虽然不是Android，但测试数据多样性
            faker.company.name() + ' ' + faker.randomGenerator.string(10),
          ]);
          final deviceStatus = faker.randomGenerator.element([
            'device',
            'offline',
            'unauthorized',
          ]);

          final device = AndroidDevice(
            id: deviceId,
            model: deviceModel,
            status: deviceStatus,
          );

          // 设置控制器状态
          controller.isAdbPathValid.value = true;
          controller.devices.clear();
          controller.devices.add(device);

          // 构建widget
          await tester.pumpWidget(
            GetMaterialApp(home: Scaffold(body: DeviceListWidget())),
          );

          await tester.pumpAndSettle();

          // 验证设备信息显示
          // 1. 设备型号应该显示
          expect(
            find.text(deviceModel),
            findsOneWidget,
            reason: 'Device model "$deviceModel" should be displayed',
          );

          // 2. 设备ID应该显示
          expect(
            find.textContaining('ID: $deviceId'),
            findsOneWidget,
            reason:
                'Device ID "$deviceId" should be displayed with "ID:" prefix',
          );

          // 3. 设备状态应该显示
          final expectedStatusText = device.statusDisplayText;
          expect(
            find.text(expectedStatusText),
            findsOneWidget,
            reason: 'Device status "$expectedStatusText" should be displayed',
          );

          // 4. 设备图标应该存在
          expect(
            find.byIcon(Icons.phone_android),
            findsAtLeastNWidgets(1),
            reason: 'Device icon should be displayed',
          );

          // 5. 验证设备信息的完整性 - 所有必要信息都应该可见
          final deviceInfoTexts = [
            deviceModel,
            'ID: $deviceId',
            expectedStatusText,
          ];
          for (final text in deviceInfoTexts) {
            final textWidget = tester.widget<Text>(find.text(text).first);
            expect(
              textWidget.data,
              equals(text),
              reason: 'Device information text should match exactly',
            );
          }

          // 6. 验证设备项是可交互的
          expect(
            find.byType(InkWell),
            findsAtLeastNWidgets(1),
            reason: 'Device item should be interactive (InkWell)',
          );

          // 清理以准备下一次迭代
          await tester.binding.delayed(Duration.zero);
        }
      },
    );

    /// 属性测试：设备列表为空时的显示
    testWidgets('Property: Empty device list should show appropriate message', (
      WidgetTester tester,
    ) async {
      // 设置空设备列表
      controller.isAdbPathValid.value = true;
      controller.devices.clear();

      await tester.pumpWidget(
        GetMaterialApp(home: Scaffold(body: DeviceListWidget())),
      );

      await tester.pumpAndSettle();

      // 验证空状态显示
      expect(find.text('未找到设备'), findsOneWidget);
      expect(find.text('请确保设备已连接并启用USB调试'), findsOneWidget);
      expect(find.byIcon(Icons.phone_android_outlined), findsOneWidget);
    });

    /// 属性测试：ADB路径无效时的显示
    testWidgets(
      'Property: Invalid ADB path should show configuration message',
      (WidgetTester tester) async {
        // 设置无效ADB路径
        controller.isAdbPathValid.value = false;

        await tester.pumpWidget(
          GetMaterialApp(home: Scaffold(body: DeviceListWidget())),
        );

        await tester.pumpAndSettle();

        // 验证配置提示显示
        expect(find.text('请先配置ADB路径'), findsOneWidget);
        expect(find.text('需要有效的ADB路径才能获取设备列表'), findsOneWidget);
        expect(find.byIcon(Icons.settings), findsOneWidget);
      },
    );

    /// 属性测试：设备选择状态显示
    testWidgets(
      'Property: Device selection state should be visually indicated',
      (WidgetTester tester) async {
        final faker = Faker();
        final device = AndroidDevice(
          id: faker.guid.guid(),
          model: faker.company.name(),
          status: 'device',
        );

        controller.isAdbPathValid.value = true;
        controller.devices.clear();
        controller.devices.add(device);

        await tester.pumpWidget(
          GetMaterialApp(home: Scaffold(body: DeviceListWidget())),
        );

        await tester.pumpAndSettle();

        // 初始状态：未选择
        expect(find.byIcon(Icons.check_circle), findsNothing);

        // 选择设备
        controller.selectDevice(device);
        await tester.pumpAndSettle();

        // 验证选择状态显示
        expect(find.byIcon(Icons.check_circle), findsAtLeastNWidgets(1));
        expect(find.textContaining('已选择: ${device.model}'), findsOneWidget);
      },
    );
  });
}

/// 模拟ADB服务
class MockAdbService extends AdbService {
  MockAdbService() : super(MockPlatformService());

  @override
  Future<String?> detectAdbPath() async => '/mock/adb/path';

  @override
  Future<bool> validateAdbPath(String path) async => true;

  @override
  Future<List<AndroidDevice>> getConnectedDevicesWithModel(
    String adbPath,
  ) async => [];

  @override
  Future<bool> installApk(
    String adbPath,
    String deviceId,
    String apkPath,
  ) async => true;

  @override
  Future<bool> stopAdbServer(String adbPath) async => true;

  @override
  Future<bool> startAdbServer(String adbPath) async => true;
}

/// 模拟平台服务
class MockPlatformService extends PlatformService {
  @override
  Future<String?> detectExecutablePath(String executableName) async =>
      '/mock/path';

  @override
  Future<ProcessResult> executeCommand(
    String command,
    List<String> args,
  ) async {
    return ProcessResult(0, 0, '', '');
  }

  @override
  bool get isWindows => false;

  @override
  bool get isMacOS => true;
}

/// 模拟配置服务
class MockConfigService extends ConfigService {
  final AppConfig _mockConfig = AppConfig();

  @override
  AppConfig get config => _mockConfig;

  @override
  Future<void> updateAdbPath(String? path) async {}

  @override
  Future<void> saveConfig(AppConfig newConfig) async {}

  @override
  Future<void> onInit() async {}
}
