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

/// APK安装执行属性测试
/// **Feature: programmer-toolbox, Property 16: APK安装执行**
/// **验证：需求 4.4**
void main() {
  group('ApkInstallWidget Execution Property Tests', () {
    late AdbManagerViewModel controller;
    late MockAdbService mockAdbService;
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

    /// **属性 16: APK安装执行**
    /// *对于任何*有效的安装条件（已选择设备且APK路径有效），应该执行adb install命令
    /// **验证：需求 4.4**
    testWidgets(
      'Property 16: APK installation execution - should execute adb install command for any valid installation conditions',
      (WidgetTester tester) async {
        final faker = Faker();

        await tester.pumpWidget(
          GetMaterialApp(home: Scaffold(body: ApkInstallWidget())),
        );

        await tester.pumpAndSettle();

        // 测试多种有效的安装场景
        for (int i = 0; i < 20; i++) {
          // 生成随机但有效的安装条件
          final deviceId = faker.guid.guid();
          final deviceModel = faker.company.name();
          final apkPath = _generateRandomApkPath(faker);
          final adbPath = _generateRandomAdbPath(faker);

          // 设置有效的安装条件
          controller.isAdbPathValid.value = true;
          controller.adbPath.value = adbPath;

          final device = AndroidDevice(
            id: deviceId,
            model: deviceModel,
            status: 'device', // 确保设备在线
          );
          controller.selectDevice(device);
          controller.setApkPath(apkPath);

          await tester.pumpAndSettle();

          // 验证安装条件满足
          expect(
            controller.canInstallApk,
            isTrue,
            reason:
                'Installation conditions should be satisfied for iteration $i',
          );

          // 重置模拟服务状态
          mockAdbService.resetCallHistory();
          mockAdbService.setInstallResult(true); // 设置安装成功

          // 执行安装
          final installButton = find.byType(ElevatedButton).first;
          await tester.tap(installButton);
          await tester.pumpAndSettle();

          // 等待异步操作完成
          await tester.pump(const Duration(milliseconds: 100));

          // 验证adb install命令被调用
          expect(
            mockAdbService.installApkCalled,
            isTrue,
            reason:
                'installApk should be called for valid conditions in iteration $i',
          );
          expect(
            mockAdbService.lastInstallAdbPath,
            equals(adbPath),
            reason:
                'Should use correct ADB path for installation in iteration $i',
          );
          expect(
            mockAdbService.lastInstallDeviceId,
            equals(deviceId),
            reason:
                'Should use correct device ID for installation in iteration $i',
          );
          expect(
            mockAdbService.lastInstallApkPath,
            equals(apkPath),
            reason:
                'Should use correct APK path for installation in iteration $i',
          );

          // 验证安装过程中的UI状态
          // 注意：由于异步操作，可能需要等待状态更新
          await tester.pump(const Duration(milliseconds: 50));

          // 验证成功状态
          expect(
            controller.hasError.value,
            isFalse,
            reason:
                'Should not have error after successful installation in iteration $i',
          );
          expect(
            controller.statusMessage.value,
            contains('安装成功'),
            reason:
                'Should show success message after installation in iteration $i',
          );
        }
      },
    );

    /// 属性测试：安装过程中的加载状态
    testWidgets('Property: Loading state during installation process', (
      WidgetTester tester,
    ) async {
      final faker = Faker();

      await tester.pumpWidget(
        GetMaterialApp(home: Scaffold(body: ApkInstallWidget())),
      );

      await tester.pumpAndSettle();

      // 设置有效的安装条件
      controller.isAdbPathValid.value = true;
      final device = AndroidDevice(
        id: faker.guid.guid(),
        model: faker.company.name(),
        status: 'device',
      );
      controller.selectDevice(device);
      controller.setApkPath('/path/to/app.apk');

      // 设置模拟服务延迟响应
      mockAdbService.setInstallDelay(const Duration(milliseconds: 200));
      mockAdbService.setInstallResult(true);

      await tester.pumpAndSettle();

      // 开始安装
      final installButton = find.byType(ElevatedButton).first;
      await tester.tap(installButton);

      // 立即检查加载状态
      await tester.pump(const Duration(milliseconds: 10));

      // 验证加载状态
      expect(
        controller.isLoading.value,
        isTrue,
        reason: 'Should show loading state during installation',
      );
      expect(
        controller.statusMessage.value,
        contains('正在安装'),
        reason: 'Should show installation progress message',
      );

      // 验证按钮状态变化
      final buttonWidget = tester.widget<ElevatedButton>(installButton);
      expect(
        buttonWidget.onPressed,
        isNull,
        reason: 'Install button should be disabled during installation',
      );

      // 等待安装完成
      await tester.pumpAndSettle();

      // 验证加载状态结束
      expect(
        controller.isLoading.value,
        isFalse,
        reason: 'Should not show loading state after installation completes',
      );
    });

    /// 属性测试：并发安装请求处理
    testWidgets('Property: Concurrent installation request handling', (
      WidgetTester tester,
    ) async {
      final faker = Faker();

      await tester.pumpWidget(
        GetMaterialApp(home: Scaffold(body: ApkInstallWidget())),
      );

      await tester.pumpAndSettle();

      // 设置有效的安装条件
      controller.isAdbPathValid.value = true;
      final device = AndroidDevice(
        id: faker.guid.guid(),
        model: faker.company.name(),
        status: 'device',
      );
      controller.selectDevice(device);
      controller.setApkPath('/path/to/app.apk');

      // 设置模拟服务延迟响应
      mockAdbService.setInstallDelay(const Duration(milliseconds: 100));
      mockAdbService.setInstallResult(true);

      await tester.pumpAndSettle();

      // 快速连续点击安装按钮
      final installButton = find.byType(ElevatedButton).first;

      await tester.tap(installButton);
      await tester.pump(const Duration(milliseconds: 10));

      // 第二次点击应该被忽略（按钮已禁用）
      await tester.tap(installButton);
      await tester.pump(const Duration(milliseconds: 10));

      // 第三次点击应该被忽略
      await tester.tap(installButton);
      await tester.pumpAndSettle();

      // 验证只调用了一次安装
      expect(
        mockAdbService.installCallCount,
        equals(1),
        reason: 'Should only call install once even with multiple button taps',
      );
    });

    /// 属性测试：不同设备状态的安装执行
    testWidgets(
      'Property: Installation execution for different device states',
      (WidgetTester tester) async {
        final faker = Faker();

        await tester.pumpWidget(
          GetMaterialApp(home: Scaffold(body: ApkInstallWidget())),
        );

        await tester.pumpAndSettle();

        // 测试不同设备状态
        final deviceStates = [
          {
            'status': 'device',
            'shouldInstall': true,
            'description': 'Online device',
          },
          {
            'status': 'offline',
            'shouldInstall': false,
            'description': 'Offline device',
          },
          {
            'status': 'unauthorized',
            'shouldInstall': false,
            'description': 'Unauthorized device',
          },
        ];

        for (final state in deviceStates) {
          // 重置状态
          mockAdbService.resetCallHistory();
          controller.isAdbPathValid.value = true;
          controller.setApkPath('/path/to/app.apk');

          final device = AndroidDevice(
            id: faker.guid.guid(),
            model: faker.company.name(),
            status: state['status'] as String,
          );
          controller.selectDevice(device);

          await tester.pumpAndSettle();

          // 尝试安装
          if (state['shouldInstall'] as bool) {
            // 对于在线设备，应该能够安装
            expect(
              controller.canInstallApk,
              isTrue,
              reason: 'Should be able to install on ${state['description']}',
            );

            final installButtons = find.byType(ElevatedButton);
            if (installButtons.evaluate().isNotEmpty) {
              final installButton = installButtons.first;
              await tester.tap(installButton);
              await tester.pumpAndSettle();

              expect(
                mockAdbService.installApkCalled,
                isTrue,
                reason: 'Should call install for ${state['description']}',
              );
            }
          } else {
            // 对于离线或未授权设备，不应该能够安装
            expect(
              controller.canInstallApk,
              isFalse,
              reason:
                  'Should not be able to install on ${state['description']}',
            );

            // 尝试直接调用安装方法
            await controller.installApk();
            await tester.pumpAndSettle();

            expect(
              mockAdbService.installApkCalled,
              isFalse,
              reason: 'Should not call install for ${state['description']}',
            );
            expect(
              controller.hasError.value,
              isTrue,
              reason: 'Should show error for ${state['description']}',
            );
          }
        }
      },
    );

    /// 属性测试：安装参数传递的正确性
    testWidgets('Property: Correct parameter passing for installation', (
      WidgetTester tester,
    ) async {
      final faker = Faker();

      await tester.pumpWidget(
        GetMaterialApp(home: Scaffold(body: ApkInstallWidget())),
      );

      await tester.pumpAndSettle();

      // 测试多组不同的参数组合
      final parameterSets = [
        {
          'adbPath': '/usr/local/bin/adb',
          'deviceId': 'emulator-5554',
          'apkPath': '/home/user/app.apk',
        },
        {
          'adbPath': 'C:\\Android\\Sdk\\platform-tools\\adb.exe',
          'deviceId': 'ABC123DEF456',
          'apkPath': 'C:\\Users\\test\\myapp.apk',
        },
        // 生成随机参数组合
        for (int i = 0; i < 10; i++)
          {
            'adbPath': _generateRandomAdbPath(faker),
            'deviceId': faker.guid.guid(),
            'apkPath': _generateRandomApkPath(faker),
          },
      ];

      for (final params in parameterSets) {
        // 重置模拟服务
        mockAdbService.resetCallHistory();
        mockAdbService.setInstallResult(true);

        // 设置参数
        controller.isAdbPathValid.value = true;
        controller.adbPath.value = params['adbPath'] as String;

        final device = AndroidDevice(
          id: params['deviceId'] as String,
          model: faker.company.name(),
          status: 'device',
        );
        controller.selectDevice(device);
        controller.setApkPath(params['apkPath'] as String);

        await tester.pumpAndSettle();

        // 执行安装
        final installButtons = find.byType(ElevatedButton);
        if (installButtons.evaluate().isNotEmpty) {
          final installButton = installButtons.first;
          await tester.tap(installButton);
          await tester.pumpAndSettle();

          // 验证参数传递正确
          expect(
            mockAdbService.lastInstallAdbPath,
            equals(params['adbPath']),
            reason: 'ADB path should be passed correctly',
          );
          expect(
            mockAdbService.lastInstallDeviceId,
            equals(params['deviceId']),
            reason: 'Device ID should be passed correctly',
          );
          expect(
            mockAdbService.lastInstallApkPath,
            equals(params['apkPath']),
            reason: 'APK path should be passed correctly',
          );
        }
      }
    });
  });
}

