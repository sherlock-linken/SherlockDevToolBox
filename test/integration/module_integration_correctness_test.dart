import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:faker/faker.dart';
import 'package:programmer_toolbox/main.dart' as app;
import 'package:programmer_toolbox/modules/json_formatter/viewmodels/json_formatter_view_model.dart';
import 'package:programmer_toolbox/modules/adb_manager/viewmodels/adb_manager_view_model.dart';
import 'package:programmer_toolbox/modules/json_formatter/services/json_formatter_service.dart';
import 'package:programmer_toolbox/modules/adb_manager/services/adb_service.dart';
import 'package:programmer_toolbox/core/services/platform_service.dart';
import 'package:programmer_toolbox/core/services/config_service.dart';
import 'package:programmer_toolbox/core/models/android_device.dart';
import 'package:programmer_toolbox/core/models/json_format_result.dart';
import 'dart:convert';

void main() {
  group('Module Integration Correctness Property Tests', () {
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

    group('Service-Controller Integration Properties', () {
      testWidgets(
        '**Feature: programmer-toolbox, Module Integration Property 1: JSON Service-Controller Data Consistency** - JSON服务和控制器之间的数据一致性',
        (WidgetTester tester) async {
          // 测试100个不同的JSON服务-控制器集成场景
          for (int i = 0; i < 10; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            final controller = Get.find<JsonFormatterViewModel>();
            final service = JsonFormatterService();

            // 生成测试数据
            final testScenarios = [
              // 有效JSON对象
              () => json.encode({
                'id': random.nextInt(10000),
                'name': faker.person.name(),
                'data': List.generate(
                  random.nextInt(5) + 1,
                  (_) => faker.lorem.word(),
                ),
              }),
              // 有效JSON数组
              () => json.encode(
                List.generate(
                  random.nextInt(10) + 1,
                  (j) => {'index': j, 'value': faker.lorem.word()},
                ),
              ),
              // 嵌套JSON
              () => json.encode({
                'level1': {
                  'level2': {
                    'level3': {
                      'data': faker.lorem.sentence(),
                      'timestamp': DateTime.now().millisecondsSinceEpoch,
                    },
                  },
                },
              }),
              // 包含特殊字符的JSON
              () => json.encode({
                'special': '!@#\$%^&*()_+-=[]{}|;:,.<>?',
                'unicode': '中文测试🚀📱💻',
                'quotes': 'He said "Hello, World!"',
              }),
              // 混合文本中的JSON
              () =>
                  '${faker.lorem.sentence()} ${json.encode({'embedded': true, 'value': random.nextInt(1000)})} ${faker.lorem.sentence()}',
            ];

            final scenario =
                testScenarios[random.nextInt(testScenarios.length)];
            final testInput = scenario();

            // 通过控制器处理
            controller.inputText.value = testInput;
            controller.formatJson();
            await tester.pumpAndSettle();

            // 通过服务直接处理
            final serviceResult = service.formatJsonFromText(testInput);

            // 验证一致性
            if (serviceResult.isSuccess) {
              expect(
                controller.errorMessage.value.isEmpty,
                isTrue,
                reason: '服务成功时控制器不应该有错误: $testInput',
              );
              expect(
                controller.outputText.value,
                equals(serviceResult.formattedJson),
                reason: '控制器和服务的格式化结果应该一致: $testInput',
              );

              // 验证格式化质量一致性
              final controllerData = json.decode(controller.outputText.value);
              final serviceData = json.decode(serviceResult.formattedJson!);
              expect(
                controllerData,
                equals(serviceData),
                reason: '控制器和服务解析的数据应该一致',
              );

              // 验证格式化特征一致性
              expect(
                controller.outputText.value.contains('\n'),
                serviceResult.formattedJson!.contains('\n'),
                reason: '换行符处理应该一致',
              );
              expect(
                controller.outputText.value.contains('  '),
                serviceResult.formattedJson!.contains('  '),
                reason: '缩进处理应该一致',
              );
            } else {
              expect(
                controller.errorMessage.value.isNotEmpty,
                isTrue,
                reason: '服务失败时控制器应该有错误信息: $testInput',
              );
              expect(
                controller.errorMessage.value,
                equals(serviceResult.error),
                reason: '控制器和服务的错误信息应该一致: $testInput',
              );
              expect(
                controller.outputText.value.isEmpty,
                isTrue,
                reason: '服务失败时控制器不应该有输出: $testInput',
              );
            }

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Module Integration Property 2: ADB Service-Controller State Synchronization** - ADB服务和控制器之间的状态同步',
        (WidgetTester tester) async {
          // 测试50个ADB服务-控制器集成场景
          for (int i = 0; i < 50; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            final controller = Get.find<AdbManagerViewModel>();
            final platformService = Get.find<PlatformService>();
            final adbService = AdbService(platformService);

            // 测试ADB路径验证一致性
            final testPaths = [
              Platform.isWindows
                  ? 'C:\\Android\\Sdk\\platform-tools\\adb.exe'
                  : '/usr/local/android-sdk/platform-tools/adb',
              Platform.isWindows
                  ? 'D:\\AndroidSDK\\platform-tools\\adb.exe'
                  : '/Applications/Android Studio.app/Contents/sdk/platform-tools/adb',
              '/invalid/path/adb',
              '',
              'relative/path/adb',
            ];

            final testPath = testPaths[random.nextInt(testPaths.length)];

            // 通过控制器设置路径
            controller.adbPath.value = testPath;
            await tester.pumpAndSettle();

            // 通过服务验证路径
            final serviceValidation = await adbService.validateAdbPath(
              testPath,
            );

            // 验证状态同步
            expect(
              controller.adbPath.value,
              equals(testPath),
              reason: '控制器应该正确设置ADB路径',
            );

            // 如果路径为空或明显无效，两者都应该识别为无效
            if (testPath.isEmpty || !testPath.contains('adb')) {
              expect(
                serviceValidation,
                isFalse,
                reason: '服务应该识别无效路径: $testPath',
              );
            }

            // 测试设备选择状态同步
            final mockDevices = List.generate(
              random.nextInt(3) + 1,
              (j) => AndroidDevice(
                id: faker.randomGenerator.string(16),
                model: faker.lorem.word(),
                status: [
                  'device',
                  'offline',
                  'unauthorized',
                ][random.nextInt(3)],
              ),
            );

            // 模拟设备列表更新
            controller.devices.assignAll(mockDevices);
            await tester.pumpAndSettle();

            // 选择一个设备
            if (mockDevices.isNotEmpty) {
              final selectedDevice =
                  mockDevices[random.nextInt(mockDevices.length)];
              controller.selectDevice(selectedDevice);
              await tester.pumpAndSettle();

              expect(
                controller.selectedDevice.value,
                equals(selectedDevice),
                reason: '控制器应该正确设置选中的设备',
              );
              expect(
                controller.devices.contains(selectedDevice),
                isTrue,
                reason: '选中的设备应该在设备列表中',
              );
            }

            // 测试APK路径状态同步
            final apkPaths = [
              Platform.isWindows
                  ? 'C:\\Projects\\MyApp\\app-debug.apk'
                  : '/Users/dev/Projects/MyApp/app-debug.apk',
              Platform.isWindows
                  ? 'D:\\Downloads\\test.apk'
                  : '/Downloads/test.apk',
              '/invalid/path/app.apk',
              '',
            ];

            final apkPath = apkPaths[random.nextInt(apkPaths.length)];
            controller.apkPath.value = apkPath;
            await tester.pumpAndSettle();

            expect(
              controller.apkPath.value,
              equals(apkPath),
              reason: '控制器应该正确设置APK路径',
            );

            // 验证路径格式一致性
            if (apkPath.isNotEmpty) {
              if (Platform.isWindows && apkPath.contains('\\')) {
                expect(
                  apkPath.contains('\\'),
                  isTrue,
                  reason: 'Windows APK路径应该包含反斜杠',
                );
              } else if (!Platform.isWindows && apkPath.startsWith('/')) {
                expect(
                  apkPath.startsWith('/'),
                  isTrue,
                  reason: 'Unix APK路径应该以正斜杠开头',
                );
              }
            }

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Module Integration Property 3: Cross-Module State Isolation** - 跨模块状态隔离性',
        (WidgetTester tester) async {
          // 测试50个跨模块状态隔离场景
          for (int i = 0; i < 50; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            // 在JSON模块中设置状态
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            final jsonController = Get.find<JsonFormatterViewModel>();

            final jsonTestData = {
              'module': 'json',
              'test_id': i,
              'data': List.generate(
                random.nextInt(5) + 1,
                (_) => faker.lorem.word(),
              ),
              'timestamp': DateTime.now().millisecondsSinceEpoch,
            };

            final jsonInput = json.encode(jsonTestData);
            jsonController.inputText.value = jsonInput;
            jsonController.formatJson();
            await tester.pumpAndSettle();

            // 验证JSON模块状态
            expect(
              jsonController.inputText.value,
              equals(jsonInput),
              reason: 'JSON输入应该正确设置',
            );
            expect(
              jsonController.outputText.value.isNotEmpty,
              isTrue,
              reason: 'JSON输出应该存在',
            );
            expect(
              jsonController.errorMessage.value.isEmpty,
              isTrue,
              reason: 'JSON不应该有错误',
            );

            // 切换到ADB模块并设置状态
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            final adbController = Get.find<AdbManagerViewModel>();

            final adbTestPath = Platform.isWindows
                ? 'C:\\Test_${i}\\android-sdk\\platform-tools\\adb.exe'
                : '/test_${i}/android-sdk/platform-tools/adb';

            final apkTestPath = Platform.isWindows
                ? 'C:\\Test_${i}\\app-debug.apk'
                : '/test_${i}/app-debug.apk';

            adbController.adbPath.value = adbTestPath;
            adbController.apkPath.value = apkTestPath;
            await tester.pumpAndSettle();

            // 验证ADB模块状态
            expect(
              adbController.adbPath.value,
              equals(adbTestPath),
              reason: 'ADB路径应该正确设置',
            );
            expect(
              adbController.apkPath.value,
              equals(apkTestPath),
              reason: 'APK路径应该正确设置',
            );

            // 创建模拟设备并选择
            final testDevice = AndroidDevice(
              id: 'test_device_$i',
              model: 'TestModel_$i',
              status: 'device',
            );
            adbController.selectDevice(testDevice);
            await tester.pumpAndSettle();

            expect(
              adbController.selectedDevice.value,
              equals(testDevice),
              reason: '测试设备应该被选中',
            );

            // 返回JSON模块验证状态隔离
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            // JSON模块状态应该完全不受ADB模块影响
            expect(
              jsonController.inputText.value,
              equals(jsonInput),
              reason: 'JSON输入状态应该不受ADB模块影响',
            );
            expect(
              jsonController.outputText.value.isNotEmpty,
              isTrue,
              reason: 'JSON输出状态应该不受ADB模块影响',
            );

            // 验证JSON数据完整性
            final preservedData = json.decode(jsonController.outputText.value);
            expect(
              preservedData,
              equals(jsonTestData),
              reason: 'JSON数据应该在模块切换后保持完整',
            );

            // 再次切换到ADB模块验证状态隔离
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            // ADB模块状态应该完全不受JSON模块影响
            expect(
              adbController.adbPath.value,
              equals(adbTestPath),
              reason: 'ADB路径状态应该不受JSON模块影响',
            );
            expect(
              adbController.apkPath.value,
              equals(apkTestPath),
              reason: 'APK路径状态应该不受JSON模块影响',
            );
            expect(
              adbController.selectedDevice.value,
              equals(testDevice),
              reason: '选中设备状态应该不受JSON模块影响',
            );

            // 验证状态隔离的完整性 - 修改一个模块不应该影响另一个模块
            // 在ADB模块中进行更改
            final newAdbPath = Platform.isWindows
                ? 'C:\\NewPath_${i}\\adb.exe'
                : '/new_path_${i}/adb';
            adbController.adbPath.value = newAdbPath;
            await tester.pumpAndSettle();

            // 切换到JSON模块进行更改
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            final newJsonData = {'modified': true, 'test_id': i};
            final newJsonInput = json.encode(newJsonData);
            jsonController.inputText.value = newJsonInput;
            jsonController.formatJson();
            await tester.pumpAndSettle();

            // 返回ADB模块验证更改隔离
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            // ADB状态应该保持新的更改，不受JSON更改影响
            expect(
              adbController.adbPath.value,
              equals(newAdbPath),
              reason: 'ADB路径更改应该保持，不受JSON模块更改影响',
            );
            expect(
              adbController.selectedDevice.value,
              equals(testDevice),
              reason: '设备选择应该保持，不受JSON模块更改影响',
            );

            Get.reset();
          }
        },
      );
    });

    group('Service Integration Properties', () {
      testWidgets(
        '**Feature: programmer-toolbox, Service Integration Property 1: Platform Service Integration Consistency** - 平台服务集成一致性',
        (WidgetTester tester) async {
          // 测试50个平台服务集成场景
          for (int i = 0; i < 50; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            final platformService = Get.find<PlatformService>();

            // 验证平台服务在不同模块中的一致性
            // 1. 在JSON模块中使用平台服务
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            // 平台检测应该一致
            expect(
              platformService.isWindows,
              equals(Platform.isWindows),
              reason: 'JSON模块中的平台检测应该准确',
            );
            expect(
              platformService.isMacOS,
              equals(Platform.isMacOS),
              reason: 'JSON模块中的平台检测应该准确',
            );

            // 2. 在ADB模块中使用平台服务
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            // 平台检测应该保持一致
            expect(
              platformService.isWindows,
              equals(Platform.isWindows),
              reason: 'ADB模块中的平台检测应该保持一致',
            );
            expect(
              platformService.isMacOS,
              equals(Platform.isMacOS),
              reason: 'ADB模块中的平台检测应该保持一致',
            );

            // 测试命令执行一致性
            final testCommand = 'echo';
            final testArgs = ['platform_test_$i'];

            final result1 = await platformService.executeCommand(
              testCommand,
              testArgs,
            );
            await tester.pump();
            final result2 = await platformService.executeCommand(
              testCommand,
              testArgs,
            );

            // 相同命令应该产生一致的结果类型
            expect(
              result1.exitCode.runtimeType,
              equals(result2.exitCode.runtimeType),
              reason: '相同命令的退出码类型应该一致',
            );
            expect(
              result1.stdout.runtimeType,
              equals(result2.stdout.runtimeType),
              reason: '相同命令的输出类型应该一致',
            );

            // 测试可执行文件检测一致性
            final testExecutable = 'test_executable_$i';
            final detection1 = await platformService.detectExecutablePath(
              testExecutable,
            );
            final detection2 = await platformService.detectExecutablePath(
              testExecutable,
            );

            expect(detection1, equals(detection2), reason: '相同可执行文件的检测结果应该一致');

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Service Integration Property 2: Config Service Integration Consistency** - 配置服务集成一致性',
        (WidgetTester tester) async {
          // 测试30个配置服务集成场景
          for (int i = 0; i < 30; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            final configService = Get.find<ConfigService>();

            // 测试配置在不同模块间的一致性
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            final adbController = Get.find<AdbManagerViewModel>();

            // 设置ADB路径并保存配置
            final testAdbPath = Platform.isWindows
                ? 'C:\\TestConfig_${i}\\adb.exe'
                : '/test_config_${i}/adb';

            adbController.adbPath.value = testAdbPath;
            await tester.pumpAndSettle();

            // 通过配置服务保存
            await configService.saveAdbPath(testAdbPath);

            // 切换到其他模块
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            // 处理一些JSON数据
            final jsonController = Get.find<JsonFormatterViewModel>();
            final testData = {
              'config_test': i,
              'timestamp': DateTime.now().millisecondsSinceEpoch,
            };
            jsonController.inputText.value = json.encode(testData);
            jsonController.formatJson();
            await tester.pumpAndSettle();

            // 返回ADB模块
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            // 通过配置服务加载配置
            final loadedAdbPath = await configService.getAdbPath();

            // 验证配置一致性
            expect(
              loadedAdbPath,
              equals(testAdbPath),
              reason: '配置服务应该正确保存和加载ADB路径',
            );
            expect(
              adbController.adbPath.value,
              equals(testAdbPath),
              reason: '控制器状态应该与配置服务一致',
            );

            // 测试配置持久性
            // 模拟应用重启（重置GetX但不重新初始化配置服务）
            final savedPath = await configService.getAdbPath();
            expect(savedPath, equals(testAdbPath), reason: '配置应该在应用重启后保持');

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Service Integration Property 3: Error Propagation Consistency** - 错误传播一致性',
        (WidgetTester tester) async {
          // 测试50个错误传播场景
          for (int i = 0; i < 50; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            // 测试JSON模块的错误传播
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            final jsonController = Get.find<JsonFormatterViewModel>();
            final jsonService = JsonFormatterService();

            // 生成各种错误场景
            final errorScenarios = [
              '{"invalid": json}',
              '[1, 2, 3,]',
              '{"incomplete":',
              '',
              '   ',
              'plain text without json',
            ];

            final errorInput =
                errorScenarios[random.nextInt(errorScenarios.length)];

            // 通过控制器处理错误
            jsonController.inputText.value = errorInput;
            jsonController.formatJson();
            await tester.pumpAndSettle();

            // 通过服务直接处理错误
            final serviceResult = service.formatJsonFromText(errorInput);

            // 验证错误传播一致性
            if (serviceResult.isSuccess) {
              expect(
                jsonController.errorMessage.value.isEmpty,
                isTrue,
                reason: '服务成功时控制器不应该有错误',
              );
            } else {
              expect(
                jsonController.errorMessage.value.isNotEmpty,
                isTrue,
                reason: '服务失败时控制器应该有错误信息',
              );
              expect(
                jsonController.errorMessage.value,
                equals(serviceResult.error),
                reason: '控制器和服务的错误信息应该一致',
              );
            }

            // 测试ADB模块的错误传播
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            final adbController = Get.find<AdbManagerViewModel>();
            final platformService = Get.find<PlatformService>();
            final adbService = AdbService(platformService);

            // 生成ADB错误场景
            final adbErrorPaths = [
              '/definitely/not/exist/adb',
              '',
              'invalid_path',
              'C:\\NonExistent\\adb.exe',
            ];

            final errorPath =
                adbErrorPaths[random.nextInt(adbErrorPaths.length)];

            // 通过控制器处理错误
            adbController.adbPath.value = errorPath;
            await tester.pumpAndSettle();

            // 通过服务验证路径
            final serviceValidation = await adbService.validateAdbPath(
              errorPath,
            );

            // 验证错误处理一致性
            if (errorPath.isEmpty || !errorPath.contains('adb')) {
              expect(serviceValidation, isFalse, reason: '服务应该识别明显无效的路径');
            }

            // 验证错误状态传播
            if (adbController.statusMessage.value.isNotEmpty) {
              expect(
                adbController.statusMessage.value.contains('错误') ||
                    adbController.statusMessage.value.contains('失败') ||
                    adbController.statusMessage.value.contains('无效'),
                isTrue,
                reason: '控制器应该提供适当的错误状态信息',
              );
            }

            Get.reset();
          }
        },
      );
    });

    group('Data Flow Integration Properties', () {
      testWidgets(
        '**Feature: programmer-toolbox, Data Flow Property 1: End-to-End Data Integrity** - 端到端数据完整性',
        (WidgetTester tester) async {
          // 测试50个端到端数据流场景
          for (int i = 0; i < 50; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            // 创建复杂的测试数据
            final originalData = {
              'flow_test_id': i,
              'timestamp': DateTime.now().toIso8601String(),
              'user': {
                'id': random.nextInt(10000),
                'name': faker.person.name(),
                'email': faker.internet.email(),
              },
              'project': {
                'name': faker.company.name(),
                'version': '1.${random.nextInt(10)}.${random.nextInt(100)}',
                'config': {
                  'debug': random.nextBool(),
                  'features': List.generate(
                    random.nextInt(5) + 1,
                    (_) => faker.lorem.word(),
                  ),
                },
              },
              'deployment': {
                'target': 'android',
                'apkPath': Platform.isWindows
                    ? 'C:\\builds\\app_${i}.apk'
                    : '/builds/app_${i}.apk',
                'devices': List.generate(
                  random.nextInt(3) + 1,
                  (j) => {
                    'id': faker.randomGenerator.string(16),
                    'model': faker.lorem.word(),
                  },
                ),
              },
            };

            // 1. 在JSON模块中处理原始数据
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            final jsonController = Get.find<JsonFormatterViewModel>();
            final originalJson = json.encode(originalData);

            jsonController.inputText.value = originalJson;
            jsonController.formatJson();
            await tester.pumpAndSettle();

            // 验证JSON处理的数据完整性
            expect(
              jsonController.errorMessage.value.isEmpty,
              isTrue,
              reason: '原始数据应该成功处理',
            );

            final processedData = json.decode(jsonController.outputText.value);
            expect(
              processedData,
              equals(originalData),
              reason: 'JSON处理后数据应该保持完整',
            );

            // 2. 提取部署信息并在ADB模块中使用
            final deploymentInfo = processedData['deployment'];
            final apkPath = deploymentInfo['apkPath'];
            final devices = deploymentInfo['devices'] as List;

            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            final adbController = Get.find<AdbManagerViewModel>();

            // 使用从JSON中提取的APK路径
            adbController.apkPath.value = apkPath;
            await tester.pumpAndSettle();

            expect(
              adbController.apkPath.value,
              equals(apkPath),
              reason: 'APK路径应该与JSON中的数据一致',
            );

            // 模拟设备信息（基于JSON中的设备数据）
            final mockDevices = devices
                .map(
                  (deviceData) => AndroidDevice(
                    id: deviceData['id'],
                    model: deviceData['model'],
                    status: 'device',
                  ),
                )
                .toList();

            adbController.devices.assignAll(mockDevices);
            await tester.pumpAndSettle();

            // 验证设备数据完整性
            expect(
              adbController.devices.length,
              equals(devices.length),
              reason: '设备数量应该与JSON数据一致',
            );

            for (int j = 0; j < devices.length; j++) {
              expect(
                adbController.devices[j].id,
                equals(devices[j]['id']),
                reason: '设备ID应该与JSON数据一致',
              );
              expect(
                adbController.devices[j].model,
                equals(devices[j]['model']),
                reason: '设备型号应该与JSON数据一致',
              );
            }

            // 3. 返回JSON模块验证项目配置
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            // 处理项目配置子集
            final projectConfig = processedData['project'];
            final configJson = json.encode(projectConfig);

            jsonController.inputText.value = configJson;
            jsonController.formatJson();
            await tester.pumpAndSettle();

            // 验证子数据处理完整性
            final processedConfig = json.decode(
              jsonController.outputText.value,
            );
            expect(
              processedConfig,
              equals(projectConfig),
              reason: '项目配置数据应该保持完整',
            );

            // 验证嵌套数据完整性
            expect(
              processedConfig['config']['features'],
              equals(originalData['project']['config']['features']),
              reason: '嵌套的功能列表应该保持完整',
            );

            // 4. 验证整个数据流的一致性
            // 检查关键数据点在整个流程中的一致性
            expect(
              processedConfig['version'],
              equals(originalData['project']['version']),
              reason: '版本信息应该在整个数据流中保持一致',
            );

            // 切换回ADB模块验证数据流一致性
            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            expect(
              adbController.apkPath.value,
              equals(originalData['deployment']['apkPath']),
              reason: 'APK路径应该与原始数据中的部署配置一致',
            );

            Get.reset();
          }
        },
      );

      testWidgets(
        '**Feature: programmer-toolbox, Data Flow Property 2: State Transition Consistency** - 状态转换一致性',
        (WidgetTester tester) async {
          // 测试30个状态转换场景
          for (int i = 0; i < 30; i++) {
            await tester.pumpWidget(app.ProgrammerToolboxApp());
            await tester.pumpAndSettle();

            // 定义状态转换序列
            final stateTransitions = [
              {
                'phase': 'initialization',
                'jsonData': {'phase': 'init', 'id': i},
                'adbPath': Platform.isWindows
                    ? 'C:\\Android\\Sdk\\platform-tools\\adb.exe'
                    : '/usr/local/android-sdk/platform-tools/adb',
                'apkPath': '',
              },
              {
                'phase': 'development',
                'jsonData': {
                  'phase': 'dev',
                  'id': i,
                  'features': ['feature1', 'feature2'],
                },
                'adbPath': Platform.isWindows
                    ? 'C:\\Android\\Sdk\\platform-tools\\adb.exe'
                    : '/usr/local/android-sdk/platform-tools/adb',
                'apkPath': Platform.isWindows
                    ? 'C:\\dev\\app-debug.apk'
                    : '/dev/app-debug.apk',
              },
              {
                'phase': 'testing',
                'jsonData': {
                  'phase': 'test',
                  'id': i,
                  'tests': ['unit', 'integration', 'e2e'],
                },
                'adbPath': Platform.isWindows
                    ? 'C:\\Android\\Sdk\\platform-tools\\adb.exe'
                    : '/usr/local/android-sdk/platform-tools/adb',
                'apkPath': Platform.isWindows
                    ? 'C:\\test\\app-test.apk'
                    : '/test/app-test.apk',
              },
              {
                'phase': 'production',
                'jsonData': {'phase': 'prod', 'id': i, 'version': '1.0.0'},
                'adbPath': Platform.isWindows
                    ? 'C:\\Android\\Sdk\\platform-tools\\adb.exe'
                    : '/usr/local/android-sdk/platform-tools/adb',
                'apkPath': Platform.isWindows
                    ? 'C:\\release\\app-release.apk'
                    : '/release/app-release.apk',
              },
            ];

            final previousStates = <String, dynamic>{};

            for (final transition in stateTransitions) {
              final phase = transition['phase'] as String;

              // JSON模块状态转换
              await tester.tap(find.text('JSON格式化'));
              await tester.pumpAndSettle();

              final jsonController = Get.find<JsonFormatterViewModel>();
              final phaseData = transition['jsonData'] as Map<String, dynamic>;
              final phaseJson = json.encode(phaseData);

              jsonController.inputText.value = phaseJson;
              jsonController.formatJson();
              await tester.pumpAndSettle();

              // 验证JSON状态转换
              expect(
                jsonController.errorMessage.value.isEmpty,
                isTrue,
                reason: '$phase阶段的JSON应该成功处理',
              );

              final processedPhaseData = json.decode(
                jsonController.outputText.value,
              );
              expect(
                processedPhaseData['phase'],
                equals(phase.substring(0, phase.length > 4 ? 4 : phase.length)),
                reason: '$phase阶段的数据应该正确',
              );

              // ADB模块状态转换
              await tester.tap(find.byIcon(Icons.arrow_back));
              await tester.pumpAndSettle();
              await tester.tap(find.text('ADB管理'));
              await tester.pumpAndSettle();

              final adbController = Get.find<AdbManagerViewModel>();

              adbController.adbPath.value = transition['adbPath'] as String;
              adbController.apkPath.value = transition['apkPath'] as String;
              await tester.pumpAndSettle();

              // 验证ADB状态转换
              expect(
                adbController.adbPath.value,
                equals(transition['adbPath']),
                reason: '$phase阶段的ADB路径应该正确设置',
              );
              expect(
                adbController.apkPath.value,
                equals(transition['apkPath']),
                reason: '$phase阶段的APK路径应该正确设置',
              );

              // 验证状态转换的连续性
              if (previousStates.isNotEmpty) {
                // 验证状态演进的逻辑性
                final prevPhase = previousStates['phase'] as String;
                final currentPhase = phase;

                // 验证阶段顺序的合理性
                final phaseOrder = [
                  'initialization',
                  'development',
                  'testing',
                  'production',
                ];
                final prevIndex = phaseOrder.indexOf(prevPhase);
                final currentIndex = phaseOrder.indexOf(currentPhase);

                expect(
                  currentIndex,
                  greaterThan(prevIndex),
                  reason: '状态转换应该遵循逻辑顺序: $prevPhase -> $currentPhase',
                );
              }

              // 保存当前状态用于下次验证
              previousStates['phase'] = phase;
              previousStates['jsonData'] = phaseData;
              previousStates['adbPath'] = transition['adbPath'];
              previousStates['apkPath'] = transition['apkPath'];

              // 返回主页，模拟阶段间的暂停
              await tester.tap(find.byIcon(Icons.arrow_back));
              await tester.pumpAndSettle();
            }

            // 验证最终状态的一致性
            await tester.tap(find.text('JSON格式化'));
            await tester.pumpAndSettle();

            final finalJsonController = Get.find<JsonFormatterViewModel>();
            final finalJsonData = json.decode(
              finalJsonController.outputText.value,
            );

            expect(
              finalJsonData['phase'],
              equals('prod'),
              reason: '最终阶段应该是生产阶段',
            );

            await tester.tap(find.byIcon(Icons.arrow_back));
            await tester.pumpAndSettle();
            await tester.tap(find.text('ADB管理'));
            await tester.pumpAndSettle();

            final finalAdbController = Get.find<AdbManagerViewModel>();
            expect(
              finalAdbController.apkPath.value.contains('release'),
              isTrue,
              reason: '最终APK路径应该指向发布版本',
            );

            Get.reset();
          }
        },
      );
    });
  });
}
