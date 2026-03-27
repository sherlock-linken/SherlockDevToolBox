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
  group('AdbService Property Tests', () {
    late AdbService adbService;
    late MockIPlatformService mockPlatformService;
    final faker = Faker();
    final random = Random();

    setUp(() {
      mockPlatformService = MockIPlatformService();
      adbService = AdbService(mockPlatformService);
    });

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

            reset(mockPlatformService);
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
            expect(result[0].status, equals('device'), reason: '有效设备的状态应该正确解析');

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

      test('getConnectedDevices - ADB命令失败', () async {
        const adbPath = '/usr/local/bin/adb';

        when(
          mockPlatformService.executeCommand(adbPath, ['devices']),
        ).thenAnswer(
          (_) async => ProcessResult(0, 1, '', 'adb: command not found'),
        );

        expect(
          () async => await adbService.getConnectedDevices(adbPath),
          throwsA(isA<Exception>()),
        );
      });
    });
  });
}
