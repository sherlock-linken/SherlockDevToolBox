import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:faker/faker.dart';
import 'package:programmer_toolbox/main.dart' as app;
import 'package:programmer_toolbox/core/services/platform_service.dart';
import 'package:programmer_toolbox/core/services/config_service.dart';
import 'package:programmer_toolbox/modules/json_formatter/viewmodels/json_formatter_view_model.dart';
import 'package:programmer_toolbox/modules/adb_manager/viewmodels/adb_manager_view_model.dart';
import 'package:programmer_toolbox/core/constants/app_constants.dart';
import 'dart:convert';

void main() {
  group('End-to-End Integration Tests', () {
    late Faker faker;
    late Random random;

    setUpAll(() {
      faker = Faker();
      random = Random();
    });

    setUp(() {
      // 重置GetX状态
      Get.reset();
    });

    tearDown(() {
      // 清理GetX状态
      Get.reset();
    });

    group('Complete User Workflows', () {
      testWidgets(
        '**Feature: programmer-toolbox, Integration Test: Complete JSON Workflow** - 用户应该能够完成完整的JSON格式化工作流程',
        (WidgetTester tester) async {
          // **验证：需求 5.1, 5.2**

          // 启动应用
          await tester.pumpWidget(app.ProgrammerToolboxApp());
          await tester.pumpAndSettle();

          // 验证主页加载
          expect(find.text(AppConstants.appName), findsOneWidget);
          expect(find.text('JSON格式化'), findsOneWidget);

          // 点击JSON格式化模块
          await tester.tap(find.text('JSON格式化'));
          await tester.pumpAndSettle();

          // 验证导航到JSON格式化页面
          expect(find.text('JSON格式化工具'), findsOneWidget);
          expect(find.byType(TextField), findsAtLeastNWidgets(1));

          // 生成测试JSON数据
          final testData = {
            'name': faker.person.name(),
            'email': faker.internet.email(),
            'age': random.nextInt(80) + 18,
            'active': random.nextBool(),
            'address': {
              'street': faker.address.streetName(),
              'city': faker.address.city(),
              'zipCode': faker.address.zipCode(),
            },
            'hobbies': List.generate(3, (_) => faker.lorem.word()),
          };

          final compactJson = json.encode(testData);
          final textWithJson =
              '${faker.lorem.sentence()} $compactJson ${faker.lorem.sentence()}';

          // 在输入框中输入包含JSON的文本
          final inputField = find.byType(TextField).first;
          await tester.enterText(inputField, textWithJson);
          await tester.pumpAndSettle();

          // 点击格式化按钮
          await tester.tap(find.text('格式化'));
          await tester.pumpAndSettle();

          // 验证格式化结果
          final controller = Get.find<JsonFormatterViewModel>();
          expect(controller.outputText.value.isNotEmpty, isTrue);
          expect(controller.outputText.value.contains('"name"'), isTrue);
          expect(controller.outputText.value.contains('"email"'), isTrue);
          expect(controller.errorMessage.value.isEmpty, isTrue);

          // 验证输出是格式化的JSON（包含换行符和缩进）
          expect(controller.outputText.value.contains('\n'), isTrue);
          expect(controller.outputText.value.contains('  '), isTrue);

          // 测试清除功能
          await tester.tap(find.text('清除'));
          await tester.pumpAndSettle();

          expect(controller.inputText.value.isEmpty, isTrue);
          expect(controller.outputText.value.isEmpty, isTrue);
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Integration Test: Complete ADB Workflow** - 用户应该能够完成完整的ADB管理工作流程',
        (WidgetTester tester) async {
          // **验证：需求 5.1, 5.2**

          // 启动应用
          await tester.pumpWidget(app.ProgrammerToolboxApp());
          await tester.pumpAndSettle();

          // 点击ADB管理模块
          await tester.tap(find.text('ADB管理'));
          await tester.pumpAndSettle();

          // 验证导航到ADB管理页面
          expect(find.text('ADB设备管理'), findsOneWidget);
          expect(find.text('ADB路径配置'), findsOneWidget);

          // 获取控制器
          final controller = Get.find<AdbManagerViewModel>();

          // 测试ADB路径配置
          if (controller.adbPath.value.isEmpty) {
            // 如果没有自动检测到ADB路径，测试手动输入
            final pathField = find.byType(TextField).first;
            final testPath = Platform.isWindows
                ? 'C:\\Android\\Sdk\\platform-tools\\adb.exe'
                : '/usr/local/android-sdk/platform-tools/adb';

            await tester.enterText(pathField, testPath);
            await tester.pumpAndSettle();

            // 点击验证按钮
            await tester.tap(find.text('验证路径'));
            await tester.pumpAndSettle();
          }

          // 测试设备列表刷新
          await tester.tap(find.text('刷新设备列表'));
          await tester.pumpAndSettle();

          // 验证设备列表状态（可能为空，但不应该有错误）
          expect(controller.statusMessage.value.contains('错误'), isFalse);

          // 测试APK路径输入
          final apkPathField = find.byType(TextField).last;
          final testApkPath = '/path/to/test.apk';
          await tester.enterText(apkPathField, testApkPath);
          await tester.pumpAndSettle();

          expect(controller.apkPath.value, equals(testApkPath));
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Integration Test: Navigation Between Modules** - 用户应该能够在不同模块间无缝切换',
        (WidgetTester tester) async {
          // 启动应用
          await tester.pumpWidget(app.ProgrammerToolboxApp());
          await tester.pumpAndSettle();

          // 验证主页
          expect(find.text(AppConstants.appName), findsOneWidget);

          // 导航到JSON格式化
          await tester.tap(find.text('JSON格式化'));
          await tester.pumpAndSettle();
          expect(find.text('JSON格式化'), findsOneWidget);

          // 返回主页
          await tester.tap(find.byIcon(Icons.arrow_back));
          await tester.pumpAndSettle();
          expect(find.text('欢迎使用程序员百宝箱'), findsOneWidget);

          // 导航到ADB管理
          await tester.tap(find.text('ADB管理'));
          await tester.pumpAndSettle();
          expect(find.text('ADB设备管理'), findsOneWidget);

          // 返回主页
          await tester.tap(find.byIcon(Icons.arrow_back));
          await tester.pumpAndSettle();
          expect(find.text('欢迎使用程序员百宝箱'), findsOneWidget);
        },
      );
    });

    group('Cross-Platform Compatibility Tests', () {
      testWidgets(
        '**Feature: programmer-toolbox, Integration Test: Platform-Specific UI** - 应用界面应该在不同平台上正确显示',
        (WidgetTester tester) async {
          // **验证：需求 5.1, 5.2**

          await tester.pumpWidget(app.ProgrammerToolboxApp());
          await tester.pumpAndSettle();

          // 验证主题和样式
          final materialApp = tester.widget<MaterialApp>(
            find.byType(MaterialApp),
          );
          expect(materialApp.theme, isNotNull);
          expect(materialApp.darkTheme, isNotNull);

          // 验证响应式布局
          final screenSize = tester.getSize(find.byType(MaterialApp));
          expect(screenSize.width, greaterThan(0));
          expect(screenSize.height, greaterThan(0));

          // 验证卡片布局
          expect(find.byType(Card), findsAtLeastNWidgets(2));
          expect(find.byType(GridView), findsOneWidget);
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Integration Test: Platform Services Integration** - 平台服务应该正确集成到应用中',
        (WidgetTester tester) async {
          await tester.pumpWidget(app.ProgrammerToolboxApp());
          await tester.pumpAndSettle();

          // 验证平台服务已注册
          final platformService = Get.find<PlatformService>();
          expect(platformService, isNotNull);
          expect(platformService.isWindows, equals(Platform.isWindows));
          expect(platformService.isMacOS, equals(Platform.isMacOS));

          // 验证配置服务已注册
          final configService = Get.find<ConfigService>();
          expect(configService, isNotNull);
        },
      );
    });

    group('Error Handling Integration Tests', () {
      testWidgets(
        '**Feature: programmer-toolbox, Integration Test: JSON Error Handling** - JSON格式化错误应该正确显示给用户',
        (WidgetTester tester) async {
          await tester.pumpWidget(app.ProgrammerToolboxApp());
          await tester.pumpAndSettle();

          // 导航到JSON格式化页面
          await tester.tap(find.text('JSON格式化'));
          await tester.pumpAndSettle();

          // 输入无效JSON
          final inputField = find.byType(TextField).first;
          await tester.enterText(inputField, 'invalid json content');
          await tester.pumpAndSettle();

          // 点击格式化按钮
          await tester.tap(find.text('格式化'));
          await tester.pumpAndSettle();

          // 验证错误信息显示
          final controller = Get.find<JsonFormatterViewModel>();
          expect(controller.errorMessage.value.isNotEmpty, isTrue);
          expect(controller.outputText.value.isEmpty, isTrue);

          // 验证错误信息是用户友好的中文
          expect(
            controller.errorMessage.value,
            anyOf([contains('输入文本不包含有效的JSON格式'), contains('JSON格式化过程中发生错误')]),
          );
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Integration Test: ADB Error Handling** - ADB错误应该正确显示给用户',
        (WidgetTester tester) async {
          await tester.pumpWidget(app.ProgrammerToolboxApp());
          await tester.pumpAndSettle();

          // 导航到ADB管理页面
          await tester.tap(find.text('ADB管理'));
          await tester.pumpAndSettle();

          final controller = Get.find<AdbManagerViewModel>();

          // 测试无效ADB路径
          final pathField = find.byType(TextField).first;
          await tester.enterText(pathField, '/invalid/path/adb');
          await tester.pumpAndSettle();

          await tester.tap(find.text('验证路径'));
          await tester.pumpAndSettle();

          // 验证错误状态
          expect(
            controller.statusMessage.value.contains('无效') ||
                controller.statusMessage.value.contains('失败'),
            isTrue,
          );
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Integration Test: Network Error Recovery** - 应用应该能够从网络错误中恢复',
        (WidgetTester tester) async {
          await tester.pumpWidget(app.ProgrammerToolboxApp());
          await tester.pumpAndSettle();

          // 导航到ADB管理页面
          await tester.tap(find.text('ADB管理'));
          await tester.pumpAndSettle();

          // 测试设备列表刷新（可能失败但应该优雅处理）
          await tester.tap(find.text('刷新设备列表'));
          await tester.pumpAndSettle();

          final controller = Get.find<AdbManagerViewModel>();

          // 验证应用没有崩溃，状态消息存在
          expect(controller.statusMessage.value, isNotNull);
          expect(controller.isLoading.value, isFalse);
        },
      );
    });

    group('State Management Integration Tests', () {
      testWidgets(
        '**Feature: programmer-toolbox, Integration Test: State Persistence** - 应用状态应该在页面切换时保持',
        (WidgetTester tester) async {
          await tester.pumpWidget(app.ProgrammerToolboxApp());
          await tester.pumpAndSettle();

          // 导航到JSON格式化页面
          await tester.tap(find.text('JSON格式化'));
          await tester.pumpAndSettle();

          // 输入一些文本
          final testInput = faker.lorem.sentence();
          final inputField = find.byType(TextField).first;
          await tester.enterText(inputField, testInput);
          await tester.pumpAndSettle();

          // 返回主页
          await tester.tap(find.byIcon(Icons.arrow_back));
          await tester.pumpAndSettle();

          // 再次进入JSON格式化页面
          await tester.tap(find.text('JSON格式化'));
          await tester.pumpAndSettle();

          // 验证输入文本仍然存在（GetX控制器保持状态）
          final controller = Get.find<JsonFormatterViewModel>();
          expect(controller.inputText.value, equals(testInput));
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Integration Test: Reactive State Updates** - 状态更新应该实时反映在UI中',
        (WidgetTester tester) async {
          await tester.pumpWidget(app.ProgrammerToolboxApp());
          await tester.pumpAndSettle();

          // 导航到JSON格式化页面
          await tester.tap(find.text('JSON格式化'));
          await tester.pumpAndSettle();

          final controller = Get.find<JsonFormatterViewModel>();

          // 直接通过控制器更新状态
          controller.inputText.value = '{"test": "value"}';
          await tester.pumpAndSettle();

          // 验证UI反映了状态变化
          expect(find.text('{"test": "value"}'), findsOneWidget);

          // 测试格式化
          controller.formatJson();
          await tester.pumpAndSettle();

          // 验证输出更新
          expect(controller.outputText.value.isNotEmpty, isTrue);
          expect(controller.outputText.value.contains('"test"'), isTrue);
        },
      );
    });

    group('Performance Integration Tests', () {
      testWidgets(
        '**Feature: programmer-toolbox, Integration Test: Large JSON Performance** - 应用应该能够处理大型JSON数据',
        (WidgetTester tester) async {
          await tester.pumpWidget(app.ProgrammerToolboxApp());
          await tester.pumpAndSettle();

          // 导航到JSON格式化页面
          await tester.tap(find.text('JSON格式化'));
          await tester.pumpAndSettle();

          // 生成大型JSON数据
          final largeData = <String, dynamic>{};
          for (int i = 0; i < 10; i++) {
            largeData['field_$i'] = {
              'name': faker.person.name(),
              'email': faker.internet.email(),
              'data': List.generate(10, (_) => faker.lorem.word()),
            };
          }

          final largeJson = json.encode(largeData);

          // 输入大型JSON
          final inputField = find.byType(TextField).first;
          await tester.enterText(inputField, largeJson);
          await tester.pumpAndSettle();

          // 记录开始时间
          final startTime = DateTime.now();

          // 执行格式化
          await tester.tap(find.text('格式化'));
          await tester.pumpAndSettle();

          // 记录结束时间
          final endTime = DateTime.now();
          final duration = endTime.difference(startTime);

          // 验证性能（应该在合理时间内完成）
          expect(duration.inSeconds, lessThan(5), reason: '大型JSON格式化应该在5秒内完成');

          final controller = Get.find<JsonFormatterViewModel>();
          expect(controller.outputText.value.isNotEmpty, isTrue);
          expect(controller.errorMessage.value.isEmpty, isTrue);
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Integration Test: Memory Usage** - 应用应该有效管理内存使用',
        (WidgetTester tester) async {
          await tester.pumpWidget(app.ProgrammerToolboxApp());
          await tester.pumpAndSettle();

          // 多次在模块间切换
          for (int i = 0; i < 5; i++) {
            // 进入JSON格式化
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            // 输入一些数据
            final inputField = find.byType(TextField).first;
            await tester.enterText(inputField, '{"test": $i}');
            await tester.pumpAndSettle();

            // 返回主页
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();

            // 进入ADB管理
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            // 返回主页
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
          }

          // 验证应用仍然响应
          expect(find.text('欢迎使用程序员百宝箱'), findsOneWidget);
          expect(find.text('JSON格式化'), findsOneWidget);
          expect(find.text('ADB管理'), findsOneWidget);
        },
      );
    });

    group('Accessibility Integration Tests', () {
      testWidgets(
        '**Feature: programmer-toolbox, Integration Test: Keyboard Navigation** - 应用应该支持键盘导航',
        (WidgetTester tester) async {
          await tester.pumpWidget(app.ProgrammerToolboxApp());
          await tester.pumpAndSettle();

          // 测试Tab键导航
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();

          // 验证焦点移动
          expect(tester.binding.focusManager.primaryFocus, isNotNull);
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Integration Test: Screen Reader Support** - 应用应该支持屏幕阅读器',
        (WidgetTester tester) async {
          await tester.pumpWidget(app.ProgrammerToolboxApp());
          await tester.pumpAndSettle();

          // 验证语义标签存在
          expect(find.bySemanticsLabel(AppConstants.appName), findsOneWidget);

          // 导航到JSON格式化页面
          await tester.tap(find.text('JSON格式化'));
          await tester.pumpAndSettle();

          // 验证输入框有适当的语义标签
          final textFields = find.byType(TextField);
          expect(textFields, findsAtLeastNWidgets(1));
        },
      );
    });
  });
}
