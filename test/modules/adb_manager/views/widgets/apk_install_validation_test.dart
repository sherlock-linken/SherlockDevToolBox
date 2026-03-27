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
import '../../../../../lib/modules/adb_manager/views/widgets/apk_install_widget.dart';

/// 验证条件检查显示
void _verifyConditionChecks(
  WidgetTester tester,
  Map<String, dynamic> scenario,
) {
  // 验证ADB路径配置检查
  final adbCondition = find.textContaining('✓ ADB路径已配置');
  expect(
    adbCondition,
    findsOneWidget,
    reason: 'Should show ADB path condition check',
  );

  // 验证设备选择检查
  final deviceCondition = find.textContaining('✓ 设备已选择');
  expect(
    deviceCondition,
    findsOneWidget,
    reason: 'Should show device selection condition check',
  );

  // 验证设备在线检查
  final onlineCondition = find.textContaining('✓ 设备在线');
  expect(
    onlineCondition,
    findsOneWidget,
    reason: 'Should show device online condition check',
  );

  // 验证APK文件选择检查
  final apkCondition = find.textContaining('✓ APK文件已选择');
  expect(
    apkCondition,
    findsOneWidget,
    reason: 'Should show APK file selection condition check',
  );
}

/// 查找安装按钮
Finder _findInstallButton() {
  // 首先尝试通过文本查找
  final buttonByText = find.text('安装APK');
  if (buttonByText.evaluate().isNotEmpty) {
    return buttonByText;
  }

  // 如果找不到，尝试通过加载状态文本查找
  final loadingButtonByText = find.text('正在安装...');
  if (loadingButtonByText.evaluate().isNotEmpty) {
    return loadingButtonByText;
  }

  // 最后尝试通过按钮类型查找
  final buttonsByType = find.byType(ElevatedButton);
  if (buttonsByType.evaluate().isNotEmpty) {
    return buttonsByType.first;
  }

  throw StateError('Could not find install button');
}

