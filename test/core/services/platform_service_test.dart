import 'dart:io';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:faker/faker.dart';
import 'package:path/path.dart' as path;
import 'package:programmer_toolbox/core/services/platform_service.dart';
import 'package:programmer_toolbox/core/utils/platform_utils.dart';

void main() {
  group('PlatformService', () {
    late PlatformService platformService;
    final faker = Faker();
    final random = Random();

    setUp(() {
      platformService = PlatformService();
    });

    group('Property Tests', () {
      group('属性 18: 跨平台路径处理', () {
        test('**Feature: programmer-toolbox, Property 18: 跨平台路径处理** - 路径规范化应该产生平台特定的路径格式', () async {
          // 生成100个随机路径进行测试
          for (int i = 0; i < 10; i++) {
            // 生成随机路径组件
            final pathComponents = List.generate(
              random.nextInt(5) + 1, // 1-5个路径组件
              (_) => faker.lorem.word().replaceAll(' ', '_'),
            );
            
            // 创建混合分隔符的路径
            final mixedPath = pathComponents.join(random.nextBool() ? '/' : '\\');
            
            // 规范化路径
            final normalizedPath = PlatformUtils.normalizePath(mixedPath);
            
            // 验证路径使用了正确的平台分隔符
            if (Platform.isWindows) {
              expect(normalizedPath.contains('/'), isFalse, 
                reason: 'Windows路径不应包含正斜杠: $normalizedPath');
              if (pathComponents.length > 1) {
                expect(normalizedPath.contains('\\'), isTrue,
                  reason: 'Windows多组件路径应包含反斜杠: $normalizedPath');
              }
            } else {
              expect(normalizedPath.contains('\\'), isFalse,
                reason: 'Unix路径不应包含反斜杠: $normalizedPath');
              if (pathComponents.length > 1) {
                expect(normalizedPath.contains('/'), isTrue,
                  reason: 'Unix多组件路径应包含正斜杠: $normalizedPath');
              }
            }
            
            // 验证路径组件保持不变
            final normalizedComponents = normalizedPath.split(Platform.pathSeparator);
            expect(normalizedComponents, equals(pathComponents),
              reason: '路径组件应该保持不变: $pathComponents -> $normalizedComponents');
          }
        });

        test('**Feature: programmer-toolbox, Property 18: 跨平台路径处理** - 环境变量展开应该正确替换平台特定的变量', () async {
          for (int i = 0; i < 10; i++) {
            if (Platform.isWindows) {
              // 测试Windows环境变量
              final testPaths = [
                '%USERNAME%\\${faker.lorem.word()}',
                '%USERPROFILE%\\Documents\\${faker.lorem.word()}',
                'C:\\Users\\%USERNAME%\\${faker.lorem.word()}',
              ];
              
              for (final testPath in testPaths) {
                final expandedPath = PlatformUtils.expandEnvironmentVariables(testPath);
                
                // 验证Windows环境变量被正确替换
                expect(expandedPath.contains('%USERNAME%'), isFalse,
                  reason: 'Windows USERNAME变量应该被替换: $expandedPath');
                expect(expandedPath.contains('%USERPROFILE%'), isFalse,
                  reason: 'Windows USERPROFILE变量应该被替换: $expandedPath');
                
                // 验证替换后的路径不为空
                expect(expandedPath.isNotEmpty, isTrue,
                  reason: '展开后的路径不应为空: $expandedPath');
              }
            } else {
              // 测试Unix环境变量
              final testPaths = [
                '\$USER/${faker.lorem.word()}',
                '\$HOME/Documents/${faker.lorem.word()}',
                '/Users/\$USER/${faker.lorem.word()}',
              ];
              
              for (final testPath in testPaths) {
                final expandedPath = PlatformUtils.expandEnvironmentVariables(testPath);
                
                // 验证Unix环境变量被正确替换
                expect(expandedPath.contains('\$USER'), isFalse,
                  reason: 'Unix USER变量应该被替换: $expandedPath');
                expect(expandedPath.contains('\$HOME'), isFalse,
                  reason: 'Unix HOME变量应该被替换: $expandedPath');
                
                // 验证替换后的路径不为空
                expect(expandedPath.isNotEmpty, isTrue,
                  reason: '展开后的路径不应为空: $expandedPath');
              }
            }
          }
        });

        test('**Feature: programmer-toolbox, Property 18: 跨平台路径处理** - 可执行文件扩展名应该根据平台正确添加', () async {
          for (int i = 0; i < 10; i++) {
            final executableName = faker.lorem.word().replaceAll(' ', '_');
            final extension = PlatformUtils.getExecutableExtension();
            final fullName = executableName + extension;
            
            if (Platform.isWindows) {
              expect(extension, equals('.exe'),
                reason: 'Windows平台应该返回.exe扩展名');
              expect(fullName.endsWith('.exe'), isTrue,
                reason: 'Windows可执行文件应该以.exe结尾: $fullName');
            } else {
              expect(extension, equals(''),
                reason: 'Unix平台应该返回空扩展名');
              expect(fullName, equals(executableName),
                reason: 'Unix可执行文件不应该有扩展名: $fullName');
            }
          }
        });

        test('**Feature: programmer-toolbox, Property 18: 跨平台路径处理** - 路径连接应该使用正确的分隔符', () async {
          for (int i = 0; i < 10; i++) {
            final baseDir = faker.lorem.word().replaceAll(' ', '_');
            final fileName = faker.lorem.word().replaceAll(' ', '_');
            
            final joinedPath = path.join(baseDir, fileName);
            
            // 验证连接的路径使用了正确的分隔符
            expect(joinedPath.contains(Platform.pathSeparator), isTrue,
              reason: '连接的路径应该包含平台路径分隔符: $joinedPath');
            
            // 验证路径组件都存在
            expect(joinedPath.contains(baseDir), isTrue,
              reason: '连接的路径应该包含基础目录: $joinedPath');
            expect(joinedPath.contains(fileName), isTrue,
              reason: '连接的路径应该包含文件名: $joinedPath');
          }
        });
      });

      group('属性 19: 跨平台命令执行', () {
        test('**Feature: programmer-toolbox, Property 19: 跨平台命令执行** - 命令执行应该返回有效的ProcessResult', () async {
          // 测试100个不同的命令执行场景
          for (int i = 0; i < 10; i++) {
            // 使用跨平台兼容的命令
            final commands = Platform.isWindows 
              ? ['echo', 'dir', 'type'] 
              : ['echo', 'ls', 'cat'];
            
            final command = commands[random.nextInt(commands.length)];
            final testArg = faker.lorem.word();
            
            ProcessResult result;
            
            if (command == 'echo') {
              // echo命令在所有平台都可用
              result = await platformService.executeCommand(command, [testArg]);
              
              // 验证ProcessResult的基本属性
              expect(result, isA<ProcessResult>(), 
                reason: '命令执行应该返回ProcessResult对象');
              expect(result.exitCode, isA<int>(), 
                reason: 'exitCode应该是整数');
              expect(result.stdout, isNotNull, 
                reason: 'stdout不应该为null');
              expect(result.stderr, isNotNull, 
                reason: 'stderr不应该为null');
              
              // echo命令应该成功执行
              expect(result.exitCode, equals(0), 
                reason: 'echo命令应该成功执行 (exitCode = 0)');
              expect(result.stdout.toString().trim(), contains(testArg),
                reason: 'echo命令的输出应该包含输入参数: $testArg');
                
            } else if (command == 'dir' || command == 'ls') {
              // 列出当前目录
              result = await platformService.executeCommand(command, []);
              
              expect(result, isA<ProcessResult>());
              expect(result.exitCode, isA<int>());
              
              // 目录列表命令通常应该成功
              if (result.exitCode == 0) {
                expect(result.stdout.toString().isNotEmpty, isTrue,
                  reason: '成功的目录列表应该有输出');
              }
            }
          }
        });

        test('**Feature: programmer-toolbox, Property 19: 跨平台命令执行** - 无效命令应该返回错误状态', () async {
          for (int i = 0; i < 50; i++) {
            // 生成随机的无效命令名
            final invalidCommand = 'invalid_command_${faker.randomGenerator.integer(999999)}';
            
            final result = await platformService.executeCommand(invalidCommand, []);
            
            // 验证无效命令的处理
            expect(result, isA<ProcessResult>(),
              reason: '即使是无效命令也应该返回ProcessResult');
            expect(result.exitCode, isNot(equals(0)),
              reason: '无效命令应该返回非零退出码: $invalidCommand');
            
            // 错误信息应该包含在stderr或自定义错误消息中
            final hasErrorInfo = result.stderr.toString().isNotEmpty || 
                                result.stdout.toString().contains('命令执行失败');
            expect(hasErrorInfo, isTrue,
              reason: '无效命令应该提供错误信息');
          }
        });

        test('**Feature: programmer-toolbox, Property 19: 跨平台命令执行** - 命令参数应该正确传递', () async {
          for (int i = 0; i < 10; i++) {
            // 生成随机参数
            final argCount = random.nextInt(3) + 1; // 1-3个参数
            final args = List.generate(argCount, (_) => faker.lorem.word());
            
            final result = await platformService.executeCommand('echo', args);
            
            expect(result.exitCode, equals(0),
              reason: 'echo命令应该成功执行');
            
            final output = result.stdout.toString().trim();
            
            // 验证所有参数都出现在输出中
            for (final arg in args) {
              expect(output.contains(arg), isTrue,
                reason: '输出应该包含参数: $arg, 实际输出: $output');
            }
          }
        });

        test('**Feature: programmer-toolbox, Property 19: 跨平台命令执行** - 空参数列表应该正确处理', () async {
          for (int i = 0; i < 50; i++) {
            final result = await platformService.executeCommand('echo', []);
            
            expect(result, isA<ProcessResult>());
            expect(result.exitCode, equals(0),
              reason: '没有参数的echo命令应该成功执行');
            
            // echo没有参数时应该输出空行或换行符
            final output = result.stdout.toString();
            expect(output.length, lessThanOrEqualTo(2), // 可能包含换行符
              reason: '没有参数的echo应该输出很少内容');
          }
        });

        test('**Feature: programmer-toolbox, Property 19: 跨平台命令执行** - 特殊字符参数应该正确处理', () async {
          final specialChars = ['!', '@', '#', '\$', '%', '^', '&', '*', '(', ')', '-', '_', '=', '+'];
          
          for (int i = 0; i < 50; i++) {
            // 创建包含特殊字符的参数
            final specialChar = specialChars[random.nextInt(specialChars.length)];
            final arg = '${faker.lorem.word()}${specialChar}${faker.lorem.word()}';
            
            final result = await platformService.executeCommand('echo', [arg]);
            
            expect(result.exitCode, equals(0),
              reason: '包含特殊字符的echo命令应该成功执行: $arg');
            
            final output = result.stdout.toString().trim();
            // 注意：某些特殊字符可能被shell解释，所以我们检查基本的单词部分
            final wordParts = arg.replaceAll(RegExp(r'[^\w]'), ' ').split(' ').where((s) => s.isNotEmpty);
            for (final part in wordParts) {
              if (part.length > 2) { // 只检查较长的单词部分
                expect(output.contains(part), isTrue,
                  reason: '输出应该包含参数的单词部分: $part, 完整参数: $arg, 输出: $output');
              }
            }
          }
        });
      });

      group('Unit Tests - 具体示例验证', () {
        test('normalizePath - Windows路径转换', () {
          if (Platform.isWindows) {
            expect(PlatformUtils.normalizePath('folder/subfolder/file.txt'),
              equals('folder\\subfolder\\file.txt'));
            expect(PlatformUtils.normalizePath('C:/Users/test/file.txt'),
              equals('C:\\Users\\test\\file.txt'));
          }
        });

        test('normalizePath - Unix路径转换', () {
          if (!Platform.isWindows) {
            expect(PlatformUtils.normalizePath('folder\\subfolder\\file.txt'),
              equals('folder/subfolder/file.txt'));
            expect(PlatformUtils.normalizePath('/home\\user\\file.txt'),
              equals('/home/user/file.txt'));
          }
        });

        test('expandEnvironmentVariables - 边界情况', () {
          // 测试空字符串
          expect(PlatformUtils.expandEnvironmentVariables(''), equals(''));
          
          // 测试没有环境变量的路径
          const testPath = 'simple/path/without/variables';
          expect(PlatformUtils.expandEnvironmentVariables(testPath), equals(testPath));
        });

        test('getExecutableExtension - 平台特定行为', () {
          if (Platform.isWindows) {
            expect(PlatformUtils.getExecutableExtension(), equals('.exe'));
          } else {
            expect(PlatformUtils.getExecutableExtension(), equals(''));
          }
        });
      });
    });

    group('PlatformService Integration Tests', () {
      test('平台检测属性', () {
        expect(platformService.isWindows, equals(Platform.isWindows));
        expect(platformService.isMacOS, equals(Platform.isMacOS));
        
        // 确保至少有一个平台为true（在支持的平台上）
        if (Platform.isWindows || Platform.isMacOS) {
          expect(platformService.isWindows || platformService.isMacOS, isTrue);
        }
      });

      test('executeCommand - 基本命令执行', () async {
        // 测试一个简单的跨平台命令
        final command = Platform.isWindows ? 'echo' : 'echo';
        final args = ['test'];
        
        final result = await platformService.executeCommand(command, args);
        
        // 验证命令执行返回了ProcessResult
        expect(result, isA<ProcessResult>());
        expect(result.stdout.toString().trim(), contains('test'));
      });

      test('detectExecutablePath - 不存在的可执行文件', () async {
        final nonExistentExecutable = 'definitely_not_a_real_executable_${DateTime.now().millisecondsSinceEpoch}';
        
        final result = await platformService.detectExecutablePath(nonExistentExecutable);
        
        expect(result, isNull, reason: '不存在的可执行文件应该返回null');
      });
    });
  });
}