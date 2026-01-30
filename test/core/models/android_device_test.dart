import 'package:flutter_test/flutter_test.dart';
import 'package:programmer_toolbox/core/models/android_device.dart';

void main() {
  group('AndroidDevice', () {
    test('should create device from constructor', () {
      const device = AndroidDevice(
        id: 'emulator-5554',
        model: 'Pixel 4',
        status: 'device',
      );

      expect(device.id, equals('emulator-5554'));
      expect(device.model, equals('Pixel 4'));
      expect(device.status, equals('device'));
    });

    group('fromAdbOutput', () {
      test('should parse valid ADB output', () {
        const adbLine = 'emulator-5554\tdevice';
        final device = AndroidDevice.fromAdbOutput(adbLine);

        expect(device.id, equals('emulator-5554'));
        expect(device.model, equals('emulator-5554')); // Default to ID
        expect(device.status, equals('device'));
      });

      test('should parse ADB output with offline status', () {
        const adbLine = 'ABC123DEF456\toffline';
        final device = AndroidDevice.fromAdbOutput(adbLine);

        expect(device.id, equals('ABC123DEF456'));
        expect(device.status, equals('offline'));
      });

      test('should throw FormatException for invalid format', () {
        const invalidLine = 'invalid-format';
        expect(
          () => AndroidDevice.fromAdbOutput(invalidLine),
          throwsFormatException,
        );
      });

      test('should handle extra whitespace', () {
        const adbLine = '  emulator-5554  \t  device  ';
        final device = AndroidDevice.fromAdbOutput(adbLine);

        expect(device.id, equals('emulator-5554'));
        expect(device.status, equals('device'));
      });
    });

    group('copyWithModel', () {
      test('should create new device with updated model', () {
        const originalDevice = AndroidDevice(
          id: 'emulator-5554',
          model: 'emulator-5554',
          status: 'device',
        );

        final updatedDevice = originalDevice.copyWithModel('Pixel 4');

        expect(updatedDevice.id, equals('emulator-5554'));
        expect(updatedDevice.model, equals('Pixel 4'));
        expect(updatedDevice.status, equals('device'));
        
        // Original should remain unchanged
        expect(originalDevice.model, equals('emulator-5554'));
      });
    });

    group('status properties', () {
      test('should correctly identify online device', () {
        const device = AndroidDevice(
          id: 'test',
          model: 'test',
          status: 'device',
        );

        expect(device.isOnline, isTrue);
        expect(device.isOffline, isFalse);
        expect(device.isUnauthorized, isFalse);
      });

      test('should correctly identify offline device', () {
        const device = AndroidDevice(
          id: 'test',
          model: 'test',
          status: 'offline',
        );

        expect(device.isOnline, isFalse);
        expect(device.isOffline, isTrue);
        expect(device.isUnauthorized, isFalse);
      });

      test('should correctly identify unauthorized device', () {
        const device = AndroidDevice(
          id: 'test',
          model: 'test',
          status: 'unauthorized',
        );

        expect(device.isOnline, isFalse);
        expect(device.isOffline, isFalse);
        expect(device.isUnauthorized, isTrue);
      });
    });

    group('statusDisplayText', () {
      test('should return correct display text for known statuses', () {
        const onlineDevice = AndroidDevice(id: 'test', model: 'test', status: 'device');
        const offlineDevice = AndroidDevice(id: 'test', model: 'test', status: 'offline');
        const unauthorizedDevice = AndroidDevice(id: 'test', model: 'test', status: 'unauthorized');

        expect(onlineDevice.statusDisplayText, equals('在线'));
        expect(offlineDevice.statusDisplayText, equals('离线'));
        expect(unauthorizedDevice.statusDisplayText, equals('未授权'));
      });

      test('should return original status for unknown status', () {
        const device = AndroidDevice(id: 'test', model: 'test', status: 'unknown_status');
        expect(device.statusDisplayText, equals('unknown_status'));
      });
    });

    group('equality', () {
      test('should be equal when all properties match', () {
        const device1 = AndroidDevice(id: 'test', model: 'Pixel', status: 'device');
        const device2 = AndroidDevice(id: 'test', model: 'Pixel', status: 'device');

        expect(device1, equals(device2));
        expect(device1.hashCode, equals(device2.hashCode));
      });

      test('should not be equal when properties differ', () {
        const device1 = AndroidDevice(id: 'test1', model: 'Pixel', status: 'device');
        const device2 = AndroidDevice(id: 'test2', model: 'Pixel', status: 'device');

        expect(device1, isNot(equals(device2)));
      });
    });

    test('should have meaningful toString representation', () {
      const device = AndroidDevice(id: 'emulator-5554', model: 'Pixel 4', status: 'device');
      final string = device.toString();

      expect(string, contains('emulator-5554'));
      expect(string, contains('Pixel 4'));
      expect(string, contains('device'));
    });
  });
}