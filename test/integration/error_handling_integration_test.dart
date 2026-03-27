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
import 'dart:convert';

void main() {
  group('Error Handling Integration Tests', () {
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

    group('JSON Error Handling Integration', () {
      testWidgets(
        '**Feature: programmer-toolbox, Error Integration Test 1: Invalid JSON Error Recovery** - 无效JSON错误应该能够优雅恢复',
        (WidgetTester tester) async {
          // **验证：需求 5.1, 5.2**

          for (int i = 0; i < 10; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            final controller = Get.find<JsonFormatterViewModel>();

            // 生成各种无效JSON
            final invalidJsonInputs = [
              // 语法错误
              '{"name": "test", "value":',
              '{"name": "test"',
              '{name: "test"}',
              '{"name": test}',
              // 不完整的数组
              '[1, 2, 3',
              '[1, 2, 3,]',
              // 尾随逗号
              '{"name": "test",}',
              '{"arr": [1, 2, 3,]}',
              // 纯文本
              faker.lorem.sentences(3).join(' '),
              // 空内容
              '',
              '   ',
              '\n\t  \n',
              // 混合无效内容
              '${faker.lorem.sentence()} {"invalid": json} ${faker.lorem.sentence()}',
            ];

            final invalidInput =
                invalidJsonInputs[random.nextInt(invalidJsonInputs.length)];

            // 输入无效JSON
            final inputField = find.byType(TextField).first;
            await tester.enterText(inputField, invalidInput);
            await tester.pumpAndSettle();

            await tester.tap(find.text('格式化'));
            await tester.pumpAndSettle();

            // 验证错误状态
            expect(
              controller.errorMessage.value.isNotEmpty,
              isTrue,
              reason: '无效JSON应该产生错误信息: $invalidInput',
            );
            expect(
              controller.outputText.value.isEmpty,
              isTrue,
              reason: '错误时不应该有输出: $invalidInput',
            );

            // 验证错误信息是用户友好的中文
            expect(
              controller.errorMessage.value,
              anyOf([
                contains('输入文本为空'),
                contains('输入文本不包含有效的JSON格式'),
                contains('JSON格式化过程中发生错误'),
              ]),
              reason: '错误信息应该是用户友好的中文: ${controller.errorMessage.value}',
            );

            // 测试错误恢复 - 输入有效JSON
            final validData = {
              'recovery_test': i,
              'name': faker.person.name(),
              'timestamp': DateTime.now().millisecondsSinceEpoch,
            };
            final validJson = json.encode(validData);

            await tester.enterText(inputField, validJson);
            await tester.pumpAndSettle();

            await tester.tap(find.text('格式化'));
            await tester.pumpAndSettle();

            // 验证恢复后状态
            expect(
              controller.errorMessage.value.isEmpty,
              isTrue,
              reason: '恢复后错误信息应该清除',
            );
            expect(
              controller.outputText.value.isNotEmpty,
              isTrue,
              reason: '恢复后应该有正确输出',
            );

            // 验证数据完整性
            final outputData = json.decode(controller.outputText.value);
            expect(outputData, equals(validData), reason: '恢复后数据应该正确');

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Error Integration Test 2: Large JSON Error Handling** - 大型JSON错误应该正确处理',
        (WidgetTester tester) async {
          for (int i = 0; i < 30; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            final controller = Get.find<JsonFormatterViewModel>();

            // 生成大型但无效的JSON
            final largeInvalidJson = StringBuffer();
            largeInvalidJson.write('{"data": [');

            for (int j = 0; j < 50; j++) {
              largeInvalidJson.write(
                '{"id": $j, "name": "${faker.person.name()}"}',
              );
              if (j < 999) largeInvalidJson.write(',');
            }

            // 故意不闭合数组和对象，使其无效
            // largeInvalidJson.write(']}'); // 注释掉使其无效

            final inputField = find.byType(TextField).first;
            await tester.enterText(inputField, largeInvalidJson.toString());
            await tester.pumpAndSettle();

            final startTime = DateTime.now();
            await tester.tap(find.text('格式化'));
            await tester.pumpAndSettle();
            final endTime = DateTime.now();

            final duration = endTime.difference(startTime);

            // 验证错误处理性能
            expect(
              duration.inSeconds,
              lessThan(10),
              reason: '大型无效JSON错误处理应该在合理时间内完成',
            );

            // 验证错误状态
            expect(
              controller.errorMessage.value.isNotEmpty,
              isTrue,
              reason: '大型无效JSON应该产生错误',
            );
            expect(
              controller.outputText.value.isEmpty,
              isTrue,
              reason: '错误时不应该有输出',
            );

            // 验证应用仍然响应
            expect(
              controller.isLoading.value,
              isFalse,
              reason: '处理完成后加载状态应该为false',
            );

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Error Integration Test 3: Concurrent Error Handling** - 并发错误处理应该保持稳定',
        (WidgetTester tester) async {
          for (int i = 0; i < 20; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            final controller = Get.find<JsonFormatterViewModel>();

            // 快速连续输入多个无效JSON
            final invalidInputs = [
              '{"invalid": json}',
              '[1, 2, 3,]',
              '{"incomplete":',
              'plain text',
              '',
            ];

            for (final invalidInput in invalidInputs) {
              final inputField = find.byType(TextField).first;
              await tester.enterText(inputField, invalidInput);
              await tester.pumpAndSettle();

              await tester.tap(find.text('格式化'));
              await tester.pump(); // 不等待完成，模拟快速操作
            }

            await tester.pumpAndSettle(); // 等待所有操作完成

            // 验证最终状态一致性
            expect(
              controller.errorMessage.value.isNotEmpty,
              isTrue,
              reason: '并发错误操作后应该有错误信息',
            );
            expect(
              controller.outputText.value.isEmpty,
              isTrue,
              reason: '并发错误操作后不应该有输出',
            );
            expect(
              controller.isLoading.value,
              isFalse,
              reason: '并发操作完成后加载状态应该为false',
            );

            Get.reset();
          }
        },
      );
    });

    group('ADB Error Handling Integration', () {
      testWidgets(
        '**Feature: programmer-toolbox, Error Integration Test 4: Invalid ADB Path Error Handling** - 无效ADB路径错误应该正确处理',
        (WidgetTester tester) async {
          for (int i = 0; i < 50; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            final controller = Get.find<AdbManagerViewModel>();

            // 生成各种无效ADB路径
            final invalidPaths = [
              '/definitely/not/exist/adb',
              'C:\\NonExistent\\adb.exe',
              '/usr/bin/not_adb',
              '',
              '   ',
              'invalid_path_without_separators',
              '/path/with/spaces in name/adb',
              'relative/path/adb',
              '~/invalid/adb',
            ];

            final invalidPath =
                invalidPaths[random.nextInt(invalidPaths.length)];

            // 设置无效路径
            final pathField = find.byType(TextField).first;
            await tester.enterText(pathField, invalidPath);
            await tester.pumpAndSettle();

            await tester.tap(find.text('验证路径'));
            await tester.pumpAndSettle();

            // 验证错误处理
            expect(
              controller.statusMessage.value.isNotEmpty,
              isTrue,
              reason: '无效ADB路径应该产生状态消息: $invalidPath',
            );

            // 验证错误信息内容
            final statusMessage = controller.statusMessage.value.toLowerCase();
            expect(
              statusMessage.contains('无效') ||
                  statusMessage.contains('失败') ||
                  statusMessage.contains('错误') ||
                  statusMessage.contains('不存在'),
              isTrue,
              reason: '状态消息应该指示错误: ${controller.statusMessage.value}',
            );

            // 验证应用状态稳定
            expect(
              controller.isLoading.value,
              isFalse,
              reason: '验证完成后加载状态应该为false',
            );

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Error Integration Test 5: Device List Error Recovery** - 设备列表错误应该能够恢复',
        (WidgetTester tester) async {
          for (int i = 0; i < 30; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            final controller = Get.find<AdbManagerViewModel>();

            // 在没有有效ADB路径的情况下尝试刷新设备列表
            controller.adbPath.value = '/invalid/adb/path';
            await tester.pumpAndSettle();

            await tester.tap(find.text('刷新设备列表'));
            await tester.pumpAndSettle();

            // 验证错误处理
            expect(
              controller.devices.isEmpty,
              isTrue,
              reason: '无效ADB路径时设备列表应该为空',
            );
            expect(
              controller.statusMessage.value.isNotEmpty,
              isTrue,
              reason: '应该有状态消息指示问题',
            );

            // 验证应用没有崩溃
            expect(
              controller.isLoading.value,
              isFalse,
              reason: '操作完成后加载状态应该为false',
            );

            // 测试多次刷新的稳定性
            for (int j = 0; j < 3; j++) {
              await tester.tap(find.text('刷新设备列表'));
              await tester.pump();
            }
            await tester.pumpAndSettle();

            // 验证多次操作后的稳定性
            expect(controller.devices.isEmpty, isTrue, reason: '多次刷新后设备列表仍应为空');
            expect(
              controller.isLoading.value,
              isFalse,
              reason: '多次操作后加载状态应该为false',
            );

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Error Integration Test 6: APK Installation Error Handling** - APK安装错误应该正确处理',
        (WidgetTester tester) async {
          for (int i = 0; i < 30; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            final controller = Get.find<AdbManagerViewModel>();

            // 测试各种APK安装错误场景
            final errorScenarios = [
              // 没有选择设备
              {
                'device': null,
                'apk': '/path/to/app.apk',
                'description': '未选择设备',
              },
              // 无效APK路径
              {'device': 'mock_device', 'apk': '', 'description': '空APK路径'},
              {
                'device': 'mock_device',
                'apk': '/nonexistent/app.apk',
                'description': '不存在的APK',
              },
              {'device': 'mock_device', 'apk': '   ', 'description': '空白APK路径'},
            ];

            final scenario =
                errorScenarios[random.nextInt(errorScenarios.length)];

            // 设置测试场景
            if (scenario['device'] != null) {
              // 模拟设备选择（实际测试中设备可能不存在，但我们测试错误处理逻辑）
              controller.selectedDevice.value = null; // 确保没有选择设备
            }

            final apkPath = scenario['apk'] as String;
            final apkPathField = find.byType(TextField).last;
            await tester.enterText(apkPathField, apkPath);
            await tester.pumpAndSettle();

            // 尝试安装APK
            if (find.text('安装APK').evaluate().isNotEmpty) {
              await tester.tap(find.text('安装APK'));
              await tester.pumpAndSettle();
            }

            // 验证错误处理
            expect(
              controller.statusMessage.value.isNotEmpty,
              isTrue,
              reason: '${scenario['description']}应该产生状态消息',
            );

            // 验证错误信息内容
            final statusMessage = controller.statusMessage.value;
            expect(
              statusMessage.contains('错误') ||
                  statusMessage.contains('失败') ||
                  statusMessage.contains('请') ||
                  statusMessage.contains('无效'),
              isTrue,
              reason: '状态消息应该指示错误: $statusMessage',
            );

            // 验证应用状态稳定
            expect(
              controller.isLoading.value,
              isFalse,
              reason: '操作完成后加载状态应该为false',
            );

            Get.reset();
          }
        },
      );
    });

    group('System Error Handling Integration', () {
      testWidgets(
        '**Feature: programmer-toolbox, Error Integration Test 7: Platform Service Error Handling** - 平台服务错误应该正确处理',
        (WidgetTester tester) async {
          for (int i = 0; i < 30; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            final platformService = Get.find<PlatformService>();

            // 测试不存在的可执行文件检测
            final nonExistentExecutable =
                'definitely_not_real_${random.nextInt(999999)}';
            final result = await platformService.detectExecutablePath(
              nonExistentExecutable,
            );

            // 验证错误处理
            expect(result, isNull, reason: '不存在的可执行文件应该返回null');

            // 测试无效命令执行
            final invalidCommand = 'invalid_command_${random.nextInt(999999)}';
            final commandResult = await platformService.executeCommand(
              invalidCommand,
              [],
            );

            // 验证命令错误处理
            expect(
              commandResult.exitCode,
              isNot(equals(0)),
              reason: '无效命令应该返回非零退出码',
            );

            // 验证错误信息存在
            final hasErrorInfo =
                commandResult.stderr.toString().isNotEmpty ||
                commandResult.stdout.toString().contains('命令执行失败');
            expect(hasErrorInfo, isTrue, reason: '应该提供错误信息');

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Error Integration Test 8: Memory Pressure Error Handling** - 内存压力下的错误处理',
        (WidgetTester tester) async {
          for (int i = 0; i < 20; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            // 创建内存压力 - 处理大量数据
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            final controller = Get.find<JsonFormatterViewModel>();

            // 生成非常大的JSON数据
            final largeData = <String, dynamic>{};
            for (int j = 0; j < 25; j++) {
              largeData['field_$j'] = {
                'data': List.generate(100, (k) => '${faker.lorem.word()}_$k'),
                'timestamp': DateTime.now().millisecondsSinceEpoch,
                'metadata': {
                  'index': j,
                  'random': random.nextDouble(),
                  'text': faker.lorem.sentences(10).join(' '),
                },
              };
            }

            final largeJson = json.encode(largeData);

            final inputField = find.byType(TextField).first;
            await tester.enterText(inputField, largeJson);
            await tester.pumpAndSettle();

            final startTime = DateTime.now();
            await tester.tap(find.text('格式化'));
            await tester.pumpAndSettle();
            final endTime = DateTime.now();

            final duration = endTime.difference(startTime);

            // 验证在内存压力下的错误处理
            expect(
              duration.inSeconds,
              lessThan(15),
              reason: '即使在内存压力下也应该在合理时间内完成或失败',
            );

            // 验证应用状态
            expect(
              controller.isLoading.value,
              isFalse,
              reason: '操作完成后加载状态应该为false',
            );

            // 如果处理成功，验证数据完整性
            if (controller.errorMessage.value.isEmpty &&
                controller.outputText.value.isNotEmpty) {
              expect(
                () => json.decode(controller.outputText.value),
                returnsNormally,
                reason: '成功处理的大数据应该是有效JSON',
              );
            }

            // 如果处理失败，验证错误信息
            if (controller.errorMessage.value.isNotEmpty) {
              expect(
                controller.outputText.value.isEmpty,
                isTrue,
                reason: '失败时不应该有输出',
              );
            }

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Error Integration Test 9: Network Timeout Error Handling** - 网络超时错误应该正确处理',
        (WidgetTester tester) async {
          for (int i = 0; i < 20; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            final controller = Get.find<AdbManagerViewModel>();

            // 模拟网络超时场景 - 使用可能导致超时的操作
            controller.adbPath.value = '/usr/bin/timeout'; // 可能不存在或导致超时的路径
            await tester.pumpAndSettle();

            final startTime = DateTime.now();

            // 尝试刷新设备列表（可能超时）
            await tester.tap(find.text('刷新设备列表'));
            await tester.pumpAndSettle();

            final endTime = DateTime.now();
            final duration = endTime.difference(startTime);

            // 验证超时处理
            expect(duration.inSeconds, lessThan(30), reason: '操作应该在合理时间内完成或超时');

            // 验证错误状态
            expect(
              controller.isLoading.value,
              isFalse,
              reason: '超时后加载状态应该为false',
            );
            expect(controller.devices.isEmpty, isTrue, reason: '超时时设备列表应该为空');

            // 验证状态消息
            if (controller.statusMessage.value.isNotEmpty) {
              expect(
                controller.statusMessage.value.contains('失败') ||
                    controller.statusMessage.value.contains('错误') ||
                    controller.statusMessage.value.contains('超时'),
                isTrue,
                reason: '应该有适当的错误状态消息',
              );
            }

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Error Integration Test 10: Cascading Error Recovery** - 级联错误应该能够恢复',
        (WidgetTester tester) async {
          for (int i = 0; i < 20; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            // 创建级联错误场景
            // 1. JSON模块错误
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            final jsonController = Get.find<JsonFormatterViewModel>();
            final inputField = find.byType(TextField).first;
            await tester.enterText(inputField, '{"invalid": json}');
            await tester.pumpAndSettle();
            await tester.tap(find.text('格式化'));
            await tester.pumpAndSettle();

            expect(
              jsonController.errorMessage.value.isNotEmpty,
              isTrue,
              reason: 'JSON错误应该产生',
            );

            // 2. 切换到ADB模块并产生错误
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            final adbController = Get.find<AdbManagerViewModel>();
            final pathField = find.byType(TextField).first;
            await tester.enterText(pathField, '/invalid/adb/path');
            await tester.pumpAndSettle();
            await tester.tap(find.text('验证路径'));
            await tester.pumpAndSettle();

            expect(
              adbController.statusMessage.value.isNotEmpty,
              isTrue,
              reason: 'ADB错误应该产生',
            );

            // 3. 测试错误恢复
            // 返回JSON模块并修复错误
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            // 输入有效JSON
            await tester.enterText(inputField, '{"valid": "json"}');
            await tester.pumpAndSettle();
            await tester.tap(find.text('格式化'));
            await tester.pumpAndSettle();

            // 验证JSON模块恢复
            expect(
              jsonController.errorMessage.value.isEmpty,
              isTrue,
              reason: 'JSON错误应该能够恢复',
            );
            expect(
              jsonController.outputText.value.isNotEmpty,
              isTrue,
              reason: '恢复后应该有正确输出',
            );

            // 验证应用整体稳定性
            expect(find.text('欢迎使用程序员百宝箱'), findsNothing); // 当前在JSON页面
            expect(
              find.text('JSON格式化工具'),
              findsOneWidget,
              reason: '应用应该仍然正常工作',
            );

            Get.reset();
          }
        },
      );
    });
  });
}
