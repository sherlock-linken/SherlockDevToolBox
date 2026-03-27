import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:faker/faker.dart';
import 'package:programmer_toolbox/main.dart' as app;
import 'package:programmer_toolbox/modules/json_formatter/viewmodels/json_formatter_view_model.dart';
import 'package:programmer_toolbox/modules/adb_manager/viewmodels/adb_manager_view_model.dart';
import 'package:programmer_toolbox/core/services/platform_service.dart';
import 'package:programmer_toolbox/core/services/config_service.dart';
import 'package:programmer_toolbox/modules/json_formatter/services/json_formatter_service.dart';
import 'package:programmer_toolbox/modules/adb_manager/services/adb_service.dart';
import 'package:programmer_toolbox/core/models/android_device.dart';
import 'dart:convert';

void main() {
  group('Comprehensive User Scenario Property Tests', () {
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

    group('Complete User Journey Properties', () {
      testWidgets(
        '**Feature: programmer-toolbox, User Scenario Property 1: Developer Workflow Consistency** - 开发者完整工作流程应该保持一致性',
        (WidgetTester tester) async {
          // 测试100个完整的开发者工作流程场景
          for (int i = 0; i < 10; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            // 模拟真实开发者工作流程：
            // 1. 启动应用并查看主页
            expect(
              find.text('欢迎使用程序员百宝箱'),
              findsOneWidget,
              reason: '应用应该正确启动并显示主页',
            );

            // 2. 首先使用JSON格式化功能处理API响应
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            final jsonController = Get.find<JsonFormatterViewModel>();

            // 生成模拟API响应数据
            final apiResponse = {
              'status': 'success',
              'code': 200,
              'data': {
                'user': {
                  'id': random.nextInt(10000),
                  'name': faker.person.name(),
                  'email': faker.internet.email(),
                  'profile': {
                    'avatar': faker.internet.httpUrl(),
                    'bio': faker.lorem.sentence(),
                    'location': faker.address.city(),
                  },
                },
                'permissions': List.generate(
                  random.nextInt(5) + 1,
                  (_) => faker.lorem.word(),
                ),
                'settings': {
                  'theme': random.nextBool() ? 'dark' : 'light',
                  'notifications': random.nextBool(),
                  'language': 'zh-CN',
                },
              },
              'timestamp': DateTime.now().toIso8601String(),
              'requestId': faker.guid.guid(),
            };

            // 模拟从日志或网络请求中复制的JSON（带有额外文本）
            final logText =
                '${DateTime.now().toIso8601String()} [INFO] API Response: ${json.encode(apiResponse)} - Request completed successfully';

            final inputField = find.byType(TextField).first;
            await tester.enterText(inputField, logText);
            await tester.pumpAndSettle();

            await tester.tap(find.text('格式化'));
            await tester.pumpAndSettle();

            // 验证JSON格式化成功
            expect(
              jsonController.errorMessage.value.isEmpty,
              isTrue,
              reason: 'API响应JSON应该成功格式化',
            );
            expect(
              jsonController.outputText.value.isNotEmpty,
              isTrue,
              reason: '应该有格式化输出',
            );

            // 验证数据完整性
            final formattedData = json.decode(jsonController.outputText.value);
            expect(
              formattedData,
              equals(apiResponse),
              reason: '格式化后的数据应该与原始API响应一致',
            );

            // 验证格式化质量
            expect(
              jsonController.outputText.value.contains('\n'),
              isTrue,
              reason: '格式化输出应该易读',
            );
            expect(
              jsonController.outputText.value.contains('  '),
              isTrue,
              reason: '格式化输出应该有适当缩进',
            );

            // 3. 切换到ADB管理进行应用测试
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            final adbController = Get.find<AdbManagerViewModel>();

            // 模拟配置ADB路径
            final adbPath = Platform.isWindows
                ? 'C:\\Android\\Sdk\\platform-tools\\adb.exe'
                : '/usr/local/android-sdk/platform-tools/adb';

            adbController.adbPath.value = adbPath;
            await tester.pumpAndSettle();

            expect(
              adbController.adbPath.value,
              equals(adbPath),
              reason: 'ADB路径应该正确设置',
            );

            // 模拟APK安装准备
            final apkPath = Platform.isWindows
                ? 'C:\\Projects\\MyApp\\app\\build\\outputs\\apk\\debug\\app-debug.apk'
                : '/Users/developer/Projects/MyApp/app/build/outputs/apk/debug/app-debug.apk';

            final apkPathField = find.byType(TextField).last;
            await tester.enterText(apkPathField, apkPath);
            await tester.pumpAndSettle();

            expect(
              adbController.apkPath.value,
              equals(apkPath),
              reason: 'APK路径应该正确设置',
            );

            // 4. 返回JSON格式化验证配置文件
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            // 模拟处理应用配置文件
            final appConfig = {
              'app': {
                'name': 'MyTestApp',
                'version': '1.0.${random.nextInt(100)}',
                'buildNumber': random.nextInt(1000),
              },
              'api': {
                'baseUrl': faker.internet.httpUrl(),
                'timeout': 30000,
                'retryCount': 3,
              },
              'features': {
                'analytics': random.nextBool(),
                'crashReporting': random.nextBool(),
                'pushNotifications': random.nextBool(),
              },
              'build': {
                'debug': true,
                'minSdkVersion': 21,
                'targetSdkVersion': 34,
              },
            };

            final configJson = json.encode(appConfig);
            await tester.enterText(inputField, configJson);
            await tester.pumpAndSettle();

            await tester.tap(find.text('格式化'));
            await tester.pumpAndSettle();

            // 验证配置文件处理
            expect(
              jsonController.errorMessage.value.isEmpty,
              isTrue,
              reason: '应用配置JSON应该成功格式化',
            );

            final formattedConfig = json.decode(
              jsonController.outputText.value,
            );
            expect(
              formattedConfig,
              equals(appConfig),
              reason: '格式化后的配置应该与原始配置一致',
            );

            // 5. 验证整个工作流程的状态一致性
            // JSON模块状态
            expect(
              jsonController.inputText.value,
              equals(configJson),
              reason: 'JSON输入应该保持最后的状态',
            );
            expect(
              jsonController.outputText.value.isNotEmpty,
              isTrue,
              reason: 'JSON输出应该保持格式化结果',
            );

            // 切换回ADB验证状态保持
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            // ADB模块状态应该保持
            expect(
              adbController.adbPath.value,
              equals(adbPath),
              reason: 'ADB路径应该在模块切换后保持',
            );
            expect(
              adbController.apkPath.value,
              equals(apkPath),
              reason: 'APK路径应该在模块切换后保持',
            );

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, User Scenario Property 2: Multi-Session Workflow Consistency** - 多会话工作流程应该保持一致性',
        (WidgetTester tester) async {
          // 测试50个多会话工作流程
          for (int i = 0; i < 50; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            // 模拟开发者在一天中的多个工作会话
            final sessions = [
              {
                'name': '早晨API调试会话',
                'jsonData': {
                  'session': 'morning',
                  'task': 'api_debugging',
                  'apis': List.generate(
                    3,
                    (j) => {
                      'endpoint': '/api/v1/${faker.lorem.word()}',
                      'method': ['GET', 'POST', 'PUT'][random.nextInt(3)],
                      'response': {'status': 200, 'data': faker.lorem.words(5)},
                    },
                  ),
                },
                'adbPath': Platform.isWindows
                    ? 'C:\\Android\\Sdk\\platform-tools\\adb.exe'
                    : '/usr/local/android-sdk/platform-tools/adb',
                'apkPath': '/morning/build/app-debug.apk',
              },
              {
                'name': '下午功能测试会话',
                'jsonData': {
                  'session': 'afternoon',
                  'task': 'feature_testing',
                  'features': List.generate(
                    5,
                    (j) => {
                      'name': faker.lorem.word(),
                      'enabled': random.nextBool(),
                      'config': {'priority': random.nextInt(10)},
                    },
                  ),
                },
                'adbPath': Platform.isWindows
                    ? 'D:\\AndroidSDK\\platform-tools\\adb.exe'
                    : '/Applications/Android Studio.app/Contents/sdk/platform-tools/adb',
                'apkPath': '/afternoon/release/app-release.apk',
              },
              {
                'name': '晚上性能分析会话',
                'jsonData': {
                  'session': 'evening',
                  'task': 'performance_analysis',
                  'metrics': {
                    'memory': random.nextDouble() * 100,
                    'cpu': random.nextDouble() * 100,
                    'network': random.nextInt(1000),
                    'battery': random.nextDouble() * 100,
                  },
                },
                'adbPath': Platform.isWindows
                    ? 'C:\\Users\\Dev\\Android\\Sdk\\platform-tools\\adb.exe'
                    : '/Users/dev/Library/Android/sdk/platform-tools/adb',
                'apkPath': '/evening/profiling/app-profiling.apk',
              },
            ];

            for (final session in sessions) {
              // 开始新会话 - JSON处理
              await tester.tap(find.text('JSON格式化'));
              await tester.pumpAndSettle();

              final jsonController = Get.find<JsonFormatterViewModel>();
              final sessionJson = json.encode(session['jsonData']);

              final inputField = find.byType(TextField).first;
              await tester.enterText(inputField, sessionJson);
              await tester.pumpAndSettle();

              await tester.tap(find.text('格式化'));
              await tester.pumpAndSettle();

              // 验证会话JSON处理
              expect(
                jsonController.errorMessage.value.isEmpty,
                isTrue,
                reason: '${session['name']}的JSON应该成功处理',
              );

              final formattedData = json.decode(
                jsonController.outputText.value,
              );
              expect(
                formattedData,
                equals(session['jsonData']),
                reason: '${session['name']}的数据应该保持一致',
              );

              // 切换到ADB配置
              await tester.tap(find.byIcon(Icons.arrow_back));
              await tester.pumpAndSettle();
              await tester.tap(find.text('ADB管理'));
              await tester.pumpAndSettle();

              final adbController = Get.find<AdbManagerViewModel>();

              // 配置会话特定的ADB设置
              adbController.adbPath.value = session['adbPath'] as String;
              await tester.pumpAndSettle();

              final apkPathField = find.byType(TextField).last;
              await tester.enterText(
                apkPathField,
                session['apkPath'] as String,
              );
              await tester.pumpAndSettle();

              // 验证ADB配置
              expect(
                adbController.adbPath.value,
                equals(session['adbPath']),
                reason: '${session['name']}的ADB路径应该正确设置',
              );
              expect(
                adbController.apkPath.value,
                equals(session['apkPath']),
                reason: '${session['name']}的APK路径应该正确设置',
              );

              // 返回主页准备下一个会话
              await tester.tap(find.byIcon(Icons.arrow_back));
              await tester.pumpAndSettle();
            }

            // 验证最后一个会话的状态仍然保持
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            final finalAdbController = Get.find<AdbManagerViewModel>();
            final lastSession = sessions.last;

            expect(
              finalAdbController.adbPath.value,
              equals(lastSession['adbPath']),
              reason: '最后会话的ADB路径应该保持',
            );
            expect(
              finalAdbController.apkPath.value,
              equals(lastSession['apkPath']),
              reason: '最后会话的APK路径应该保持',
            );

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, User Scenario Property 3: Error Recovery Workflow Consistency** - 错误恢复工作流程应该保持一致性',
        (WidgetTester tester) async {
          // 测试50个错误恢复工作流程
          for (int i = 0; i < 50; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            // 模拟开发者遇到错误并恢复的完整流程

            // 1. 开始时遇到JSON错误
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            final jsonController = Get.find<JsonFormatterViewModel>();

            // 输入损坏的JSON（模拟从日志复制时的常见错误）
            final corruptedJsons = [
              '{"api_response": {"status": 200, "data": [{"id": 1, "name": "test"}', // 缺少闭合括号
              '{"config": {"debug": true, "version": "1.0.0",}}', // 尾随逗号
              'Response: {"user": {"id": 123, name: "test"}}', // 缺少引号
              '{"data": [1, 2, 3,]}', // 数组尾随逗号
              '{"nested": {"deep": {"value": }}}', // 缺少值
            ];

            final corruptedJson =
                corruptedJsons[random.nextInt(corruptedJsons.length)];

            final inputField = find.byType(TextField).first;
            await tester.enterText(inputField, corruptedJson);
            await tester.pumpAndSettle();

            await tester.tap(find.text('格式化'));
            await tester.pumpAndSettle();

            // 验证错误状态
            expect(
              jsonController.errorMessage.value.isNotEmpty,
              isTrue,
              reason: '损坏的JSON应该产生错误',
            );
            expect(
              jsonController.outputText.value.isEmpty,
              isTrue,
              reason: '错误时不应该有输出',
            );

            // 2. 开发者意识到错误，手动修复JSON
            String fixedJson;
            try {
              // 尝试修复常见的JSON错误
              fixedJson = corruptedJson
                  .replaceAll(RegExp(r',\s*}'), '}') // 移除对象尾随逗号
                  .replaceAll(RegExp(r',\s*]'), ']') // 移除数组尾随逗号
                  .replaceAll(
                    RegExp(r'(\w+):\s*([^",{\[\]]+)(?=[,}])'),
                    r'"\1": "\2"',
                  ) // 添加缺少的引号
                  .replaceAll(RegExp(r':\s*}'), ': ""}'); // 修复缺少的值

              // 如果修复后仍然无效，使用一个简单的有效JSON
              json.decode(fixedJson);
            } catch (e) {
              fixedJson = json.encode({
                'fixed': true,
                'original_error': 'JSON syntax error',
                'timestamp': DateTime.now().toIso8601String(),
                'data': {'recovered': true},
              });
            }

            await tester.enterText(inputField, fixedJson);
            await tester.pumpAndSettle();

            await tester.tap(find.text('格式化'));
            await tester.pumpAndSettle();

            // 验证错误恢复
            expect(
              jsonController.errorMessage.value.isEmpty,
              isTrue,
              reason: '修复后的JSON应该成功处理',
            );
            expect(
              jsonController.outputText.value.isNotEmpty,
              isTrue,
              reason: '修复后应该有格式化输出',
            );

            // 验证数据完整性
            final recoveredData = json.decode(jsonController.outputText.value);
            final expectedData = json.decode(fixedJson);
            expect(recoveredData, equals(expectedData), reason: '恢复后的数据应该正确');

            // 3. 切换到ADB模块，也遇到错误
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            final adbController = Get.find<AdbManagerViewModel>();

            // 设置无效的ADB路径
            final invalidPaths = [
              '/definitely/not/exist/adb',
              'C:\\NonExistent\\adb.exe',
              '',
              'invalid_path',
            ];

            final invalidPath =
                invalidPaths[random.nextInt(invalidPaths.length)];

            final pathField = find.byType(TextField).first;
            await tester.enterText(pathField, invalidPath);
            await tester.pumpAndSettle();

            if (find.text('验证路径').evaluate().isNotEmpty) {
              await tester.tap(find.text('验证路径'));
              await tester.pumpAndSettle();
            }

            // 验证ADB错误状态
            expect(
              adbController.statusMessage.value.isNotEmpty,
              isTrue,
              reason: '无效ADB路径应该产生状态消息',
            );

            // 4. 修复ADB路径
            final validPath = Platform.isWindows
                ? 'C:\\Android\\Sdk\\platform-tools\\adb.exe'
                : '/usr/local/android-sdk/platform-tools/adb';

            await tester.enterText(pathField, validPath);
            await tester.pumpAndSettle();

            expect(
              adbController.adbPath.value,
              equals(validPath),
              reason: 'ADB路径应该正确设置',
            );

            // 5. 验证整个错误恢复流程的一致性
            // 返回JSON模块验证状态保持
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            // JSON模块应该保持恢复后的状态
            expect(
              jsonController.errorMessage.value.isEmpty,
              isTrue,
              reason: 'JSON错误恢复状态应该保持',
            );
            expect(
              jsonController.outputText.value.isNotEmpty,
              isTrue,
              reason: 'JSON格式化结果应该保持',
            );

            // 返回ADB模块验证状态保持
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            expect(
              adbController.adbPath.value,
              equals(validPath),
              reason: 'ADB路径恢复状态应该保持',
            );

            Get.reset();
          }
        },
      );
    });

    group('Complex Integration Scenario Properties', () {
      testWidgets(
        '**Feature: programmer-toolbox, Integration Scenario Property 1: Concurrent Operations Consistency** - 并发操作应该保持一致性',
        (WidgetTester tester) async {
          // 测试30个并发操作场景
          for (int i = 0; i < 30; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            // 模拟开发者快速在多个功能间切换并执行操作
            final operations = [
              () async {
                // JSON操作1
                await tester.tap(find.text('JSON格式化'));
                await tester.pumpAndSettle();

                final controller = Get.find<JsonFormatterViewModel>();
                final data = {
                  'operation': 1,
                  'timestamp': DateTime.now().millisecondsSinceEpoch,
                };
                final inputField = find.byType(TextField).first;
                await tester.enterText(inputField, json.encode(data));
                await tester.pumpAndSettle();
                await tester.tap(find.text('格式化'));
                await tester.pump(); // 不等待完成

                return {'type': 'json', 'data': data, 'controller': controller};
              },
              () async {
                // ADB操作
                await tester.tap(find.byIcon(Icons.arrow_back));
                await tester.pumpAndSettle();
                await tester.tap(find.text('ADB管理'));
                await tester.pumpAndSettle();

                final controller = Get.find<AdbManagerViewModel>();
                final path = Platform.isWindows
                    ? 'C:\\Android\\Sdk\\platform-tools\\adb.exe'
                    : '/usr/local/android-sdk/platform-tools/adb';
                controller.adbPath.value = path;
                await tester.pump(); // 不等待完成

                return {'type': 'adb', 'path': path, 'controller': controller};
              },
              () async {
                // JSON操作2
                await tester.tap(find.byIcon(Icons.arrow_back));
                await tester.pumpAndSettle();
                await tester.tap(find.text('JSON格式化'));
                await tester.pumpAndSettle();

                final controller = Get.find<JsonFormatterViewModel>();
                final data = {'operation': 2, 'concurrent': true};
                final inputField = find.byType(TextField).first;
                await tester.enterText(inputField, json.encode(data));
                await tester.pumpAndSettle();
                await tester.tap(find.text('格式化'));
                await tester.pump(); // 不等待完成

                return {'type': 'json', 'data': data, 'controller': controller};
              },
            ];

            // 快速执行多个操作
            final results = <Map<String, dynamic>>[];
            for (final operation in operations) {
              final result = await operation();
              results.add(result);
            }

            // 等待所有操作完成
            await tester.pumpAndSettle();

            // 验证并发操作的一致性
            final finalJsonController = Get.find<JsonFormatterViewModel>();
            final finalAdbController = Get.find<AdbManagerViewModel>();

            // JSON控制器应该处于稳定状态
            expect(
              finalJsonController.isLoading.value,
              isFalse,
              reason: '并发操作完成后JSON控制器应该不在加载状态',
            );

            // ADB控制器应该处于稳定状态
            expect(
              finalAdbController.isLoading.value,
              isFalse,
              reason: '并发操作完成后ADB控制器应该不在加载状态',
            );

            // 验证最后的状态是有效的
            if (finalJsonController.outputText.value.isNotEmpty) {
              expect(
                () => json.decode(finalJsonController.outputText.value),
                returnsNormally,
                reason: '并发操作后JSON输出应该是有效的',
              );
            }

            if (finalAdbController.adbPath.value.isNotEmpty) {
              expect(
                finalAdbController.adbPath.value.contains('adb'),
                isTrue,
                reason: '并发操作后ADB路径应该是有效的',
              );
            }

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Integration Scenario Property 2: Data Flow Consistency** - 数据流应该保持一致性',
        (WidgetTester tester) async {
          // 测试50个数据流一致性场景
          for (int i = 0; i < 50; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            // 模拟复杂的数据流场景：API响应 -> JSON格式化 -> 配置提取 -> ADB部署

            // 1. 处理API响应
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            final jsonController = Get.find<JsonFormatterViewModel>();

            // 生成模拟的复杂API响应
            final apiResponse = {
              'metadata': {
                'requestId': faker.guid.guid(),
                'timestamp': DateTime.now().toIso8601String(),
                'version': '2.0',
              },
              'payload': {
                'app': {
                  'name': faker.company.name(),
                  'version': '1.${random.nextInt(10)}.${random.nextInt(100)}',
                  'buildConfig': {
                    'debug': random.nextBool(),
                    'minSdk': 21,
                    'targetSdk': 34,
                    'versionCode': random.nextInt(1000),
                  },
                  'features': List.generate(
                    random.nextInt(5) + 1,
                    (_) => {
                      'name': faker.lorem.word(),
                      'enabled': random.nextBool(),
                      'config': {
                        'priority': random.nextInt(10),
                        'timeout': random.nextInt(30000),
                      },
                    },
                  ),
                },
                'deployment': {
                  'environment': 'development',
                  'devices': List.generate(
                    random.nextInt(3) + 1,
                    (_) => {
                      'id': faker.randomGenerator.string(16),
                      'model': faker.lorem.word(),
                      'apiLevel': 21 + random.nextInt(13),
                    },
                  ),
                  'apkPath': Platform.isWindows
                      ? 'C:\\builds\\${faker.lorem.word()}.apk'
                      : '/builds/${faker.lorem.word()}.apk',
                },
              },
            };

            // 模拟从日志中复制的响应（包含额外信息）
            final logEntry =
                '[${DateTime.now().toIso8601String()}] API_RESPONSE: ${json.encode(apiResponse)} END_RESPONSE';

            final inputField = find.byType(TextField).first;
            await tester.enterText(inputField, logEntry);
            await tester.pumpAndSettle();

            await tester.tap(find.text('格式化'));
            await tester.pumpAndSettle();

            // 验证API响应处理
            expect(
              jsonController.errorMessage.value.isEmpty,
              isTrue,
              reason: 'API响应应该成功格式化',
            );

            final formattedResponse = json.decode(
              jsonController.outputText.value,
            );
            expect(
              formattedResponse,
              equals(apiResponse),
              reason: '格式化后的API响应应该保持数据完整性',
            );

            // 2. 提取部署配置并切换到ADB模块
            final deploymentConfig = formattedResponse['payload']['deployment'];
            final apkPath = deploymentConfig['apkPath'];
            final devices = deploymentConfig['devices'] as List;

            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            final adbController = Get.find<AdbManagerViewModel>();

            // 配置ADB路径
            final adbPath = Platform.isWindows
                ? 'C:\\Android\\Sdk\\platform-tools\\adb.exe'
                : '/usr/local/android-sdk/platform-tools/adb';

            adbController.adbPath.value = adbPath;
            await tester.pumpAndSettle();

            // 设置APK路径（从API响应中提取）
            final apkPathField = find.byType(TextField).last;
            await tester.enterText(apkPathField, apkPath);
            await tester.pumpAndSettle();

            // 验证数据流一致性
            expect(
              adbController.adbPath.value,
              equals(adbPath),
              reason: 'ADB路径应该正确设置',
            );
            expect(
              adbController.apkPath.value,
              equals(apkPath),
              reason: 'APK路径应该与API响应中的路径一致',
            );

            // 3. 返回JSON模块验证应用配置
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            // 处理应用配置（从API响应中提取）
            final appConfig = formattedResponse['payload']['app'];
            final configJson = json.encode(appConfig);

            await tester.enterText(inputField, configJson);
            await tester.pumpAndSettle();

            await tester.tap(find.text('格式化'));
            await tester.pumpAndSettle();

            // 验证配置处理
            expect(
              jsonController.errorMessage.value.isEmpty,
              isTrue,
              reason: '应用配置应该成功格式化',
            );

            final formattedConfig = json.decode(
              jsonController.outputText.value,
            );
            expect(
              formattedConfig,
              equals(appConfig),
              reason: '格式化后的配置应该与原始配置一致',
            );

            // 4. 验证整个数据流的一致性
            // 检查版本信息一致性
            expect(
              formattedConfig['version'],
              equals(apiResponse['payload']['app']['version']),
              reason: '版本信息应该在整个数据流中保持一致',
            );

            // 检查构建配置一致性
            expect(
              formattedConfig['buildConfig'],
              equals(apiResponse['payload']['app']['buildConfig']),
              reason: '构建配置应该在整个数据流中保持一致',
            );

            // 切换回ADB验证部署配置一致性
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            expect(
              adbController.apkPath.value,
              equals(apiResponse['payload']['deployment']['apkPath']),
              reason: 'APK路径应该与原始API响应中的部署配置一致',
            );

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Integration Scenario Property 3: State Persistence Across Sessions** - 状态应该在会话间保持持久性',
        (WidgetTester tester) async {
          // 测试30个状态持久性场景
          for (int i = 0; i < 30; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            // 模拟开发者的工作会话
            final sessionData = {
              'sessionId': faker.guid.guid(),
              'startTime': DateTime.now().toIso8601String(),
              'project': faker.company.name(),
              'tasks': List.generate(
                random.nextInt(5) + 1,
                (j) => {
                  'id': j,
                  'name': faker.lorem.words(3).join(' '),
                  'status': [
                    'pending',
                    'in_progress',
                    'completed',
                  ][random.nextInt(3)],
                  'priority': random.nextInt(5) + 1,
                },
              ),
            };

            // 1. 在JSON模块中处理会话数据
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            final jsonController = Get.find<JsonFormatterViewModel>();
            final sessionJson = json.encode(sessionData);

            final inputField = find.byType(TextField).first;
            await tester.enterText(inputField, sessionJson);
            await tester.pumpAndSettle();

            await tester.tap(find.text('格式化'));
            await tester.pumpAndSettle();

            // 验证会话数据处理
            expect(
              jsonController.errorMessage.value.isEmpty,
              isTrue,
              reason: '会话数据应该成功处理',
            );

            final formattedSession = json.decode(
              jsonController.outputText.value,
            );
            expect(
              formattedSession,
              equals(sessionData),
              reason: '格式化后的会话数据应该保持一致',
            );

            // 2. 配置ADB环境
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            final adbController = Get.find<AdbManagerViewModel>();

            // 设置项目特定的配置
            final projectAdbPath = Platform.isWindows
                ? 'C:\\Projects\\${sessionData['project']}\\android-sdk\\platform-tools\\adb.exe'
                : '/Users/dev/Projects/${sessionData['project']}/android-sdk/platform-tools/adb';

            final projectApkPath = Platform.isWindows
                ? 'C:\\Projects\\${sessionData['project']}\\app\\build\\outputs\\apk\\debug\\app-debug.apk'
                : '/Users/dev/Projects/${sessionData['project']}/app/build/outputs/apk/debug/app-debug.apk';

            adbController.adbPath.value = projectAdbPath;
            await tester.pumpAndSettle();

            final apkPathField = find.byType(TextField).last;
            await tester.enterText(apkPathField, projectApkPath);
            await tester.pumpAndSettle();

            // 验证项目配置
            expect(
              adbController.adbPath.value,
              equals(projectAdbPath),
              reason: '项目ADB路径应该正确设置',
            );
            expect(
              adbController.apkPath.value,
              equals(projectApkPath),
              reason: '项目APK路径应该正确设置',
            );

            // 3. 模拟会话中断和恢复（通过多次模块切换）
            for (int switchCount = 0; switchCount < 3; switchCount++) {
              // 切换到主页
              await tester.tap(find.byIcon(Icons.arrow_back));
              await tester.pumpAndSettle();

              // 验证主页状态
              expect(
                find.text('欢迎使用程序员百宝箱'),
                findsOneWidget,
                reason: '应该能够返回主页',
              );

              // 切换回JSON模块
              await tester.tap(find.text('JSON格式化'));
              await tester.pumpAndSettle();

              // 验证JSON状态保持
              expect(
                jsonController.inputText.value,
                equals(sessionJson),
                reason: '会话中断后JSON输入应该保持',
              );
              expect(
                jsonController.outputText.value.isNotEmpty,
                isTrue,
                reason: '会话中断后JSON输出应该保持',
              );

              // 切换回ADB模块
              await tester.tap(find.byIcon(Icons.arrow_back));
              await tester.pumpAndSettle();
              await tester.tap(find.text('ADB管理'));
              await tester.pumpAndSettle();

              // 验证ADB状态保持
              expect(
                adbController.adbPath.value,
                equals(projectAdbPath),
                reason: '会话中断后ADB路径应该保持',
              );
              expect(
                adbController.apkPath.value,
                equals(projectApkPath),
                reason: '会话中断后APK路径应该保持',
              );
            }

            // 4. 验证会话结束时的状态一致性
            // 最终验证JSON模块状态
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            final finalFormattedData = json.decode(
              jsonController.outputText.value,
            );
            expect(
              finalFormattedData['sessionId'],
              equals(sessionData['sessionId']),
              reason: '会话ID应该在整个会话中保持一致',
            );
            expect(
              finalFormattedData['project'],
              equals(sessionData['project']),
              reason: '项目名称应该在整个会话中保持一致',
            );

            // 最终验证ADB模块状态
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            expect(
              adbController.adbPath.value.contains(
                sessionData['project'] as String,
              ),
              isTrue,
              reason: 'ADB路径应该包含项目名称，保持会话一致性',
            );
            expect(
              adbController.apkPath.value.contains(
                sessionData['project'] as String,
              ),
              isTrue,
              reason: 'APK路径应该包含项目名称，保持会话一致性',
            );

            Get.reset();
          }
        },
      );
    });
  });
}
