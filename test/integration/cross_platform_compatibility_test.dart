import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:faker/faker.dart';
import 'package:programmer_toolbox/main.dart' as app;
import 'package:programmer_toolbox/core/services/platform_service.dart';
import 'package:programmer_toolbox/core/utils/platform_utils.dart';
import 'package:programmer_toolbox/modules/adb_manager/viewmodels/adb_manager_view_model.dart';
import 'package:programmer_toolbox/modules/json_formatter/viewmodels/json_formatter_view_model.dart';
import 'package:path/path.dart' as path;
import 'dart:convert';

void main() {
  group('Cross-Platform Compatibility Tests', () {
    late Faker faker;
    late Random random;

    setUpAll(() {
      faker = Faker();
      random = Random();
    });

    setUp(() {
      Get.reset();
    });

    tearDown(() {
      Get.reset();
    });

    group('Platform Detection and Behavior', () {
      testWidgets(
        '**Feature: programmer-toolbox, Cross-Platform Test 1: Platform Detection Accuracy** - 平台检测应该准确识别当前运行平台',
        (WidgetTester tester) async {
          // **验证：需求 5.1, 5.2**

          for (int i = 0; i < 50; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            final platformService = Get.find<PlatformService>();

            // 验证平台检测准确性
            expect(
              platformService.isWindows,
              equals(Platform.isWindows),
              reason: 'Windows平台检测应该准确',
            );
            expect(
              platformService.isMacOS,
              equals(Platform.isMacOS),
              reason: 'macOS平台检测应该准确',
            );

            // 验证互斥性（不能同时是多个平台）
            if (Platform.isWindows) {
              expect(
                platformService.isMacOS,
                isFalse,
                reason: 'Windows平台上不应该检测为macOS',
              );
            }
            if (Platform.isMacOS) {
              expect(
                platformService.isWindows,
                isFalse,
                reason: 'macOS平台上不应该检测为Windows',
              );
            }

            // 验证至少识别一个支持的平台
            expect(
              platformService.isWindows || platformService.isMacOS,
              isTrue,
              reason: '应该至少识别一个支持的平台',
            );

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Cross-Platform Test 2: Path Handling Consistency** - 路径处理应该在不同平台上保持一致性',
        (WidgetTester tester) async {
          for (int i = 0; i < 10; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            // 生成测试路径组件
            final pathComponents = List.generate(
              random.nextInt(4) + 2, // 2-5个组件
              (_) => faker.lorem.word().replaceAll(' ', '_'),
            );

            // 测试路径规范化
            final mixedPath = pathComponents.join(
              random.nextBool() ? '/' : '\\',
            );
            final normalizedPath = PlatformUtils.normalizePath(mixedPath);

            if (Platform.isWindows) {
              // Windows路径验证
              expect(
                normalizedPath.contains('/'),
                isFalse,
                reason: 'Windows规范化路径不应包含正斜杠: $normalizedPath',
              );
              if (pathComponents.length > 1) {
                expect(
                  normalizedPath.contains('\\'),
                  isTrue,
                  reason: 'Windows多组件路径应包含反斜杠: $normalizedPath',
                );
              }
            } else {
              // Unix路径验证
              expect(
                normalizedPath.contains('\\'),
                isFalse,
                reason: 'Unix规范化路径不应包含反斜杠: $normalizedPath',
              );
              if (pathComponents.length > 1) {
                expect(
                  normalizedPath.contains('/'),
                  isTrue,
                  reason: 'Unix多组件路径应包含正斜杠: $normalizedPath',
                );
              }
            }

            // 验证路径组件保持不变
            final normalizedComponents = normalizedPath.split(
              Platform.pathSeparator,
            );
            expect(
              normalizedComponents,
              equals(pathComponents),
              reason: '路径组件应该保持不变',
            );

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Cross-Platform Test 3: Executable Extension Handling** - 可执行文件扩展名处理应该符合平台规范',
        (WidgetTester tester) async {
          for (int i = 0; i < 10; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            final executableName = faker.lorem.word().replaceAll(' ', '_');
            final extension = PlatformUtils.getExecutableExtension();
            final fullName = executableName + extension;

            if (Platform.isWindows) {
              expect(extension, equals('.exe'), reason: 'Windows平台应该返回.exe扩展名');
              expect(
                fullName.endsWith('.exe'),
                isTrue,
                reason: 'Windows可执行文件应该以.exe结尾: $fullName',
              );
              expect(
                fullName.length,
                equals(executableName.length + 4),
                reason: 'Windows可执行文件名长度应该增加4个字符',
              );
            } else {
              expect(extension, equals(''), reason: 'Unix平台应该返回空扩展名');
              expect(
                fullName,
                equals(executableName),
                reason: 'Unix可执行文件不应该有扩展名: $fullName',
              );
              expect(
                fullName.length,
                equals(executableName.length),
                reason: 'Unix可执行文件名长度应该保持不变',
              );
            }

            Get.reset();
          }
        },
      );
    });

    group('ADB Path Detection Cross-Platform', () {
      testWidgets(
        '**Feature: programmer-toolbox, Cross-Platform Test 4: ADB Path Format Validation** - ADB路径格式应该符合平台规范',
        (WidgetTester tester) async {
          for (int i = 0; i < 50; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            final controller = Get.find<AdbManagerViewModel>();

            // 生成平台特定的测试路径
            String testPath;
            if (Platform.isWindows) {
              final drives = ['C:', 'D:', 'E:'];
              final drive = drives[random.nextInt(drives.length)];
              final pathParts = [
                drive,
                'Android',
                'Sdk',
                'platform-tools',
                'adb.exe',
              ];
              testPath = pathParts.join('\\');
            } else {
              final basePaths = [
                '/usr/local/android-sdk',
                '/Applications/Android Studio.app/Contents/sdk',
                '/Users/${faker.person.firstName()}/Library/Android/sdk',
              ];
              final basePath = basePaths[random.nextInt(basePaths.length)];
              testPath = path.join(basePath, 'platform-tools', 'adb');
            }

            // 设置ADB路径
            controller.adbPath.value = testPath;
            await tester.pumpAndSettle();

            // 验证路径格式
            expect(
              controller.adbPath.value,
              equals(testPath),
              reason: 'ADB路径应该正确设置',
            );

            if (Platform.isWindows) {
              expect(
                controller.adbPath.value.endsWith('.exe'),
                isTrue,
                reason: 'Windows ADB路径应该以.exe结尾',
              );
              expect(
                controller.adbPath.value.contains('\\'),
                isTrue,
                reason: 'Windows ADB路径应该包含反斜杠',
              );
            } else {
              expect(
                controller.adbPath.value.endsWith('.exe'),
                isFalse,
                reason: 'Unix ADB路径不应该以.exe结尾',
              );
              expect(
                controller.adbPath.value.startsWith('/'),
                isTrue,
                reason: 'Unix ADB路径应该以/开头',
              );
            }

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Cross-Platform Test 5: Environment Variable Expansion** - 环境变量展开应该符合平台规范',
        (WidgetTester tester) async {
          for (int i = 0; i < 50; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            String testPath;
            if (Platform.isWindows) {
              // Windows环境变量测试
              final windowsPaths = [
                '%USERPROFILE%\\Android\\Sdk\\platform-tools\\adb.exe',
                'C:\\Users\\%USERNAME%\\AppData\\Local\\Android\\Sdk\\platform-tools\\adb.exe',
                '%ANDROID_HOME%\\platform-tools\\adb.exe',
              ];
              testPath = windowsPaths[random.nextInt(windowsPaths.length)];
            } else {
              // Unix环境变量测试
              final unixPaths = [
                '\$HOME/Library/Android/sdk/platform-tools/adb',
                '/Users/\$USER/Android/sdk/platform-tools/adb',
                '\$ANDROID_HOME/platform-tools/adb',
              ];
              testPath = unixPaths[random.nextInt(unixPaths.length)];
            }

            final expandedPath = PlatformUtils.expandEnvironmentVariables(
              testPath,
            );

            // 验证环境变量被展开
            if (Platform.isWindows) {
              expect(
                expandedPath.contains('%'),
                isFalse,
                reason: 'Windows环境变量应该被展开: $expandedPath',
              );
            } else {
              expect(
                expandedPath.contains('\$'),
                isFalse,
                reason: 'Unix环境变量应该被展开: $expandedPath',
              );
            }

            expect(expandedPath.isNotEmpty, isTrue, reason: '展开后的路径不应为空');
            expect(
              expandedPath.length,
              greaterThan(testPath.length - 20),
              reason: '展开后的路径应该有合理的长度',
            );

            Get.reset();
          }
        },
      );
    });

    group('Command Execution Cross-Platform', () {
      testWidgets(
        '**Feature: programmer-toolbox, Cross-Platform Test 6: Basic Command Execution** - 基本命令执行应该在所有平台上工作',
        (WidgetTester tester) async {
          for (int i = 0; i < 50; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            final platformService = Get.find<PlatformService>();

            // 测试跨平台兼容的echo命令
            final testMessage = faker.lorem.word();
            final result = await platformService.executeCommand('echo', [
              testMessage,
            ]);

            // 验证命令执行结果
            expect(result.exitCode, equals(0), reason: 'echo命令应该成功执行');
            expect(
              result.stdout.toString().trim(),
              contains(testMessage),
              reason: 'echo输出应该包含测试消息: $testMessage',
            );

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Cross-Platform Test 7: Platform-Specific Command Behavior** - 平台特定命令行为应该正确',
        (WidgetTester tester) async {
          for (int i = 0; i < 30; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            final platformService = Get.find<PlatformService>();

            if (Platform.isWindows) {
              // 测试Windows特定命令
              final result = await platformService.executeCommand('echo', [
                'Windows Test',
              ]);
              expect(result.exitCode, equals(0), reason: 'Windows echo命令应该成功');
              expect(
                result.stdout.toString(),
                contains('Windows Test'),
                reason: 'Windows echo应该输出正确内容',
              );
            } else {
              // 测试Unix特定命令
              final result = await platformService.executeCommand('echo', [
                'Unix Test',
              ]);
              expect(result.exitCode, equals(0), reason: 'Unix echo命令应该成功');
              expect(
                result.stdout.toString(),
                contains('Unix Test'),
                reason: 'Unix echo应该输出正确内容',
              );
            }

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Cross-Platform Test 8: Error Handling Consistency** - 错误处理应该在所有平台上保持一致',
        (WidgetTester tester) async {
          for (int i = 0; i < 30; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            final platformService = Get.find<PlatformService>();

            // 测试不存在的命令
            final invalidCommand =
                'definitely_not_a_real_command_${random.nextInt(999999)}';
            final result = await platformService.executeCommand(
              invalidCommand,
              [],
            );

            // 验证错误处理一致性
            expect(result.exitCode, isNot(equals(0)), reason: '无效命令应该返回非零退出码');

            // 错误信息应该存在（在stderr或自定义消息中）
            final hasErrorInfo =
                result.stderr.toString().isNotEmpty ||
                result.stdout.toString().contains('命令执行失败');
            expect(hasErrorInfo, isTrue, reason: '应该提供错误信息');

            Get.reset();
          }
        },
      );
    });

    group('JSON Processing Cross-Platform', () {
      testWidgets(
        '**Feature: programmer-toolbox, Cross-Platform Test 9: JSON Processing Consistency** - JSON处理应该在所有平台上保持一致',
        (WidgetTester tester) async {
          for (int i = 0; i < 10; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            final controller = Get.find<JsonFormatterViewModel>();

            // 生成测试数据
            final testData = {
              'platform': Platform.isWindows ? 'Windows' : 'Unix',
              'timestamp': DateTime.now().millisecondsSinceEpoch,
              'data': {
                'name': faker.person.name(),
                'value': random.nextDouble() * 1000,
                'items': List.generate(5, (j) => 'item_$j'),
              },
            };

            final jsonString = json.encode(testData);
            controller.inputText.value = jsonString;
            controller.formatJson();
            await tester.pumpAndSettle();

            // 验证跨平台一致性
            expect(
              controller.errorMessage.value.isEmpty,
              isTrue,
              reason: 'JSON处理应该在所有平台上成功',
            );
            expect(
              controller.outputText.value.isNotEmpty,
              isTrue,
              reason: '应该有格式化输出',
            );

            // 验证数据完整性
            final outputData = json.decode(controller.outputText.value);
            expect(outputData, equals(testData), reason: '跨平台JSON处理结果应该一致');

            // 验证格式化特征
            expect(
              controller.outputText.value.contains('\n'),
              isTrue,
              reason: '格式化输出应该包含换行符',
            );
            expect(
              controller.outputText.value.contains('  '),
              isTrue,
              reason: '格式化输出应该包含缩进',
            );

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Cross-Platform Test 10: Unicode and Special Characters** - Unicode和特殊字符处理应该跨平台一致',
        (WidgetTester tester) async {
          for (int i = 0; i < 50; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            final controller = Get.find<JsonFormatterViewModel>();

            // 生成包含Unicode和特殊字符的测试数据
            final testData = {
              'chinese': '中文测试数据',
              'emoji': '🚀📱💻',
              'special': '!@#\$%^&*()_+-=[]{}|;:,.<>?',
              'unicode': '\u4e2d\u6587\u6d4b\u8bd5',
              'mixed': '${faker.person.name()} 🌟 测试',
              'path': Platform.isWindows ? 'C:\\测试\\路径' : '/测试/路径',
            };

            final jsonString = json.encode(testData);
            controller.inputText.value = jsonString;
            controller.formatJson();
            await tester.pumpAndSettle();

            // 验证Unicode处理
            expect(
              controller.errorMessage.value.isEmpty,
              isTrue,
              reason: 'Unicode字符应该正确处理',
            );
            expect(
              controller.outputText.value.isNotEmpty,
              isTrue,
              reason: '应该有格式化输出',
            );

            // 验证特殊字符保持
            final outputData = json.decode(controller.outputText.value);
            expect(
              outputData['chinese'],
              equals('中文测试数据'),
              reason: '中文字符应该保持不变',
            );
            expect(
              outputData['emoji'],
              equals('🚀📱💻'),
              reason: 'Emoji应该保持不变',
            );
            expect(
              outputData['special'],
              contains('!@#'),
              reason: '特殊字符应该保持不变',
            );

            Get.reset();
          }
        },
      );
    });

    group('UI Responsiveness Cross-Platform', () {
      testWidgets(
        '**Feature: programmer-toolbox, Cross-Platform Test 11: UI Layout Consistency** - UI布局应该在不同平台上保持一致',
        (WidgetTester tester) async {
          for (int i = 0; i < 30; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            // 验证主页布局
            expect(find.text('欢迎使用程序员百宝箱'), findsOneWidget, reason: '主页标题应该显示');
            expect(find.text('JSON格式化'), findsOneWidget, reason: 'JSON模块应该显示');
            expect(find.text('ADB管理'), findsOneWidget, reason: 'ADB模块应该显示');

            // 验证网格布局
            expect(find.byType(GridView), findsOneWidget, reason: '应该有网格布局');
            expect(
              find.byType(Card),
              findsAtLeastNWidgets(2),
              reason: '应该有模块卡片',
            );

            // 测试响应式布局
            final screenSize = tester.getSize(find.byType(MaterialApp));
            expect(screenSize.width, greaterThan(0), reason: '屏幕宽度应该大于0');
            expect(screenSize.height, greaterThan(0), reason: '屏幕高度应该大于0');

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Cross-Platform Test 12: Theme and Styling Consistency** - 主题和样式应该跨平台一致',
        (WidgetTester tester) async {
          for (int i = 0; i < 20; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            // 验证Material App配置
            final materialApp = tester.widget<MaterialApp>(
              find.byType(MaterialApp),
            );
            expect(materialApp.theme, isNotNull, reason: '应该有亮色主题');
            expect(materialApp.darkTheme, isNotNull, reason: '应该有暗色主题');

            // 验证主题配置
            expect(
              materialApp.theme!.useMaterial3,
              isTrue,
              reason: '应该使用Material 3',
            );
            expect(
              materialApp.darkTheme!.useMaterial3,
              isTrue,
              reason: '暗色主题也应该使用Material 3',
            );

            // 验证颜色方案
            expect(
              materialApp.theme!.colorScheme,
              isNotNull,
              reason: '应该有颜色方案',
            );
            expect(
              materialApp.darkTheme!.colorScheme,
              isNotNull,
              reason: '暗色主题应该有颜色方案',
            );

            Get.reset();
          }
        },
      );
    });

    group('File System Operations Cross-Platform', () {
      testWidgets(
        '**Feature: programmer-toolbox, Cross-Platform Test 13: Path Joining Consistency** - 路径连接应该跨平台一致',
        (WidgetTester tester) async {
          for (int i = 0; i < 10; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            // 生成路径组件
            final baseDir = faker.lorem.word().replaceAll(' ', '_');
            final subDir = faker.lorem.word().replaceAll(' ', '_');
            final fileName = '${faker.lorem.word()}.txt';

            // 使用path包进行路径连接
            final joinedPath = path.join(baseDir, subDir, fileName);

            // 验证路径连接结果
            expect(
              joinedPath.contains(baseDir),
              isTrue,
              reason: '连接的路径应该包含基础目录',
            );
            expect(joinedPath.contains(subDir), isTrue, reason: '连接的路径应该包含子目录');
            expect(
              joinedPath.contains(fileName),
              isTrue,
              reason: '连接的路径应该包含文件名',
            );

            // 验证平台特定的分隔符
            if (Platform.isWindows) {
              expect(
                joinedPath.contains('\\') || joinedPath.contains('/'),
                isTrue,
                reason: 'Windows路径应该包含路径分隔符',
              );
            } else {
              expect(joinedPath.contains('/'), isTrue, reason: 'Unix路径应该包含正斜杠');
            }

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Cross-Platform Test 14: File Extension Handling** - 文件扩展名处理应该跨平台一致',
        (WidgetTester tester) async {
          for (int i = 0; i < 50; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            final controller = Get.find<AdbManagerViewModel>();

            // 测试APK文件路径
            final fileName = faker.lorem.word();
            final apkPath = Platform.isWindows
                ? 'C:\\Downloads\\$fileName.apk'
                : '/Users/Downloads/$fileName.apk';

            controller.apkPath.value = apkPath;
            await tester.pumpAndSettle();

            // 验证路径设置
            expect(
              controller.apkPath.value,
              equals(apkPath),
              reason: 'APK路径应该正确设置',
            );
            expect(
              controller.apkPath.value.endsWith('.apk'),
              isTrue,
              reason: 'APK路径应该以.apk结尾',
            );

            // 验证路径格式
            if (Platform.isWindows) {
              expect(
                controller.apkPath.value.contains('\\'),
                isTrue,
                reason: 'Windows APK路径应该包含反斜杠',
              );
            } else {
              expect(
                controller.apkPath.value.startsWith('/'),
                isTrue,
                reason: 'Unix APK路径应该以/开头',
              );
            }

            Get.reset();
          }
        },
      );
    });
  });
}
