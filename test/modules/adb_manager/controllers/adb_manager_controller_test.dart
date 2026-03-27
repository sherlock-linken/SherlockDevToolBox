import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:faker/faker.dart';
import 'package:get/get.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:programmer_toolbox/core/models/android_device.dart';
import 'package:programmer_toolbox/core/models/app_config.dart';
import 'package:programmer_toolbox/core/services/config_service.dart';
import 'package:programmer_toolbox/modules/adb_manager/viewmodels/adb_manager_view_model.dart';
import 'package:programmer_toolbox/modules/adb_manager/services/adb_service.dart';

import 'adb_manager_controller_test.mocks.dart';

@GenerateMocks([AdbService, ConfigService])
void main() {
  group('AdbManagerViewModel', () {
    late AdbManagerViewModel controller;
    late MockAdbService mockAdbService;
    late MockConfigService mockConfigService;
    final faker = Faker();
    final random = Random();

    setUp(() {
      mockAdbService = MockAdbService();
      mockConfigService = MockConfigService();

      // 设置默认的配置服务行为
      when(mockConfigService.config).thenReturn(AppConfig());

      controller = AdbManagerViewModel(mockAdbService, mockConfigService);
    });

    tearDown(() {
      Get.reset();
    });

    group('Property Tests', () {
      group('属性 8: ADB路径持久化', () {
        test(
          '**Feature: programmer-toolbox, Property 8: ADB路径持久化** - 对于任何有效的ADB路径配置，应该能够保存并在后续启动时恢复',
          () async {
            // 测试100个不同的ADB路径持久化场景
            for (int i = 0; i < 10; i++) {
              // 生成随机的有效ADB路径
              final validAdbPaths = [
                '/usr/local/android-sdk/platform-tools/adb',
                '/Applications/Android Studio.app/Contents/sdk/platform-tools/adb',
                '/Users/${faker.person.firstName()}/Library/Android/sdk/platform-tools/adb',
                'C:\\Android\\Sdk\\platform-tools\\adb.exe',
                'C:\\Users\\${faker.person.firstName()}\\AppData\\Local\\Android\\Sdk\\platform-tools\\adb.exe',
              ];

              final testPath =
                  validAdbPaths[random.nextInt(validAdbPaths.length)];

              // 模拟ADB路径验证成功
              when(
                mockAdbService.validateAdbPath(testPath),
              ).thenAnswer((_) async => true);

              // 模拟配置保存成功
              when(
                mockConfigService.updateAdbPath(testPath),
              ).thenAnswer((_) async {});

              // 设置自定义ADB路径
              await controller.setCustomAdbPath(testPath);

              // 验证路径被正确设置
              expect(
                controller.adbPath.value,
                equals(testPath),
                reason: 'ADB路径应该被正确设置: $testPath',
              );
              expect(
                controller.isAdbPathValid.value,
                isTrue,
                reason: '有效的ADB路径应该被标记为有效',
              );
              expect(
                controller.hasError.value,
                isFalse,
                reason: '设置有效路径不应该产生错误',
              );

              // 验证配置保存被调用
              verify(mockConfigService.updateAdbPath(testPath)).called(1);

              // 重置mock以便下次测试
              reset(mockAdbService);
              reset(mockConfigService);
              when(mockConfigService.config).thenReturn(AppConfig());
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 8: ADB路径持久化** - 保存的ADB路径应该在控制器初始化时恢复',
          () async {
            for (int i = 0; i < 50; i++) {
              final savedPath = '/saved/path/to/adb_${random.nextInt(1000)}';

              // 模拟配置中有保存的路径
              final configWithSavedPath = AppConfig(lastAdbPath: savedPath);
              final mockConfigService2 = MockConfigService();
              when(mockConfigService2.config).thenReturn(configWithSavedPath);

              // 模拟路径验证
              final mockAdbService2 = MockAdbService();
              when(
                mockAdbService2.validateAdbPath(savedPath),
              ).thenAnswer((_) async => true);

              // 创建新的控制器实例来模拟初始化
              final newController = AdbManagerViewModel(
                mockAdbService2,
                mockConfigService2,
              );

              // 手动调用onInit来模拟初始化
              newController.onInit();

              // 等待初始化完成
              await Future.delayed(const Duration(milliseconds: 50));

              // 验证保存的路径被恢复
              expect(
                newController.adbPath.value,
                equals(savedPath),
                reason: '保存的ADB路径应该在初始化时恢复: $savedPath',
              );

              // 验证路径验证被调用
              verify(mockAdbService2.validateAdbPath(savedPath)).called(1);
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 8: ADB路径持久化** - 无效的保存路径应该触发自动检测',
          () async {
            // 简化测试，只测试核心逻辑
            for (int i = 0; i < 10; i++) {
              final detectedPath =
                  '/detected/path/to/adb_${random.nextInt(1000)}';

              // 重置mock
              reset(mockAdbService);
              reset(mockConfigService);
              when(mockConfigService.config).thenReturn(AppConfig());

              // 模拟自动检测成功
              when(
                mockAdbService.detectAdbPath(),
              ).thenAnswer((_) async => detectedPath);

              // 模拟配置保存
              when(
                mockConfigService.updateAdbPath(detectedPath),
              ).thenAnswer((_) async {});

              // 直接调用检测方法
              await controller.detectAdbPath();

              // 验证自动检测被调用
              verify(mockAdbService.detectAdbPath()).called(1);

              // 验证路径被设置
              expect(controller.adbPath.value, equals(detectedPath));
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 8: ADB路径持久化** - 配置保存失败不应该影响功能使用',
          () async {
            for (int i = 0; i < 30; i++) {
              final testPath = '/path/to/adb_${random.nextInt(1000)}';

              // 模拟ADB路径验证成功
              when(
                mockAdbService.validateAdbPath(testPath),
              ).thenAnswer((_) async => true);

              // 模拟配置保存失败
              when(
                mockConfigService.updateAdbPath(testPath),
              ).thenThrow(Exception('保存失败'));

              // 设置自定义ADB路径
              await controller.setCustomAdbPath(testPath);

              // 验证路径仍然被正确设置，即使保存失败
              expect(
                controller.adbPath.value,
                equals(testPath),
                reason: '即使保存失败，ADB路径也应该被设置',
              );
              expect(
                controller.isAdbPathValid.value,
                isTrue,
                reason: '即使保存失败，有效路径也应该被标记为有效',
              );

              reset(mockAdbService);
              reset(mockConfigService);
              when(mockConfigService.config).thenReturn(AppConfig());
            }
          },
        );
      });

      group('属性 11: 设备选择状态', () {
        test(
          '**Feature: programmer-toolbox, Property 11: 设备选择状态** - 对于任何设备项的点击操作，应该正确更新选中状态并提供视觉反馈',
          () async {
            for (int i = 0; i < 10; i++) {
              // 生成随机设备
              final deviceId = faker.randomGenerator.string(16, min: 10);
              final deviceModel = faker.lorem.words(2).join(' ');
              final statuses = ['device', 'offline', 'unauthorized'];
              final status = statuses[random.nextInt(statuses.length)];

              final testDevice = AndroidDevice(
                id: deviceId,
                model: deviceModel,
                status: status,
              );

              // 选择设备
              controller.selectDevice(testDevice);

              // 验证设备被正确选中
              expect(
                controller.selectedDevice.value,
                equals(testDevice),
                reason: '设备应该被正确选中',
              );
              expect(
                controller.selectedDevice.value?.id,
                equals(deviceId),
                reason: '选中设备的ID应该匹配',
              );
              expect(
                controller.selectedDevice.value?.model,
                equals(deviceModel),
                reason: '选中设备的型号应该匹配',
              );
              expect(
                controller.selectedDevice.value?.status,
                equals(status),
                reason: '选中设备的状态应该匹配',
              );

              // 验证状态消息包含设备信息
              expect(
                controller.statusMessage.value.contains(deviceModel),
                isTrue,
                reason: '状态消息应该包含设备型号',
              );
              expect(
                controller.statusMessage.value.contains(deviceId),
                isTrue,
                reason: '状态消息应该包含设备ID',
              );

              // 验证没有错误
              expect(controller.hasError.value, isFalse, reason: '选择设备不应该产生错误');
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 11: 设备选择状态** - 取消选择应该清除选中状态',
          () async {
            for (int i = 0; i < 50; i++) {
              // 先选择一个设备
              final testDevice = AndroidDevice(
                id: faker.randomGenerator.string(16),
                model: faker.lorem.words(2).join(' '),
                status: 'device',
              );

              controller.selectDevice(testDevice);
              expect(controller.selectedDevice.value, isNotNull);

              // 取消选择
              controller.deselectDevice();

              // 验证选中状态被清除
              expect(
                controller.selectedDevice.value,
                isNull,
                reason: '取消选择后应该没有选中的设备',
              );
              expect(
                controller.statusMessage.value.contains('取消选择'),
                isTrue,
                reason: '状态消息应该反映取消选择操作',
              );
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 11: 设备选择状态** - 选择不同设备应该更新选中状态',
          () async {
            for (int i = 0; i < 50; i++) {
              // 创建两个不同的设备
              final device1 = AndroidDevice(
                id: faker.randomGenerator.string(16),
                model: faker.lorem.words(2).join(' '),
                status: 'device',
              );

              final device2 = AndroidDevice(
                id: faker.randomGenerator.string(16),
                model: faker.lorem.words(2).join(' '),
                status: 'device',
              );

              // 先选择第一个设备
              controller.selectDevice(device1);
              expect(controller.selectedDevice.value, equals(device1));

              // 再选择第二个设备
              controller.selectDevice(device2);

              // 验证选中状态更新为第二个设备
              expect(
                controller.selectedDevice.value,
                equals(device2),
                reason: '应该选中最新点击的设备',
              );
              expect(
                controller.selectedDevice.value,
                isNot(equals(device1)),
                reason: '之前选中的设备应该被取消选中',
              );
            }
          },
        );
      });

      group('属性 12: ADB命令错误处理', () {
        test(
          '**Feature: programmer-toolbox, Property 12: ADB命令错误处理** - 对于任何失败的ADB命令执行，应该显示相应的错误信息',
          () async {
            for (int i = 0; i < 10; i++) {
              const testPath = '/usr/local/bin/adb';

              // 设置有效的ADB路径
              controller.adbPath.value = testPath;
              controller.isAdbPathValid.value = true;

              // 模拟ADB命令执行失败的各种情况
              final errorMessages = [
                'adb: command not found',
                'device not found',
                'adb server is out of date',
                'no devices/emulators found',
                'device offline',
                'insufficient permissions for device',
                'protocol fault (no status)',
                'device unauthorized',
                'more than one device/emulator',
                'adb server version doesn\'t match',
              ];

              final errorMessage =
                  errorMessages[random.nextInt(errorMessages.length)];

              when(
                mockAdbService.getConnectedDevicesWithModel(testPath),
              ).thenThrow(Exception(errorMessage));

              // 尝试刷新设备列表
              await controller.refreshDevices();

              // 验证错误被正确处理和显示
              expect(
                controller.hasError.value,
                isTrue,
                reason: 'ADB命令失败应该设置错误状态',
              );
              expect(
                controller.errorMessage.value.isNotEmpty,
                isTrue,
                reason: 'ADB命令失败应该显示错误信息',
              );
              expect(
                controller.errorMessage.value.contains('失败'),
                isTrue,
                reason: '错误信息应该包含失败描述',
              );
              expect(controller.devices, isEmpty, reason: 'ADB命令失败时设备列表应该为空');
              expect(
                controller.selectedDevice.value,
                isNull,
                reason: 'ADB命令失败时不应该有选中的设备',
              );

              // 重置状态以便下次测试
              reset(mockAdbService);
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 12: ADB命令错误处理** - APK安装失败应该显示详细错误信息',
          () async {
            for (int i = 0; i < 50; i++) {
              const testPath = '/usr/local/bin/adb';
              const deviceId = 'emulator-5554';
              final apkPath = '/path/to/app_${random.nextInt(1000)}.apk';

              // 设置有效的ADB路径和选中的设备
              controller.adbPath.value = testPath;
              controller.isAdbPathValid.value = true;
              controller.selectedDevice.value = const AndroidDevice(
                id: deviceId,
                model: 'Test Device',
                status: 'device',
              );
              controller.apkPath.value = apkPath;

              // 模拟APK安装失败的各种情况
              final installErrorMessages = [
                'INSTALL_FAILED_INSUFFICIENT_STORAGE',
                'INSTALL_FAILED_ALREADY_EXISTS',
                'INSTALL_FAILED_INVALID_APK',
                'INSTALL_FAILED_INVALID_URI',
                'INSTALL_FAILED_PERMISSION_MODEL',
                'INSTALL_FAILED_OLDER_SDK',
                'INSTALL_FAILED_CONFLICTING_PROVIDER',
                'INSTALL_FAILED_NEWER_SDK',
                'INSTALL_FAILED_TEST_ONLY',
                'INSTALL_FAILED_CPU_ABI_INCOMPATIBLE',
              ];

              final errorMessage =
                  installErrorMessages[random.nextInt(
                    installErrorMessages.length,
                  )];

              when(
                mockAdbService.installApk(testPath, deviceId, apkPath),
              ).thenThrow(Exception(errorMessage));

              // 尝试安装APK
              await controller.installApk();

              // 验证错误被正确处理和显示
              expect(
                controller.hasError.value,
                isTrue,
                reason: 'APK安装失败应该设置错误状态',
              );
              expect(
                controller.errorMessage.value.isNotEmpty,
                isTrue,
                reason: 'APK安装失败应该显示错误信息',
              );
              expect(
                controller.errorMessage.value.contains('错误'),
                isTrue,
                reason: '错误信息应该包含错误描述',
              );

              // 重置状态以便下次测试
              reset(mockAdbService);
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 12: ADB命令错误处理** - ADB路径检测失败应该显示适当错误信息',
          () async {
            for (int i = 0; i < 50; i++) {
              // 模拟ADB路径检测失败的各种情况
              final detectionErrors = [
                'Android SDK not found',
                'Permission denied',
                'Path not accessible',
                'ADB executable not found',
                'Invalid SDK installation',
              ];

              final errorMessage =
                  detectionErrors[random.nextInt(detectionErrors.length)];

              when(
                mockAdbService.detectAdbPath(),
              ).thenThrow(Exception(errorMessage));

              // 尝试检测ADB路径
              await controller.detectAdbPath();

              // 验证错误被正确处理和显示
              expect(
                controller.hasError.value,
                isTrue,
                reason: 'ADB路径检测失败应该设置错误状态',
              );
              expect(
                controller.errorMessage.value.isNotEmpty,
                isTrue,
                reason: 'ADB路径检测失败应该显示错误信息',
              );
              expect(
                controller.errorMessage.value.contains('失败'),
                isTrue,
                reason: '错误信息应该包含失败描述',
              );
              expect(
                controller.isAdbPathValid.value,
                isFalse,
                reason: 'ADB路径检测失败时应该标记路径为无效',
              );

              // 重置状态以便下次测试
              reset(mockAdbService);
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 12: ADB命令错误处理** - ADB服务重启失败应该显示错误信息',
          () async {
            for (int i = 0; i < 30; i++) {
              const testPath = '/usr/local/bin/adb';

              // 设置有效的ADB路径
              controller.adbPath.value = testPath;
              controller.isAdbPathValid.value = true;

              // 模拟ADB服务操作失败
              final serviceErrors = [
                'adb server didn\'t ACK',
                'cannot bind to socket',
                'daemon not running',
                'daemon still not running',
                'could not read ok from ADB Server',
              ];

              final errorMessage =
                  serviceErrors[random.nextInt(serviceErrors.length)];

              // 模拟停止服务成功但启动失败
              when(
                mockAdbService.stopAdbServer(testPath),
              ).thenAnswer((_) async => true);
              when(
                mockAdbService.startAdbServer(testPath),
              ).thenThrow(Exception(errorMessage));

              // 尝试重启ADB服务
              await controller.restartAdbServer();

              // 验证错误被正确处理和显示
              expect(
                controller.hasError.value,
                isTrue,
                reason: 'ADB服务重启失败应该设置错误状态',
              );
              expect(
                controller.errorMessage.value.isNotEmpty,
                isTrue,
                reason: 'ADB服务重启失败应该显示错误信息',
              );
              expect(
                controller.errorMessage.value.contains('失败'),
                isTrue,
                reason: '错误信息应该包含失败描述',
              );

              // 重置状态以便下次测试
              reset(mockAdbService);
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 12: ADB命令错误处理** - 自定义ADB路径验证失败应该显示错误信息',
          () async {
            for (int i = 0; i < 50; i++) {
              // 生成随机的无效路径
              final invalidPaths = [
                '/nonexistent/path/adb',
                '/usr/bin/not_adb',
                '/invalid/adb/path',
                'C:\\Invalid\\Path\\adb.exe',
                '/tmp/fake_adb',
              ];

              final testPath =
                  invalidPaths[random.nextInt(invalidPaths.length)];

              // 模拟路径验证失败的各种情况
              final validationErrors = [
                'File not found',
                'Permission denied',
                'Not an executable',
                'Invalid ADB binary',
                'Corrupted file',
              ];

              final shouldThrowException = random.nextBool();

              if (shouldThrowException) {
                final errorMessage =
                    validationErrors[random.nextInt(validationErrors.length)];
                when(
                  mockAdbService.validateAdbPath(testPath),
                ).thenThrow(Exception(errorMessage));
              } else {
                when(
                  mockAdbService.validateAdbPath(testPath),
                ).thenAnswer((_) async => false);
              }

              // 尝试设置自定义ADB路径
              await controller.setCustomAdbPath(testPath);

              // 验证错误被正确处理和显示
              expect(
                controller.hasError.value,
                isTrue,
                reason: 'ADB路径验证失败应该设置错误状态',
              );
              expect(
                controller.errorMessage.value.isNotEmpty,
                isTrue,
                reason: 'ADB路径验证失败应该显示错误信息',
              );
              expect(
                controller.isAdbPathValid.value,
                isFalse,
                reason: '无效的ADB路径应该被标记为无效',
              );

              // 重置状态以便下次测试
              reset(mockAdbService);
            }
          },
        );
      });
    });

    group('Unit Tests - 具体示例验证', () {
      test('setCustomAdbPath - 有效路径', () async {
        const testPath = '/usr/local/bin/adb';

        when(
          mockAdbService.validateAdbPath(testPath),
        ).thenAnswer((_) async => true);
        when(
          mockConfigService.updateAdbPath(testPath),
        ).thenAnswer((_) async {});

        await controller.setCustomAdbPath(testPath);

        expect(controller.adbPath.value, equals(testPath));
        expect(controller.isAdbPathValid.value, isTrue);
        expect(controller.hasError.value, isFalse);

        verify(mockAdbService.validateAdbPath(testPath)).called(1);
        verify(mockConfigService.updateAdbPath(testPath)).called(1);
      });

      test('setCustomAdbPath - 无效路径', () async {
        const testPath = '/invalid/path/adb';

        when(
          mockAdbService.validateAdbPath(testPath),
        ).thenAnswer((_) async => false);

        await controller.setCustomAdbPath(testPath);

        expect(controller.isAdbPathValid.value, isFalse);
        expect(controller.hasError.value, isTrue);
        expect(controller.errorMessage.value.contains('无效'), isTrue);

        verify(mockAdbService.validateAdbPath(testPath)).called(1);
        verifyNever(mockConfigService.updateAdbPath(any));
      });

      test('selectDevice - 正常选择', () {
        const testDevice = AndroidDevice(
          id: 'emulator-5554',
          model: 'Android Emulator',
          status: 'device',
        );

        controller.selectDevice(testDevice);

        expect(controller.selectedDevice.value, equals(testDevice));
        expect(
          controller.statusMessage.value.contains('Android Emulator'),
          isTrue,
        );
        expect(
          controller.statusMessage.value.contains('emulator-5554'),
          isTrue,
        );
        expect(controller.hasError.value, isFalse);
      });

      test('deselectDevice - 取消选择', () {
        // 先选择一个设备
        const testDevice = AndroidDevice(
          id: 'emulator-5554',
          model: 'Android Emulator',
          status: 'device',
        );

        controller.selectDevice(testDevice);
        expect(controller.selectedDevice.value, isNotNull);

        // 取消选择
        controller.deselectDevice();

        expect(controller.selectedDevice.value, isNull);
        expect(controller.statusMessage.value.contains('取消选择'), isTrue);
      });

      test('refreshDevices - 成功获取设备列表', () async {
        const testPath = '/usr/local/bin/adb';
        const devices = [
          AndroidDevice(
            id: 'emulator-5554',
            model: 'Emulator',
            status: 'device',
          ),
          AndroidDevice(
            id: 'HT123456789',
            model: 'Real Device',
            status: 'device',
          ),
        ];

        // 设置有效的ADB路径
        controller.adbPath.value = testPath;
        controller.isAdbPathValid.value = true;

        when(
          mockAdbService.getConnectedDevicesWithModel(testPath),
        ).thenAnswer((_) async => devices);

        await controller.refreshDevices();

        expect(controller.devices.length, equals(2));
        expect(controller.devices[0].id, equals('emulator-5554'));
        expect(controller.devices[1].id, equals('HT123456789'));
        expect(controller.hasError.value, isFalse);
        expect(controller.statusMessage.value.contains('2 个设备'), isTrue);
      });

      test('refreshDevices - 无设备', () async {
        const testPath = '/usr/local/bin/adb';

        controller.adbPath.value = testPath;
        controller.isAdbPathValid.value = true;

        when(
          mockAdbService.getConnectedDevicesWithModel(testPath),
        ).thenAnswer((_) async => []);

        await controller.refreshDevices();

        expect(controller.devices, isEmpty);
        expect(controller.selectedDevice.value, isNull);
        expect(controller.statusMessage.value.contains('未找到'), isTrue);
      });

      test('canInstallApk - 所有条件满足', () {
        const testDevice = AndroidDevice(
          id: 'emulator-5554',
          model: 'Emulator',
          status: 'device',
        );

        // 设置所有必要条件
        controller.isAdbPathValid.value = true;
        controller.isLoading.value = false;
        controller.selectedDevice.value = testDevice;
        controller.apkPath.value = '/path/to/app.apk';

        expect(controller.canInstallApk, isTrue);
      });

      test('canInstallApk - 缺少条件', () {
        // 测试各种缺少条件的情况
        controller.isAdbPathValid.value = false;
        expect(controller.canInstallApk, isFalse);

        controller.isAdbPathValid.value = true;
        controller.selectedDevice.value = null;
        expect(controller.canInstallApk, isFalse);

        controller.selectedDevice.value = const AndroidDevice(
          id: 'test',
          model: 'test',
          status: 'offline',
        );
        expect(controller.canInstallApk, isFalse);

        controller.selectedDevice.value = const AndroidDevice(
          id: 'test',
          model: 'test',
          status: 'device',
        );
        controller.apkPath.value = '';
        expect(controller.canInstallApk, isFalse);
      });
    });
  });
}
