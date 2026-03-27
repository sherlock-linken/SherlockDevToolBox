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

/// APK安装UI属性测试
/// **Feature: programmer-toolbox, Property 13: APK路径输入**
/// **验证：需求 4.1**
void main() {
  group('ApkInstallWidget Property Tests', () {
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

    /// **属性 13: APK路径输入**
    /// *对于任何*文件路径输入，APK路径输入框应该正确接受并显示该路径
    /// **验证：需求 4.1**
    testWidgets(
      'Property 13: APK path input - should accept and display any file path input',
      (WidgetTester tester) async {
        final faker = Faker();

        // 设置基本状态
        controller.isAdbPathValid.value = true;

        await tester.pumpWidget(
          GetMaterialApp(home: Scaffold(body: ApkInstallWidget())),
        );

        await tester.pumpAndSettle();

        // 测试多种路径格式
        final testPaths = [
          // 标准路径
          '/path/to/app.apk',
          'C:\\Users\\test\\app.apk',
          '/home/user/downloads/myapp.apk',

          // 生成的随机路径
          for (int i = 0; i < 15; i++) _generateRandomPath(faker),
        ];

        for (final testPath in testPaths) {
          // 清除之前的输入
          controller.setApkPath('');
          await tester.pumpAndSettle();

          // 找到输入框
          final textField = find.byType(TextField).last; // APK路径输入框是最后一个
          expect(
            textField,
            findsOneWidget,
            reason: 'APK path input field should exist',
          );

          // 输入路径
          await tester.enterText(textField, testPath);
          await tester.pumpAndSettle();

          // 验证路径被正确接受和显示
          expect(
            controller.apkPath.value,
            equals(testPath),
            reason: 'Controller should store the exact path: "$testPath"',
          );

          // 验证输入框显示正确的路径
          final textFieldWidget = tester.widget<TextField>(textField);
          expect(
            textFieldWidget.controller?.text,
            equals(testPath),
            reason: 'Text field should display the exact path: "$testPath"',
          );

          // 验证拖拽区域状态更新
          if (testPath.isNotEmpty) {
            expect(
              find.text('已选择文件:'),
              findsOneWidget,
              reason:
                  'Should show "file selected" message when path is not empty',
            );

            // 验证文件名显示
            final fileName = testPath.split(RegExp(r'[/\\]')).last;
            expect(
              find.text(fileName),
              findsOneWidget,
              reason: 'Should display the file name: "$fileName"',
            );
          }

          // 验证清除功能
          if (testPath.isNotEmpty) {
            final clearButton = find.byIcon(Icons.clear);
            expect(
              clearButton,
              findsOneWidget,
              reason: 'Clear button should be visible when path is not empty',
            );

            await tester.tap(clearButton);
            await tester.pumpAndSettle();

            expect(
              controller.apkPath.value,
              equals(''),
              reason: 'Path should be cleared after tapping clear button',
            );
          }
        }
      },
    );

    /// 属性测试：空路径处理
    testWidgets('Property: Empty path handling', (WidgetTester tester) async {
      controller.isAdbPathValid.value = true;

      await tester.pumpWidget(
        GetMaterialApp(home: Scaffold(body: ApkInstallWidget())),
      );

      await tester.pumpAndSettle();

      // 测试空字符串和空白字符
      final emptyInputs = ['', '   ', '\t', '\n', '  \t  \n  '];

      for (final emptyInput in emptyInputs) {
        final textField = find.byType(TextField).last;

        await tester.enterText(textField, emptyInput);
        await tester.pumpAndSettle();

        // 验证空输入被正确处理（应该被trim）
        expect(
          controller.apkPath.value,
          equals(''),
          reason: 'Empty or whitespace-only input should result in empty path',
        );

        // 验证UI显示空状态
        expect(
          find.text('拖拽APK文件到此处'),
          findsOneWidget,
          reason: 'Should show drag prompt when path is empty',
        );
        expect(
          find.text('或点击选择文件'),
          findsOneWidget,
          reason: 'Should show click prompt when path is empty',
        );
      }
    });

    /// 属性测试：路径输入的实时更新
    testWidgets('Property: Real-time path input updates', (
      WidgetTester tester,
    ) async {
      controller.isAdbPathValid.value = true;

      await tester.pumpWidget(
        GetMaterialApp(home: Scaffold(body: ApkInstallWidget())),
      );

      await tester.pumpAndSettle();

      final textField = find.byType(TextField).last;

      // 测试逐字符输入
      const testPath = '/path/to/test.apk';
      for (int i = 1; i <= testPath.length; i++) {
        final partialPath = testPath.substring(0, i);

        await tester.enterText(textField, partialPath);
        await tester.pumpAndSettle();

        expect(
          controller.apkPath.value,
          equals(partialPath),
          reason: 'Path should update in real-time: "$partialPath"',
        );
      }
    });

    /// 属性测试：特殊字符路径处理
    testWidgets('Property: Special character path handling', (
      WidgetTester tester,
    ) async {
      controller.isAdbPathValid.value = true;

      await tester.pumpWidget(
        GetMaterialApp(home: Scaffold(body: ApkInstallWidget())),
      );

      await tester.pumpAndSettle();

      // 测试包含特殊字符的路径
      final specialPaths = [
        '/path with spaces/app.apk',
        '/path-with-dashes/app.apk',
        '/path_with_underscores/app.apk',
        '/path.with.dots/app.apk',
        '/path(with)parentheses/app.apk',
        '/path[with]brackets/app.apk',
        '/path{with}braces/app.apk',
        '/path@with@symbols/app.apk',
        '/path#with#hash/app.apk',
        '/path\$with\$dollar/app.apk',
        '/path%with%percent/app.apk',
        '/path&with&ampersand/app.apk',
        '/path+with+plus/app.apk',
        '/path=with=equals/app.apk',
        '/path!with!exclamation/app.apk',
        '/path~with~tilde/app.apk',
        '/path`with`backtick/app.apk',
        '/path|with|pipe/app.apk',
        '/path;with;semicolon/app.apk',
        '/path:with:colon/app.apk',
        '/path"with"quotes/app.apk',
        "/path'with'apostrophe/app.apk",
        '/path<with>angles/app.apk',
        '/path,with,comma/app.apk',
        '/path?with?question/app.apk',
        '/path*with*asterisk/app.apk',
      ];

      final textField = find.byType(TextField).last;

      for (final specialPath in specialPaths) {
        await tester.enterText(textField, specialPath);
        await tester.pumpAndSettle();

        expect(
          controller.apkPath.value,
          equals(specialPath),
          reason: 'Should handle special character path: "$specialPath"',
        );
      }
    });
  });
}

/// 生成随机路径用于属性测试
String _generateRandomPath(Faker faker) {
  final isWindows = faker.randomGenerator.boolean();
  final separator = isWindows ? '\\' : '/';
  final drive = isWindows
      ? '${faker.randomGenerator.element(['C', 'D', 'E'])}:'
      : '';

  final pathParts = <String>[];
  if (!isWindows) pathParts.add(''); // 添加根路径的空字符串

  // 添加随机目录
  final dirCount = faker.randomGenerator.integer(5, min: 1);
  for (int i = 0; i < dirCount; i++) {
    pathParts.add(faker.lorem.word());
  }

  // 添加文件名
  final fileName = '${faker.lorem.word()}.apk';
  pathParts.add(fileName);

  return drive + pathParts.join(separator);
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
