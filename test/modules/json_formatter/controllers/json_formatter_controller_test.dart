import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:faker/faker.dart';
import 'package:programmer_toolbox/modules/json_formatter/viewmodels/json_formatter_view_model.dart';
import 'dart:convert';
import 'dart:math';

void main() {
  group('JsonFormatterViewModel', () {
    late JsonFormatterViewModel controller;
    late Faker faker;
    late Random random;

    setUp(() {
      // 初始化GetX
      Get.testMode = true;
      controller = JsonFormatterViewModel();
      controller.onInit(); // 手动调用onInit以确保监听器设置
      faker = Faker();
      random = Random();
    });

    tearDown(() {
      Get.reset();
    });

    group('Unit Tests', () {
      test('should initialize with empty state', () {
        expect(controller.inputText.value, equals(''));
        expect(controller.outputText.value, equals(''));
        expect(controller.isLoading.value, isFalse);
        expect(controller.hasError.value, isFalse);
        expect(controller.hasOutput.value, isFalse);
      });

      test('should format valid JSON', () {
        const input = '{"name":"test","value":123}';
        controller.setInputText(input);
        controller.formatJson();

        expect(controller.hasOutput.value, isTrue);
        expect(controller.hasError.value, isFalse);
        expect(controller.outputText.value, contains('"name": "test"'));
      });

      test('should process multiline text by trimming leading characters', () {
        controller.setCharacterLimit(3);
        const input =
            'prefix [{"name":"test",\n'
            'xxx"value":123}] suffix';
        controller.setInputText(input);
        controller.formatJson();

        expect(controller.hasOutput.value, isTrue);
        expect(controller.hasError.value, isFalse);
        expect(controller.outputText.value, contains('"name": "test"'));
        expect(controller.outputText.value, contains('"value": 123'));
      });

      test(
        'should ignore lines shorter than the trim width after first line',
        () {
          controller.setCharacterLimit(5);
          const input =
              'prefix [{"name":"test",\n'
              'abc\n'
              'xxxxx"value":123}] tail';
          controller.setInputText(input);
          controller.formatJson();

          expect(controller.hasOutput.value, isTrue);
          expect(controller.hasError.value, isFalse);
          expect(controller.outputText.value, contains('"name": "test"'));
          expect(controller.outputText.value, contains('"value": 123'));
        },
      );

      test('should handle invalid JSON', () {
        const input = 'invalid json';
        controller.setInputText(input);
        controller.formatJson();

        expect(controller.hasError.value, isTrue);
        expect(controller.hasOutput.value, isFalse);
        expect(controller.errorMessage.value, isNotEmpty);
      });

      test('should clear input and output', () {
        controller.setInputText('test');
        controller.outputText.value = 'output';
        controller.hasOutput.value = true;

        controller.clearInput();

        expect(controller.inputText.value, equals(''));
        expect(controller.outputText.value, equals(''));
        expect(controller.hasOutput.value, isFalse);
      });
    });

    group('Property-Based Tests', () {
      group('属性 1: 输入文本接受', () {
        test(
          '**Feature: programmer-toolbox, Property 1: 输入文本接受** - 对于任何文本输入，当粘贴到输入框时，输入框应该显示相同的文本内容',
          () {
            // **验证：需求 1.1**

            for (int i = 0; i < 10; i++) {
              // 生成各种类型的随机文本
              final testTexts = [
                // 普通文本
                faker.lorem.sentences(random.nextInt(5) + 1).join(' '),
                // JSON文本
                json.encode(_generateRandomJsonObject()),
                // 混合文本
                '${faker.lorem.sentence()} ${json.encode(_generateRandomJsonObject())} ${faker.lorem.sentence()}',
                // 特殊字符
                '!@#\$%^&*()_+-=[]{}|;:,.<>?',
                // 多行文本
                faker.lorem.sentences(3).join('\n'),
                // 空白字符
                '   \t\n  ',
                // Unicode字符
                '中文测试 🚀 emoji test',
                // 数字
                random.nextInt(999999).toString(),
              ];

              final inputText = testTexts[random.nextInt(testTexts.length)];

              // 设置输入文本
              controller.setInputText(inputText);

              // 验证输入框显示相同的文本内容
              expect(
                controller.inputText.value,
                equals(inputText),
                reason:
                    'Input text should match exactly what was set: $inputText',
              );
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 1: 输入文本接受** - 输入文本变化应该清除错误状态',
          () {
            for (int i = 0; i < 10; i++) {
              // 首先设置错误状态
              controller.errorMessage.value = 'Test error';
              controller.hasError.value = true;

              // 生成非空的随机文本
              final newText = faker.lorem.sentence();

              // 设置新的输入文本
              controller.setInputText(newText);

              // 验证错误状态被清除
              expect(
                controller.hasError.value,
                isFalse,
                reason:
                    'Error state should be cleared when input text changes to non-empty: $newText',
              );
              expect(
                controller.errorMessage.value,
                equals(''),
                reason:
                    'Error message should be cleared when input text changes to non-empty: $newText',
              );
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 1: 输入文本接受** - 空文本输入不应该清除错误状态',
          () {
            for (int i = 0; i < 10; i++) {
              // 首先设置错误状态
              final errorMsg = faker.lorem.sentence();
              controller.errorMessage.value = errorMsg;
              controller.hasError.value = true;

              // 设置空文本
              controller.setInputText('');

              // 验证错误状态保持不变
              expect(
                controller.hasError.value,
                isTrue,
                reason:
                    'Error state should not be cleared when input text is empty',
              );
              expect(
                controller.errorMessage.value,
                equals(errorMsg),
                reason:
                    'Error message should not be cleared when input text is empty',
              );
            }
          },
        );
      });

      group('属性 4: 格式化结果显示', () {
        test(
          '**Feature: programmer-toolbox, Property 4: 格式化结果显示** - 对于任何成功的JSON格式化操作，输出区域应该包含格式化后的结果',
          () {
            // **验证：需求 1.5**

            for (int i = 0; i < 10; i++) {
              // 生成随机的有效JSON数据
              final jsonData = _generateRandomJsonObject();
              final compactJson = json.encode(jsonData);

              // 可能在JSON前后添加一些文本
              final inputText = random.nextBool()
                  ? compactJson
                  : '${faker.lorem.sentence()} $compactJson ${faker.lorem.sentence()}';

              // 设置输入并格式化
              controller.setInputText(inputText);
              controller.formatJson();

              // 验证格式化成功
              expect(
                controller.hasOutput.value,
                isTrue,
                reason:
                    'Should have output after successful formatting: $inputText',
              );
              expect(
                controller.hasError.value,
                isFalse,
                reason:
                    'Should not have error after successful formatting: $inputText',
              );

              // 验证输出区域包含格式化后的结果
              expect(
                controller.outputText.value.isNotEmpty,
                isTrue,
                reason:
                    'Output text should not be empty after successful formatting: $inputText',
              );

              // 验证输出是有效的JSON
              expect(
                () => json.decode(controller.outputText.value),
                returnsNormally,
                reason:
                    'Output should be valid JSON: ${controller.outputText.value}',
              );

              // 验证输出包含原始数据
              final outputData = json.decode(controller.outputText.value);
              expect(
                outputData,
                equals(jsonData),
                reason:
                    'Output should contain original data: ${controller.outputText.value}',
              );

              // 验证输出是格式化的（包含换行符和缩进）
              expect(
                controller.outputText.value,
                contains('\n'),
                reason:
                    'Formatted output should contain newlines: ${controller.outputText.value}',
              );
              expect(
                controller.outputText.value,
                contains('  '),
                reason:
                    'Formatted output should contain indentation: ${controller.outputText.value}',
              );
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 4: 格式化结果显示** - 对于任何失败的JSON格式化操作，输出区域应该为空',
          () {
            for (int i = 0; i < 10; i++) {
              // 生成无效的JSON输入
              final invalidInputs = [
                '', // 空字符串
                '   ', // 空白字符
                faker.lorem.sentence(), // 纯文本
                '{"invalid": json}', // 语法错误
                '[1, 2, 3,]', // 尾随逗号
                '{"name": "test",}', // 对象尾随逗号
              ];

              final invalidInput =
                  invalidInputs[random.nextInt(invalidInputs.length)];

              // 设置输入并尝试格式化
              controller.setInputText(invalidInput);
              controller.formatJson();

              // 验证格式化失败
              expect(
                controller.hasError.value,
                isTrue,
                reason: 'Should have error for invalid input: $invalidInput',
              );
              expect(
                controller.hasOutput.value,
                isFalse,
                reason:
                    'Should not have output for invalid input: $invalidInput',
              );

              // 验证输出区域为空
              expect(
                controller.outputText.value,
                equals(''),
                reason:
                    'Output should be empty for invalid input: $invalidInput',
              );
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 4: 格式化结果显示** - 输出状态应该与格式化结果一致',
          () {
            for (int i = 0; i < 10; i++) {
              // 随机选择有效或无效的输入
              final useValidInput = random.nextBool();
              String inputText;

              if (useValidInput) {
                // 生成有效的JSON
                final jsonData = _generateRandomJsonObject();
                inputText = json.encode(jsonData);
              } else {
                // 生成无效的输入
                inputText = faker.lorem.sentence();
              }

              // 设置输入并格式化
              controller.setInputText(inputText);
              controller.formatJson();

              // 验证状态一致性
              if (useValidInput) {
                // 有效输入应该有输出，无错误
                expect(
                  controller.hasOutput.value,
                  isTrue,
                  reason: 'Should have output for valid input: $inputText',
                );
                expect(
                  controller.hasError.value,
                  isFalse,
                  reason: 'Should not have error for valid input: $inputText',
                );
                expect(
                  controller.outputText.value.isNotEmpty,
                  isTrue,
                  reason:
                      'Output text should not be empty for valid input: $inputText',
                );
                expect(
                  controller.errorMessage.value,
                  equals(''),
                  reason:
                      'Error message should be empty for valid input: $inputText',
                );
              } else {
                // 无效输入应该有错误，无输出
                expect(
                  controller.hasError.value,
                  isTrue,
                  reason: 'Should have error for invalid input: $inputText',
                );
                expect(
                  controller.hasOutput.value,
                  isFalse,
                  reason:
                      'Should not have output for invalid input: $inputText',
                );
                expect(
                  controller.outputText.value,
                  equals(''),
                  reason:
                      'Output text should be empty for invalid input: $inputText',
                );
                expect(
                  controller.errorMessage.value.isNotEmpty,
                  isTrue,
                  reason:
                      'Error message should not be empty for invalid input: $inputText',
                );
              }
            }
          },
        );
      });
    });
  });
}

/// 生成随机的JSON对象
Map<String, dynamic> _generateRandomJsonObject() {
  final faker = Faker();
  final random = Random();
  final data = <String, dynamic>{};

  // 添加1-5个随机字段
  final fieldCount = random.nextInt(5) + 1;
  for (int i = 0; i < fieldCount; i++) {
    final key = faker.lorem.word();
    final valueType = random.nextInt(4);

    switch (valueType) {
      case 0:
        data[key] = faker.lorem.sentence();
        break;
      case 1:
        data[key] = random.nextInt(1000);
        break;
      case 2:
        data[key] = random.nextDouble() * 1000;
        break;
      case 3:
        data[key] = random.nextBool();
        break;
    }
  }

  return data;
}