/// 生成随机APK路径
String _generateRandomApkPath(Faker faker) {
  final isWindows = faker.randomGenerator.boolean();
  final separator = isWindows ? '\\' : '/';
  final drive = isWindows
      ? '${faker.randomGenerator.element(['C', 'D', 'E'])}:'
      : '';

  final pathParts = <String>[];
  if (!isWindows) pathParts.add(''); // 根路径

  final dirCount = faker.randomGenerator.integer(4, min: 1);
  for (int i = 0; i < dirCount; i++) {
    pathParts.add(faker.lorem.word());
  }

  final fileName = '${faker.lorem.word()}.apk';
  pathParts.add(fileName);

  return drive + pathParts.join(separator);
}

/// 生成随机ADB路径
String _generateRandomAdbPath(Faker faker) {
  final isWindows = faker.randomGenerator.boolean();
  final separator = isWindows ? '\\' : '/';
  final drive = isWindows
      ? '${faker.randomGenerator.element(['C', 'D', 'E'])}:'
      : '';
  final executable = isWindows ? 'adb.exe' : 'adb';

  final pathParts = <String>[];
  if (!isWindows) pathParts.add(''); // 根路径

  if (isWindows) {
    pathParts.addAll(['Android', 'Sdk', 'platform-tools']);
  } else {
    pathParts.addAll(['usr', 'local', 'bin']);
  }

  pathParts.add(executable);

  return drive + pathParts.join(separator);
}

/// 增强的模拟ADB服务
class MockAdbService extends AdbService {
  bool installApkCalled = false;
  String? lastInstallAdbPath;
  String? lastInstallDeviceId;
  String? lastInstallApkPath;
  int installCallCount = 0;
  bool _installResult = true;
  Duration _installDelay = Duration.zero;

  MockAdbService() : super(MockPlatformService());

  void resetCallHistory() {
    installApkCalled = false;
    lastInstallAdbPath = null;
    lastInstallDeviceId = null;
    lastInstallApkPath = null;
    installCallCount = 0;
  }

  void setInstallResult(bool result) {
    _installResult = result;
  }

  void setInstallDelay(Duration delay) {
    _installDelay = delay;
  }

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
  ) async {
    installApkCalled = true;
    lastInstallAdbPath = adbPath;
    lastInstallDeviceId = deviceId;
    lastInstallApkPath = apkPath;
    installCallCount++;

    if (_installDelay > Duration.zero) {
      await Future.delayed(_installDelay);
    }

    return _installResult;
  }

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
