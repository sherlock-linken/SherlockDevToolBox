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

/// APK安装失败处理属性测试
/// **Feature: programmer-toolbox, Property 17: 安装失败处理**
/// **验证：需求 4.6**
void main() {
  group('ApkInstallWidget Failure Handling Property Tests', () {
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

    /// **属性 17: 安装失败处理**
    /// *对于任何*APK安装失败的情况，应该显示详细的错误信息
    /// **验证：需求 4.6**
    testWidgets(
      'Property 17: Installation failure handling - should display detailed error information for any APK installation failure',
      (WidgetTester tester) async {
        final faker = Faker();

        await tester.pumpWidget(
          GetMaterialApp(home: Scaffold(body: ApkInstallWidget())),
        );

        await tester.pumpAndSettle();

        // 测试多种安装失败场景
        final failureScenarios = [
          {
            'installResult': false,
            'exception': null,
            'expectedErrorPattern': 'APK安装失败',
            'description': 'Installation returns false',
          },
          {
            'installResult': true,
            'exception': 'INSTALL_FAILED_INSUFFICIENT_STORAGE',
            'expectedErrorPattern': 'INSTALL_FAILED_INSUFFICIENT_STORAGE',
            'description': 'Insufficient storage error',
          },
          {
            'installResult': true,
            'exception': 'INSTALL_FAILED_ALREADY_EXISTS',
            'expectedErrorPattern': 'INSTALL_FAILED_ALREADY_EXISTS',
            'description': 'App already exists error',
          },
          {
            'installResult': true,
            'exception': 'INSTALL_FAILED_INVALID_APK',
            'expectedErrorPattern': 'INSTALL_FAILED_INVALID_APK',
            'description': 'Invalid APK error',
          },
          {
            'installResult': true,
            'exception': 'INSTALL_FAILED_CONFLICTING_PROVIDER',
            'expectedErrorPattern': 'INSTALL_FAILED_CONFLICTING_PROVIDER',
            'description': 'Conflicting provider error',
          },
          {
            'installResult': true,
            'exception': 'INSTALL_FAILED_OLDER_SDK',
            'expectedErrorPattern': 'INSTALL_FAILED_OLDER_SDK',
            'description': 'Older SDK error',
          },
          {
            'installResult': true,
            'exception': 'INSTALL_FAILED_NEWER_SDK',
            'expectedErrorPattern': 'INSTALL_FAILED_NEWER_SDK',
            'description': 'Newer SDK error',
          },
          {
            'installResult': true,
            'exception': 'INSTALL_FAILED_UPDATE_INCOMPATIBLE',
            'expectedErrorPattern': 'INSTALL_FAILED_UPDATE_INCOMPATIBLE',
            'description': 'Update incompatible error',
          },
          {
            'installResult': true,
            'exception': 'INSTALL_FAILED_SHARED_USER_INCOMPATIBLE',
            'expectedErrorPattern': 'INSTALL_FAILED_SHARED_USER_INCOMPATIBLE',
            'description': 'Shared user incompatible error',
          },
          {
            'installResult': true,
            'exception': 'INSTALL_FAILED_MISSING_SHARED_LIBRARY',
            'expectedErrorPattern': 'INSTALL_FAILED_MISSING_SHARED_LIBRARY',
            'description': 'Missing shared library error',
          },
          {
            'installResult': true,
            'exception': 'INSTALL_FAILED_REPLACE_COULDNT_DELETE',
            'expectedErrorPattern': 'INSTALL_FAILED_REPLACE_COULDNT_DELETE',
            'description': 'Replace could not delete error',
          },
          {
            'installResult': true,
            'exception': 'INSTALL_FAILED_DEXOPT',
            'expectedErrorPattern': 'INSTALL_FAILED_DEXOPT',
            'description': 'DEX optimization error',
          },
          {
            'installResult': true,
            'exception': 'INSTALL_FAILED_MEDIA_UNAVAILABLE',
            'expectedErrorPattern': 'INSTALL_FAILED_MEDIA_UNAVAILABLE',
            'description': 'Media unavailable error',
          },
          {
            'installResult': true,
            'exception': 'INSTALL_FAILED_VERIFICATION_TIMEOUT',
            'expectedErrorPattern': 'INSTALL_FAILED_VERIFICATION_TIMEOUT',
            'description': 'Verification timeout error',
          },
          {
            'installResult': true,
            'exception': 'INSTALL_FAILED_VERIFICATION_FAILURE',
            'expectedErrorPattern': 'INSTALL_FAILED_VERIFICATION_FAILURE',
            'description': 'Verification failure error',
          },
          {
            'installResult': true,
            'exception': 'INSTALL_FAILED_PACKAGE_CHANGED',
            'expectedErrorPattern': 'INSTALL_FAILED_PACKAGE_CHANGED',
            'description': 'Package changed error',
          },
          {
            'installResult': true,
            'exception': 'INSTALL_FAILED_UID_CHANGED',
            'expectedErrorPattern': 'INSTALL_FAILED_UID_CHANGED',
            'description': 'UID changed error',
          },
          {
            'installResult': true,
            'exception': 'INSTALL_FAILED_VERSION_DOWNGRADE',
            'expectedErrorPattern': 'INSTALL_FAILED_VERSION_DOWNGRADE',
            'description': 'Version downgrade error',
          },
          {
            'installResult': true,
            'exception': 'INSTALL_FAILED_PERMISSION_MODEL_DOWNGRADE',
            'expectedErrorPattern': 'INSTALL_FAILED_PERMISSION_MODEL_DOWNGRADE',
            'description': 'Permission model downgrade error',
          },
          {
            'installResult': true,
            'exception': 'INSTALL_FAILED_SANDBOX_VERSION_DOWNGRADE',
            'expectedErrorPattern': 'INSTALL_FAILED_SANDBOX_VERSION_DOWNGRADE',
            'description': 'Sandbox version downgrade error',
          },
          // 生成随机错误消息
          for (int i = 0; i < 10; i++)
            {
              'installResult': true,
              'exception':
                  'INSTALL_FAILED_${faker.lorem.word().toUpperCase()}_${faker.randomGenerator.integer(9999)}',
              'expectedErrorPattern': 'INSTALL_FAILED_',
              'description': 'Random installation error $i',
            },
        ];

        for (final scenario in failureScenarios) {
          // 设置有效的安装条件
          controller.isAdbPathValid.value = true;
          final device = AndroidDevice(
            id: faker.guid.guid(),
            model: faker.company.name(),
            status: 'device',
          );
          controller.selectDevice(device);
          controller.setApkPath(_generateRandomApkPath(faker));

          // 配置模拟服务的失败行为
          mockAdbService.resetCallHistory();
          mockAdbService.setInstallResult(scenario['installResult'] as bool);

          if (scenario['exception'] != null) {
            mockAdbService.setInstallException(scenario['exception'] as String);
          } else {
            mockAdbService.clearInstallException();
          }

          await tester.pumpAndSettle();

          // 执行安装
          final installButton = find.byType(ElevatedButton).first;
          await tester.tap(installButton);
          await tester.pumpAndSettle();

          // 验证错误处理
          expect(
            controller.hasError.value,
            isTrue,
            reason:
                'Should have error for scenario: ${scenario['description']}',
          );

          final errorMessage = controller.errorMessage.value;
          expect(
            errorMessage,
            contains(scenario['expectedErrorPattern'] as String),
            reason:
                'Error message should contain expected pattern "${scenario['expectedErrorPattern']}" for scenario: ${scenario['description']}. Actual: "$errorMessage"',
          );

          // 验证错误消息不为空且有意义
          expect(
            errorMessage.trim(),
            isNotEmpty,
            reason:
                'Error message should not be empty for scenario: ${scenario['description']}',
          );
          expect(
            errorMessage.length,
            greaterThan(10),
            reason:
                'Error message should be descriptive for scenario: ${scenario['description']}',
          );

          // 验证UI状态
          expect(
            controller.isLoading.value,
            isFalse,
            reason:
                'Should not be loading after error for scenario: ${scenario['description']}',
          );

          // 验证安装按钮重新启用
          await tester.pumpAndSettle();
          final buttonWidget = tester.widget<ElevatedButton>(installButton);
          expect(
            buttonWidget.onPressed,
            isNotNull,
            reason:
                'Install button should be re-enabled after error for scenario: ${scenario['description']}',
          );
        }
      },
    );

    /// 属性测试：网络相关错误处理
    testWidgets('Property: Network-related error handling', (
      WidgetTester tester,
    ) async {
      final faker = Faker();

      await tester.pumpWidget(
        GetMaterialApp(home: Scaffold(body: ApkInstallWidget())),
      );

      await tester.pumpAndSettle();

      // 测试网络相关错误
      final networkErrors = [
        'Connection refused',
        'Network is unreachable',
        'Timeout',
        'Host unreachable',
        'Connection reset',
        'No route to host',
        'Connection timed out',
      ];

      for (final networkError in networkErrors) {
        // 设置安装条件
        controller.isAdbPathValid.value = true;
        final device = AndroidDevice(
          id: faker.guid.guid(),
          model: faker.company.name(),
          status: 'device',
        );
        controller.selectDevice(device);
        controller.setApkPath(_generateRandomApkPath(faker));

        // 配置网络错误
        mockAdbService.resetCallHistory();
        mockAdbService.setInstallException(networkError);

        await tester.pumpAndSettle();

        // 执行安装
        final installButton = find.byType(ElevatedButton).first;
        await tester.tap(installButton);
        await tester.pumpAndSettle();

        // 验证网络错误处理
        expect(
          controller.hasError.value,
          isTrue,
          reason: 'Should handle network error: $networkError',
        );
        expect(
          controller.errorMessage.value,
          contains(networkError),
          reason: 'Should show network error message: $networkError',
        );
      }
    });

    /// 属性测试：设备断开连接错误处理
    testWidgets('Property: Device disconnection error handling', (
      WidgetTester tester,
    ) async {
      final faker = Faker();

      await tester.pumpWidget(
        GetMaterialApp(home: Scaffold(body: ApkInstallWidget())),
      );

      await tester.pumpAndSettle();

      // 设置安装条件
      controller.isAdbPathValid.value = true;
      final device = AndroidDevice(
        id: faker.guid.guid(),
        model: faker.company.name(),
        status: 'device',
      );
      controller.selectDevice(device);
      controller.setApkPath(_generateRandomApkPath(faker));

      // 模拟设备在安装过程中断开连接
      mockAdbService.resetCallHistory();
      mockAdbService.setInstallException('device \'${device.id}\' not found');

      await tester.pumpAndSettle();

      // 执行安装
      final installButton = find.byType(ElevatedButton).first;
      await tester.tap(installButton);
      await tester.pumpAndSettle();

      // 验证设备断开错误处理
      expect(
        controller.hasError.value,
        isTrue,
        reason: 'Should handle device disconnection error',
      );
      expect(
        controller.errorMessage.value,
        contains('not found'),
        reason: 'Should show device not found error message',
      );
    });

    /// 属性测试：文件系统错误处理
    testWidgets('Property: File system error handling', (
      WidgetTester tester,
    ) async {
      final faker = Faker();

      await tester.pumpWidget(
        GetMaterialApp(home: Scaffold(body: ApkInstallWidget())),
      );

      await tester.pumpAndSettle();

      // 测试文件系统相关错误
      final fileSystemErrors = [
        'No such file or directory',
        'Permission denied',
        'File not found',
        'Access denied',
        'Invalid file format',
        'Corrupted file',
        'File is locked',
        'Disk full',
        'Read-only file system',
      ];

      for (final fileError in fileSystemErrors) {
        // 设置安装条件
        controller.isAdbPathValid.value = true;
        final device = AndroidDevice(
          id: faker.guid.guid(),
          model: faker.company.name(),
          status: 'device',
        );
        controller.selectDevice(device);
        controller.setApkPath(_generateRandomApkPath(faker));

        // 配置文件系统错误
        mockAdbService.resetCallHistory();
        mockAdbService.setInstallException(fileError);

        await tester.pumpAndSettle();

        // 执行安装
        final installButton = find.byType(ElevatedButton).first;
        await tester.tap(installButton);
        await tester.pumpAndSettle();

        // 验证文件系统错误处理
        expect(
          controller.hasError.value,
          isTrue,
          reason: 'Should handle file system error: $fileError',
        );
        expect(
          controller.errorMessage.value,
          contains(fileError),
          reason: 'Should show file system error message: $fileError',
        );
      }
    });

    /// 属性测试：错误恢复机制
    testWidgets('Property: Error recovery mechanism', (
      WidgetTester tester,
    ) async {
      final faker = Faker();

      await tester.pumpWidget(
        GetMaterialApp(home: Scaffold(body: ApkInstallWidget())),
      );

      await tester.pumpAndSettle();

      // 设置安装条件
      controller.isAdbPathValid.value = true;
      final device = AndroidDevice(
        id: faker.guid.guid(),
        model: faker.company.name(),
        status: 'device',
      );
      controller.selectDevice(device);
      controller.setApkPath(_generateRandomApkPath(faker));

      // 第一次安装失败
      mockAdbService.resetCallHistory();
      mockAdbService.setInstallResult(false);

      await tester.pumpAndSettle();

      final installButton = find.byType(ElevatedButton).first;
      await tester.tap(installButton);
      await tester.pumpAndSettle();

      // 验证错误状态
      expect(
        controller.hasError.value,
        isTrue,
        reason: 'Should have error after first failed installation',
      );

      // 第二次安装成功
      mockAdbService.resetCallHistory();
      mockAdbService.setInstallResult(true);
      mockAdbService.clearInstallException();

      await tester.tap(installButton);
      await tester.pumpAndSettle();

      // 验证错误恢复
      expect(
        controller.hasError.value,
        isFalse,
        reason: 'Should clear error after successful installation',
      );
      expect(
        controller.statusMessage.value,
        contains('安装成功'),
        reason: 'Should show success message after recovery',
      );
    });

    /// 属性测试：错误消息的用户友好性
    testWidgets('Property: User-friendly error messages', (
      WidgetTester tester,
    ) async {
      final faker = Faker();

      await tester.pumpWidget(
        GetMaterialApp(home: Scaffold(body: ApkInstallWidget())),
      );

      await tester.pumpAndSettle();

      // 设置安装条件
      controller.isAdbPathValid.value = true;
      final device = AndroidDevice(
        id: faker.guid.guid(),
        model: faker.company.name(),
        status: 'device',
      );
      controller.selectDevice(device);
      controller.setApkPath(_generateRandomApkPath(faker));

      // 测试技术错误消息的用户友好转换
      final technicalErrors = [
        'java.lang.RuntimeException: Something went wrong',
        'android.os.DeadObjectException',
        'java.io.IOException: Broken pipe',
        'com.android.ddmlib.InstallException',
      ];

      for (final techError in technicalErrors) {
        mockAdbService.resetCallHistory();
        mockAdbService.setInstallException(techError);

        await tester.pumpAndSettle();

        await tester.tap(find.byType(ElevatedButton).first);
        await tester.pumpAndSettle();

        // 验证错误消息包含技术细节但以用户友好的方式呈现
        final errorMessage = controller.errorMessage.value;
        expect(
          errorMessage,
          isNotEmpty,
          reason: 'Should have error message for technical error',
        );
        expect(
          errorMessage,
          contains('APK安装过程中发生错误'),
          reason: 'Should have user-friendly prefix for technical errors',
        );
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

/// 增强的模拟ADB服务（支持异常处理）
class MockAdbService extends AdbService {
  bool installApkCalled = false;
  String? lastInstallAdbPath;
  String? lastInstallDeviceId;
  String? lastInstallApkPath;
  int installCallCount = 0;
  bool _installResult = true;
  String? _installException;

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

  void setInstallException(String exception) {
    _installException = exception;
  }

  void clearInstallException() {
    _installException = null;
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

    if (_installException != null) {
      throw Exception(_installException);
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
