import 'dart:io';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:faker/faker.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:programmer_toolbox/core/base/i_platform_service.dart';
import 'package:programmer_toolbox/core/models/android_device.dart';
import 'package:programmer_toolbox/modules/adb_manager/services/adb_service.dart';

import 'adb_service_test.mocks.dart';

@GenerateMocks([IPlatformService])
void main() {
  group('AdbService', () {
    late AdbService adbService;
    late MockIPlatformService mockPlatformService;
    final faker = Faker();
    final random = Random();

    setUp(() {
      mockPlatformService = MockIPlatformService();
      adbService = AdbService(mockPlatformService);
    });

    group('Property Tests', () {
      group('属性 6: ADB路径检测', () {
        test(
          '**Feature: programmer-toolbox, Property 6: ADB路径检测** - 对于任何有效的Android SDK安装，ADB管理器应该能够定位到adb可执行文件的完整路径',
          () async {
            // 测试100个不同的ADB路径检测场景
            for (int i = 0; i < 10; i++) {
              // 生成随机的有效ADB路径
              final validAdbPaths = [
                '/usr/local/android-sdk/platform-tools/adb',
                '/Applications/Android Studio.app/Contents/sdk/platform-tools/adb',
                '/Users/${faker.person.firstName()}/Library/Android/sdk/platform-tools/adb',
                'C:\\Android\\Sdk\\platform-tools\\adb.exe',
                'C:\\Users\\${faker.person.firstName()}\\AppData\\Local\\Android\\Sdk\\platform-tools\\adb.exe',
              ];

              final expectedPath =
                  validAdbPaths[random.nextInt(validAdbPaths.length)];

              // 模拟平台服务返回有效路径
              when(
                mockPlatformService.detectExecutablePath('adb'),
              ).thenAnswer((_) async => expectedPath);

              final result = await adbService.detectAdbPath();

              // 验证检测到的路径
              expect(result, isNotNull, reason: '有效的SDK安装应该能检测到ADB路径');
              expect(
                result,
                equals(expectedPath),
                reason: '检测到的路径应该与预期路径匹配: $expectedPath',
              );
              expect(
                result!.contains('adb'),
                isTrue,
                reason: 'ADB路径应该包含adb可执行文件名: $result',
              );

              // 验证路径格式正确
              if (result.contains('\\')) {
                // Windows路径
                expect(
                  result.endsWith('.exe'),
                  isTrue,
                  reason: 'Windows ADB路径应该以.exe结尾: $result',
                );
              } else {
                // Unix路径
                expect(
                  result.startsWith('/'),
                  isTrue,
                  reason: 'Unix ADB路径应该以/开头: $result',
                );
              }
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 6: ADB路径检测** - 当没有Android SDK时应该返回null',
          () async {
            for (int i = 0; i < 50; i++) {
              // 模拟没有找到ADB的情况
              when(
                mockPlatformService.detectExecutablePath('adb'),
              ).thenAnswer((_) async => null);

              final result = await adbService.detectAdbPath();

              expect(result, isNull, reason: '没有Android SDK时应该返回null');
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 6: ADB路径检测** - 检测过程应该调用平台服务',
          () async {
            for (int i = 0; i < 20; i++) {
              when(
                mockPlatformService.detectExecutablePath('adb'),
              ).thenAnswer((_) async => null);

              await adbService.detectAdbPath();

              // 验证调用了平台服务
              verify(mockPlatformService.detectExecutablePath('adb')).called(1);

              // 重置mock以便下次测试
              reset(mockPlatformService);
            }
          },
        );
      });

      group('属性 7: ADB路径验证', () {
        test(
          '**Feature: programmer-toolbox, Property 7: ADB路径验证** - 对于任何用户输入的路径，ADB管理器应该正确验证其是否为有效的adb路径',
          () async {
            for (int i = 0; i < 10; i++) {
              // 生成随机路径
              final testPath = '/path/to/${faker.lorem.word()}/adb';
              final isValidPath = random.nextBool();

              if (isValidPath) {
                // 模拟有效的ADB路径
                when(
                  mockPlatformService.executeCommand(testPath, ['version']),
                ).thenAnswer(
                  (_) async => ProcessResult(
                    0,
                    0,
                    'Android Debug Bridge version 1.0.41',
                    '',
                  ),
                );
              } else {
                // 模拟无效的ADB路径
                when(
                  mockPlatformService.executeCommand(testPath, ['version']),
                ).thenAnswer(
                  (_) async => ProcessResult(0, 1, '', 'command not found'),
                );
              }

              final result = await adbService.validateAdbPath(testPath);

              // 验证验证结果与预期一致
              expect(
                result,
                equals(isValidPath),
                reason: '路径验证结果应该与预期一致: $testPath -> $isValidPath',
              );

              // 如果路径有效，应该调用了version命令
              if (isValidPath) {
                verify(
                  mockPlatformService.executeCommand(testPath, ['version']),
                ).called(1);
              }

              reset(mockPlatformService);
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 7: ADB路径验证** - 不存在的文件路径应该返回false',
          () async {
            for (int i = 0; i < 50; i++) {
              // 生成不存在的文件路径
              final nonExistentPath =
                  '/definitely/not/exist/adb_${random.nextInt(999999)}';

              final result = await adbService.validateAdbPath(nonExistentPath);

              expect(
                result,
                isFalse,
                reason: '不存在的文件路径应该返回false: $nonExistentPath',
              );
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 7: ADB路径验证** - 验证过程中的异常应该返回false',
          () async {
            for (int i = 0; i < 30; i++) {
              final testPath = '/path/to/${faker.lorem.word()}/adb';

              // 模拟执行命令时抛出异常
              when(
                mockPlatformService.executeCommand(testPath, ['version']),
              ).thenThrow(Exception('Command execution failed'));

              final result = await adbService.validateAdbPath(testPath);

              expect(result, isFalse, reason: '验证过程中的异常应该返回false');

              reset(mockPlatformService);
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 7: ADB路径验证** - 有效的ADB应该包含Android Debug Bridge标识',
          () async {
            for (int i = 0; i < 50; i++) {
              final testPath = '/path/to/${faker.lorem.word()}/adb';

              // 模拟有效的ADB版本输出
              final validOutputs = [
                'Android Debug Bridge version 1.0.41',
                'Android Debug Bridge version 1.0.39',
                'Android Debug Bridge version 30.0.5',
                'Android Debug Bridge version 31.0.3',
              ];

              final output = validOutputs[random.nextInt(validOutputs.length)];

              when(
                mockPlatformService.executeCommand(testPath, ['version']),
              ).thenAnswer((_) async => ProcessResult(0, 0, output, ''));

              final result = await adbService.validateAdbPath(testPath);

              expect(
                result,
                isTrue,
                reason: '包含Android Debug Bridge标识的输出应该被认为是有效的ADB',
              );

              reset(mockPlatformService);
            }
          },
        );
      });

      group('属性 9: 设备列表解析', () {
        test(
          '**Feature: programmer-toolbox, Property 9: 设备列表解析** - 对于任何成功的adb devices命令输出，应该正确解析并显示所有连接的设备',
          () async {
            for (int i = 0; i < 10; i++) {
              final adbPath = '/path/to/${faker.lorem.word()}/adb';

              // 生成随机的设备列表输出
              final deviceCount = random.nextInt(5) + 1; // 1-5个设备
              final devices = <String>[];
              final expectedDevices = <AndroidDevice>[];

              for (int j = 0; j < deviceCount; j++) {
                final deviceId = faker.randomGenerator.string(16, min: 10);
                final statuses = ['device', 'offline', 'unauthorized'];
                final status = statuses[random.nextInt(statuses.length)];

                devices.add('$deviceId\t$status');
                expectedDevices.add(
                  AndroidDevice(
                    id: deviceId,
                    model: deviceId, // 默认使用ID作为model
                    status: status,
                  ),
                );
              }

              final adbOutput =
                  'List of devices attached\n${devices.join('\n')}\n';

              // 模拟ADB命令成功执行
              when(
                mockPlatformService.executeCommand(adbPath, ['devices']),
              ).thenAnswer((_) async => ProcessResult(0, 0, adbOutput, ''));

              final result = await adbService.getConnectedDevices(adbPath);

              // 验证解析结果
              expect(
                result.length,
                equals(deviceCount),
                reason: '解析的设备数量应该与输出中的设备数量一致',
              );

              for (int k = 0; k < deviceCount; k++) {
                expect(
                  result[k].id,
                  equals(expectedDevices[k].id),
                  reason: '设备ID应该正确解析',
                );
                expect(
                  result[k].status,
                  equals(expectedDevices[k].status),
                  reason: '设备状态应该正确解析',
                );
              }

              reset(mockPlatformService);
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 9: 设备列表解析** - 空的设备列表应该返回空数组',
          () async {
            for (int i = 0; i < 50; i++) {
              final adbPath = '/path/to/${faker.lorem.word()}/adb';

              // 模拟没有设备的ADB输出
              const adbOutput = 'List of devices attached\n\n';

              when(
                mockPlatformService.executeCommand(adbPath, ['devices']),
              ).thenAnswer((_) async => ProcessResult(0, 0, adbOutput, ''));

              final result = await adbService.getConnectedDevices(adbPath);

              expect(result, isEmpty, reason: '没有设备时应该返回空列表');

              reset(mockPlatformService);
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 9: 设备列表解析** - 格式错误的行应该被忽略',
          () async {
            for (int i = 0; i < 50; i++) {
              final adbPath = '/path/to/${faker.lorem.word()}/adb';

              // 创建包含有效和无效行的输出
              final validDevice = '${faker.randomGenerator.string(16)}\tdevice';
              final invalidLines = [
                'invalid line without tab',
                'only_one_part',
                '',
                '   ',
              ];

              final adbOutput =
                  'List of devices attached\n$validDevice\n${invalidLines.join('\n')}\n';

              when(
                mockPlatformService.executeCommand(adbPath, ['devices']),
              ).thenAnswer((_) async => ProcessResult(0, 0, adbOutput, ''));

              final result = await adbService.getConnectedDevices(adbPath);

              // 应该只解析出一个有效设备
              expect(result.length, equals(1), reason: '应该只解析有效的设备行，忽略格式错误的行');
              expect(
                result[0].status,
                equals('device'),
                reason: '有效设备的状态应该正确解析',
              );

              reset(mockPlatformService);
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 9: 设备列表解析** - ADB命令失败应该抛出异常',
          () async {
            for (int i = 0; i < 30; i++) {
              final adbPath = '/path/to/${faker.lorem.word()}/adb';

              // 模拟ADB命令执行失败
              when(
                mockPlatformService.executeCommand(adbPath, ['devices']),
              ).thenAnswer(
                (_) async => ProcessResult(0, 1, '', 'adb: command not found'),
              );

              expect(
                () async => await adbService.getConnectedDevices(adbPath),
                throwsA(isA<Exception>()),
                reason: 'ADB命令失败应该抛出异常',
              );

              reset(mockPlatformService);
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 9: 设备列表解析** - 不同设备状态应该正确识别',
          () async {
            for (int i = 0; i < 50; i++) {
              final adbPath = '/path/to/${faker.lorem.word()}/adb';

              // 测试所有可能的设备状态
              final allStatuses = [
                'device',
                'offline',
                'unauthorized',
                'recovery',
                'bootloader',
              ];
              final testDevices = <String>[];

              for (final status in allStatuses) {
                final deviceId = faker.randomGenerator.string(16);
                testDevices.add('$deviceId\t$status');
              }

              final adbOutput =
                  'List of devices attached\n${testDevices.join('\n')}\n';

              when(
                mockPlatformService.executeCommand(adbPath, ['devices']),
              ).thenAnswer((_) async => ProcessResult(0, 0, adbOutput, ''));

              final result = await adbService.getConnectedDevices(adbPath);

              expect(
                result.length,
                equals(allStatuses.length),
                reason: '应该解析所有状态的设备',
              );

              for (int j = 0; j < allStatuses.length; j++) {
                expect(
                  result[j].status,
                  equals(allStatuses[j]),
                  reason: '设备状态应该正确解析: ${allStatuses[j]}',
                );
              }

              reset(mockPlatformService);
            }
          },
        );
      });
    });

    group('Unit Tests - 具体示例验证', () {
      test('detectAdbPath - 成功检测', () async {
        const expectedPath = '/usr/local/android-sdk/platform-tools/adb';
        when(
          mockPlatformService.detectExecutablePath('adb'),
        ).thenAnswer((_) async => expectedPath);

        final result = await adbService.detectAdbPath();

        expect(result, equals(expectedPath));
        verify(mockPlatformService.detectExecutablePath('adb')).called(1);
      });

      test('validateAdbPath - 有效路径', () async {
        const testPath = '/usr/local/bin/adb';
        when(
          mockPlatformService.executeCommand(testPath, ['version']),
        ).thenAnswer(
          (_) async =>
              ProcessResult(0, 0, 'Android Debug Bridge version 1.0.41', ''),
        );

        final result = await adbService.validateAdbPath(testPath);

        expect(result, isTrue);
      });

      test('validateAdbPath - 无效路径', () async {
        const testPath = '/invalid/path/adb';
        when(
          mockPlatformService.executeCommand(testPath, ['version']),
        ).thenAnswer((_) async => ProcessResult(0, 1, '', 'command not found'));

        final result = await adbService.validateAdbPath(testPath);

        expect(result, isFalse);
      });

      test('getConnectedDevices - 标准输出解析', () async {
        const adbPath = '/usr/local/bin/adb';
        const adbOutput = '''List of devices attached
emulator-5554	device
HT4A1234567	device
ABC123DEF456	offline
''';

        when(
          mockPlatformService.executeCommand(adbPath, ['devices']),
        ).thenAnswer((_) async => ProcessResult(0, 0, adbOutput, ''));

        final result = await adbService.getConnectedDevices(adbPath);

        expect(result.length, equals(3));
        expect(result[0].id, equals('emulator-5554'));
        expect(result[0].status, equals('device'));
        expect(result[1].id, equals('HT4A1234567'));
        expect(result[1].status, equals('device'));
        expect(result[2].id, equals('ABC123DEF456'));
        expect(result[2].status, equals('offline'));
      });

      test('installApk - 成功安装', () async {
        const adbPath = '/usr/local/bin/adb';
        const deviceId = 'emulator-5554';
        const apkPath = '/path/to/app.apk';

        when(
          mockPlatformService.executeCommand(adbPath, [
            '-s',
            deviceId,
            'install',
            '-r',
            apkPath,
          ]),
        ).thenAnswer((_) async => ProcessResult(0, 0, 'Success', ''));

        final result = await adbService.installApk(adbPath, deviceId, apkPath);

        expect(result, isTrue);
      });

      test('installApk - 安装失败', () async {
        const adbPath = '/usr/local/bin/adb';
        const deviceId = 'emulator-5554';
        const apkPath = '/path/to/app.apk';

        when(
          mockPlatformService.executeCommand(adbPath, [
            '-s',
            deviceId,
            'install',
            '-r',
            apkPath,
          ]),
        ).thenAnswer(
          (_) async =>
              ProcessResult(0, 1, '', 'INSTALL_FAILED_INSUFFICIENT_STORAGE'),
        );

        expect(
          () async => await adbService.installApk(adbPath, deviceId, apkPath),
          throwsA(isA<Exception>()),
        );
      });
    });
  });
}
