import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:programmer_toolbox/core/utils/platform_utils.dart';

void main() {
  group('PlatformUtils', () {
    test('should return correct platform name', () {
      final platformName = PlatformUtils.platformName;
      expect(platformName, isIn(['Windows', 'macOS', 'Linux', 'Unknown']));
    });

    test('should identify desktop platforms correctly', () {
      expect(PlatformUtils.isDesktop, isTrue);
    });

    test('should return correct path separator', () {
      final separator = PlatformUtils.pathSeparator;
      expect(separator, equals(Platform.pathSeparator));
    });

    group('normalizePath', () {
      test('should normalize Windows path on Windows', () {
        // This test will behave differently on different platforms
        const input = 'C:/Users/test/file.txt';
        final result = PlatformUtils.normalizePath(input);
        
        if (Platform.isWindows) {
          expect(result, equals('C:\\Users\\test\\file.txt'));
        } else {
          expect(result, equals('C:/Users/test/file.txt'));
        }
      });

      test('should normalize Unix path on Unix systems', () {
        const input = 'home\\user\\file.txt';
        final result = PlatformUtils.normalizePath(input);
        
        if (Platform.isWindows) {
          expect(result, equals('home\\user\\file.txt'));
        } else {
          expect(result, equals('home/user/file.txt'));
        }
      });
    });

    test('should return correct executable extension', () {
      final extension = PlatformUtils.getExecutableExtension();
      if (Platform.isWindows) {
        expect(extension, equals('.exe'));
      } else {
        expect(extension, equals(''));
      }
    });

    group('expandEnvironmentVariables', () {
      test('should expand Windows environment variables', () {
        if (Platform.isWindows) {
          const input = '%USERNAME%\\Documents';
          final result = PlatformUtils.expandEnvironmentVariables(input);
          final username = Platform.environment['USERNAME'] ?? '';
          expect(result, equals('$username\\Documents'));
        }
      });

      test('should expand Unix environment variables', () {
        if (!Platform.isWindows) {
          const input = '\$USER/Documents';
          final result = PlatformUtils.expandEnvironmentVariables(input);
          final user = Platform.environment['USER'] ?? '';
          expect(result, equals('$user/Documents'));
        }
      });

      test('should handle paths without environment variables', () {
        const input = '/regular/path/file.txt';
        final result = PlatformUtils.expandEnvironmentVariables(input);
        expect(result, equals(input));
      });
    });
  });
}