/// APK安装前验证属性测试
/// **Feature: programmer-toolbox, Property 15: 安装前验证**
/// **验证：需求 4.3, 4.7, 4.8**
void main() {
  group('ApkInstallWidget Validation Property Tests', () {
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

    /// **属性 15: 安装前验证**
    /// *对于任何*APK安装请求，应该验证设备选择状态和APK路径有效性，并提供相应提示
    /// **验证：需求 4.3, 4.7, 4.8**
    testWidgets(
      'Property 15: Pre-installation validation - should validate device selection and APK path validity for any installation request',
      (WidgetTester tester) async {
        final faker = Faker();

        await tester.pumpWidget(
          GetMaterialApp(home: Scaffold(body: ApkInstallWidget())),
        );

        await tester.pumpAndSettle();

        // 测试所有可能的验证状态组合
        final validationScenarios = [
          // 场景1: 无ADB路径
          {
            'adbPathValid': false,
            'deviceSelected': false,
            'apkPath': '',
            'expectedCanInstall': false,
            'description': 'No ADB path configured',
          },
          // 场景2: 有ADB路径，无设备选择
          {
            'adbPathValid': true,
            'deviceSelected': false,
            'apkPath': '',
            'expectedCanInstall': false,
            'description': 'ADB configured but no device selected',
          },
          // 场景3: 有ADB路径和设备，无APK路径
          {
            'adbPathValid': true,
            'deviceSelected': true,
            'apkPath': '',
            'expectedCanInstall': false,
            'description': 'ADB and device configured but no APK path',
          },
          // 场景4: 所有条件满足
          {
            'adbPathValid': true,
            'deviceSelected': true,
            'apkPath': '/path/to/app.apk',
            'expectedCanInstall': true,
            'description': 'All conditions satisfied',
          },
        ];

        for (final scenario in validationScenarios) {
          // 设置测试场景状态
          controller.isAdbPathValid.value = scenario['adbPathValid'] as bool;

          if (scenario['deviceSelected'] as bool) {
            final device = AndroidDevice(
              id: faker.guid.guid(),
              model: faker.company.name(),
              status: 'device', // 在线状态
            );
            controller.selectDevice(device);
          } else {
            controller.selectedDevice.value = null;
          }

          controller.setApkPath(scenario['apkPath'] as String);

          await tester.pumpAndSettle();

          // 验证安装按钮状态
          final installButtonFinder = find.widgetWithText(
            ElevatedButton,
            '安装APK',
          );
          expect(
            installButtonFinder,
            findsOneWidget,
            reason: 'Should find install button',
          );

          final buttonWidget = tester.widget<ElevatedButton>(
            installButtonFinder,
          );
          final isButtonEnabled = buttonWidget.onPressed != null;

          expect(
            isButtonEnabled,
            equals(scenario['expectedCanInstall'] as bool),
            reason:
                'Install button should be ${(scenario['expectedCanInstall'] as bool) ? 'enabled' : 'disabled'} for scenario: ${scenario['description']}',
          );

          // 验证条件检查显示
          _verifyConditionChecks(tester, scenario);

          // 如果按钮被禁用，验证相应的错误提示逻辑
          if (!isButtonEnabled) {
            // 尝试点击禁用的按钮（应该没有效果）
            await tester.tap(installButtonFinder);
            await tester.pumpAndSettle();

            // 验证没有开始安装过程
            expect(
              controller.isLoading.value,
              isFalse,
              reason:
                  'Should not start installation when conditions are not met',
            );
          }
        }
      },
    );

    /// 属性测试：设备离线状态验证
    testWidgets('Property: Offline device validation', (
      WidgetTester tester,
    ) async {
      final faker = Faker();

      await tester.pumpWidget(
        GetMaterialApp(home: Scaffold(body: ApkInstallWidget())),
      );

      await tester.pumpAndSettle();

      // 测试不同设备状态
      final deviceStatuses = ['offline', 'unauthorized', 'device'];

      for (final status in deviceStatuses) {
        controller.isAdbPathValid.value = true;
        controller.setApkPath('/path/to/app.apk');

        final device = AndroidDevice(
          id: faker.guid.guid(),
          model: faker.company.name(),
          status: status,
        );

        controller.selectDevice(device);
        await tester.pumpAndSettle();

        // 验证安装按钮状态
        final installButtonFinder = find.widgetWithText(
          ElevatedButton,
          '安装APK',
        );
        expect(
          installButtonFinder,
          findsOneWidget,
          reason: 'Should find install button',
        );

        final buttonWidget = tester.widget<ElevatedButton>(installButtonFinder);
        final isButtonEnabled = buttonWidget.onPressed != null;

        final shouldBeEnabled = status == 'device'; // 只有在线设备才能安装
        expect(
          isButtonEnabled,
          equals(shouldBeEnabled),
          reason:
              'Install button should be ${shouldBeEnabled ? 'enabled' : 'disabled'} for device status: $status',
        );

        // 验证设备在线状态检查
        final onlineCondition = find.textContaining('✓ 设备在线');
        expect(
          onlineCondition,
          findsOneWidget,
          reason: 'Should show device online condition check',
        );
      }
    });

    /// 属性测试：APK路径格式验证
    testWidgets('Property: APK path format validation', (
      WidgetTester tester,
    ) async {
      final faker = Faker();

      await tester.pumpWidget(
        GetMaterialApp(home: Scaffold(body: ApkInstallWidget())),
      );

      await tester.pumpAndSettle();

      // 设置基本条件
      controller.isAdbPathValid.value = true;
      final device = AndroidDevice(
        id: faker.guid.guid(),
        model: faker.company.name(),
        status: 'device',
      );
      controller.selectDevice(device);

      // 测试各种APK路径格式
      final pathTestCases = [
        {'path': '', 'valid': false, 'description': 'Empty path'},
        {'path': '   ', 'valid': false, 'description': 'Whitespace only path'},
        {
          'path': '/valid/path/app.apk',
          'valid': true,
          'description': 'Valid APK path',
        },
        {
          'path': 'C:\\valid\\path\\app.apk',
          'valid': true,
          'description': 'Valid Windows APK path',
        },
        {
          'path': '/path/without/extension',
          'valid': true,
          'description': 'Path without extension (still valid for input)',
        },
        {
          'path': '/path/with/app.txt',
          'valid': true,
          'description': 'Non-APK extension (still valid for input)',
        },
      ];

      for (final testCase in pathTestCases) {
        controller.setApkPath(testCase['path'] as String);
        await tester.pumpAndSettle();

        final installButtonFinder = find.widgetWithText(
          ElevatedButton,
          '安装APK',
        );
        expect(
          installButtonFinder,
          findsOneWidget,
          reason: 'Should find install button',
        );

        final buttonWidget = tester.widget<ElevatedButton>(installButtonFinder);
        final isButtonEnabled = buttonWidget.onPressed != null;

        final expectedEnabled =
            testCase['valid'] as bool &&
            (testCase['path'] as String).trim().isNotEmpty;
        expect(
          isButtonEnabled,
          equals(expectedEnabled),
          reason:
              'Install button should be ${expectedEnabled ? 'enabled' : 'disabled'} for ${testCase['description']}: "${testCase['path']}"',
        );

        // 验证APK文件选择条件检查
        final apkCondition = find.textContaining('✓ APK文件已选择');
        expect(
          apkCondition,
          findsOneWidget,
          reason: 'Should show APK file selection condition check',
        );
      }
    });

    /// 属性测试：实时验证状态更新
    testWidgets('Property: Real-time validation status updates', (
      WidgetTester tester,
    ) async {
      final faker = Faker();

      await tester.pumpWidget(
        GetMaterialApp(home: Scaffold(body: ApkInstallWidget())),
      );

      await tester.pumpAndSettle();

      // 逐步满足安装条件，验证实时更新

      // 步骤1: 初始状态 - 所有条件都不满足
      expect(
        controller.canInstallApk,
        isFalse,
        reason: 'Initially, installation should not be possible',
      );

      // 步骤2: 配置ADB路径
      controller.isAdbPathValid.value = true;
      await tester.pumpAndSettle();
      expect(
        controller.canInstallApk,
        isFalse,
        reason: 'With only ADB path, installation should still not be possible',
      );

      // 步骤3: 选择设备
      final device = AndroidDevice(
        id: faker.guid.guid(),
        model: faker.company.name(),
        status: 'device',
      );
      controller.selectDevice(device);
      await tester.pumpAndSettle();
      expect(
        controller.canInstallApk,
        isFalse,
        reason:
            'With ADB path and device, but no APK, installation should still not be possible',
      );

      // 步骤4: 设置APK路径
      controller.setApkPath('/path/to/app.apk');
      await tester.pumpAndSettle();
      expect(
        controller.canInstallApk,
        isTrue,
        reason: 'With all conditions met, installation should be possible',
      );

      // 步骤5: 移除APK路径
      controller.setApkPath('');
      await tester.pumpAndSettle();
      expect(
        controller.canInstallApk,
        isFalse,
        reason: 'After removing APK path, installation should not be possible',
      );

      // 步骤6: 取消设备选择
      controller.setApkPath('/path/to/app.apk'); // 重新设置APK路径
      controller.deselectDevice();
      await tester.pumpAndSettle();
      expect(
        controller.canInstallApk,
        isFalse,
        reason: 'After deselecting device, installation should not be possible',
      );
    });

    /// 属性测试：错误消息显示
    testWidgets('Property: Error message display for validation failures', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        GetMaterialApp(home: Scaffold(body: ApkInstallWidget())),
      );

      await tester.pumpAndSettle();

      // 测试各种错误场景的消息显示
      final errorScenarios = [
        {
          'setup': () {
            controller.isAdbPathValid.value = false;
            controller.selectedDevice.value = null;
            controller.setApkPath('');
          },
          'expectedError': '请先设置有效的ADB路径',
          'description': 'Invalid ADB path error',
        },
        {
          'setup': () {
            controller.isAdbPathValid.value = true;
            controller.selectedDevice.value = null;
            controller.setApkPath('/path/to/app.apk');
          },
          'expectedError': '请先选择目标设备',
          'description': 'No device selected error',
        },
        {
          'setup': () {
            controller.isAdbPathValid.value = true;
            final device = AndroidDevice(
              id: 'test',
              model: 'Test',
              status: 'device',
            );
            controller.selectDevice(device);
            controller.setApkPath('');
          },
          'expectedError': '请先选择APK文件',
          'description': 'No APK file selected error',
        },
      ];

      for (final scenario in errorScenarios) {
        // 设置场景
        (scenario['setup'] as Function)();

        // 尝试安装（应该失败并显示错误）
        await controller.installApk();
        await tester.pumpAndSettle();

        // 验证错误消息
        expect(
          controller.hasError.value,
          isTrue,
          reason: 'Should have error for scenario: ${scenario['description']}',
        );
        expect(
          controller.errorMessage.value,
          equals(scenario['expectedError']),
          reason:
              'Should show correct error message for scenario: ${scenario['description']}',
        );
      }
    });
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
