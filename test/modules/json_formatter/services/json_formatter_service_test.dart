import 'package:flutter_test/flutter_test.dart';
import 'package:faker/faker.dart';
import 'package:programmer_toolbox/modules/json_formatter/services/json_formatter_service.dart';
import 'package:programmer_toolbox/core/models/json_format_result.dart';
import 'dart:convert';
import 'dart:math';

void main() {
  group('JsonFormatterService', () {
    late JsonFormatterService service;
    late Faker faker;
    late Random random;

    setUp(() {
      service = JsonFormatterService();
      faker = Faker();
      random = Random();
    });

    group('Unit Tests', () {
      test('should format valid JSON object', () {
        const input = '{"name":"test","value":123}';
        final result = service.formatJsonFromText(input);

        expect(result.isSuccess, isTrue);
        expect(result.formattedJson, contains('"name": "test"'));
        expect(result.formattedJson, contains('"value": 123'));
      });

      test('should extract JSON from mixed text', () {
        const input = 'Some text {"name":"test"} more text';
        final result = service.formatJsonFromText(input);

        expect(result.isSuccess, isTrue);
        expect(result.formattedJson, contains('"name": "test"'));
      });

      test('should handle empty input', () {
        final result = service.formatJsonFromText('');

        expect(result.isSuccess, isFalse);
        expect(result.error, equals('输入文本为空'));
      });

      test('should handle text without JSON', () {
        const input = 'This is just plain text without JSON';
        final result = service.formatJsonFromText(input);

        expect(result.isSuccess, isFalse);
        expect(result.error, equals('输入文本不包含有效的JSON格式'));
      });
    });

    group('Property-Based Tests', () {
      group('属性 2: JSON提取和清理', () {
        test(
          '**Feature: programmer-toolbox, Property 2: JSON提取和清理** - 对于任何包含JSON数据的文本，JSON格式化器应该正确识别JSON部分并移除前后的多余文字',
          () {
            // **验证：需求 1.2, 1.3**

            for (int i = 0; i < 10; i++) {
              // 生成随机的有效JSON对象
              final jsonData = _generateRandomJsonObject();
              final jsonString = json.encode(jsonData);

              // 在JSON前后添加特定的标识文本，确保不会与JSON内容重复
              final prefixText =
                  'PREFIX_TEXT_${i}_${DateTime.now().millisecondsSinceEpoch}';
              final suffixText =
                  'SUFFIX_TEXT_${i}_${DateTime.now().millisecondsSinceEpoch}';
              final textWithJson = '$prefixText $jsonString $suffixText';

              // 测试提取功能
              final extractedJson = service.extractJsonFromText(textWithJson);

              // 验证提取的JSON是有效的
              expect(
                extractedJson,
                isNotNull,
                reason: 'Should extract JSON from text: $textWithJson',
              );
              expect(
                service.isValidJson(extractedJson!),
                isTrue,
                reason: 'Extracted JSON should be valid: $extractedJson',
              );

              // 验证提取的JSON包含原始数据
              final extractedData = json.decode(extractedJson);
              expect(
                extractedData,
                equals(jsonData),
                reason: 'Extracted JSON should match original data',
              );

              // 验证前后的多余文字被移除
              expect(
                extractedJson,
                isNot(contains(prefixText)),
                reason: 'Prefix text should be removed',
              );
              expect(
                extractedJson,
                isNot(contains(suffixText)),
                reason: 'Suffix text should be removed',
              );
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 2: JSON提取和清理** - 对于任何包含JSON数组的文本，应该正确提取数组部分',
          () {
            for (int i = 0; i < 10; i++) {
              // 生成随机的JSON数组
              final jsonArray = _generateRandomJsonArray();
              final jsonString = json.encode(jsonArray);

              // 在JSON前后添加随机文本
              final prefixText = faker.lorem.sentence();
              final suffixText = faker.lorem.sentence();
              final textWithJson = '$prefixText $jsonString $suffixText';

              // 测试提取功能
              final extractedJson = service.extractJsonFromText(textWithJson);

              // 验证提取的JSON是有效的
              expect(
                extractedJson,
                isNotNull,
                reason: 'Should extract JSON array from text: $textWithJson',
              );
              expect(
                service.isValidJson(extractedJson!),
                isTrue,
                reason: 'Extracted JSON array should be valid: $extractedJson',
              );

              // 验证提取的JSON包含原始数据
              final extractedData = json.decode(extractedJson);
              expect(
                extractedData,
                equals(jsonArray),
                reason: 'Extracted JSON array should match original data',
              );
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 2: JSON提取和清理** - 对于任何不包含JSON的文本，应该返回null',
          () {
            for (int i = 0; i < 10; i++) {
              // 生成不包含JSON的随机文本
              final randomText = faker.lorem
                  .sentences(random.nextInt(5) + 1)
                  .join(' ');

              // 确保文本不包含JSON标记字符
              final cleanText = randomText.replaceAll(RegExp(r'[{}\[\]]'), '');

              // 测试提取功能
              final extractedJson = service.extractJsonFromText(cleanText);

              // 验证没有提取到JSON
              expect(
                extractedJson,
                isNull,
                reason:
                    'Should not extract JSON from non-JSON text: $cleanText',
              );
            }
          },
        );
      });

      group('属性 3: JSON格式化', () {
        test(
          '**Feature: programmer-toolbox, Property 3: JSON格式化** - 对于任何有效的JSON字符串，格式化后应该产生易读的pretty格式输出',
          () {
            // **验证：需求 1.4**

            for (int i = 0; i < 10; i++) {
              // 生成随机的有效JSON数据
              final jsonData = _generateRandomJsonObject();
              final compactJson = json.encode(jsonData);

              // 测试格式化功能
              final formattedJson = service.formatJson(compactJson);

              // 验证格式化后的JSON是有效的
              expect(
                service.isValidJson(formattedJson),
                isTrue,
                reason: 'Formatted JSON should be valid: $formattedJson',
              );

              // 验证格式化后的JSON包含原始数据
              final formattedData = json.decode(formattedJson);
              expect(
                formattedData,
                equals(jsonData),
                reason: 'Formatted JSON should preserve original data',
              );

              // 验证格式化后的JSON是易读的（包含换行符和缩进）
              expect(
                formattedJson,
                contains('\n'),
                reason:
                    'Formatted JSON should contain newlines for readability',
              );
              expect(
                formattedJson,
                contains('  '),
                reason:
                    'Formatted JSON should contain indentation for readability',
              );

              // 验证格式化后的JSON比原始JSON更长（由于添加了空白字符）
              expect(
                formattedJson.length,
                greaterThan(compactJson.length),
                reason: 'Formatted JSON should be longer than compact JSON',
              );
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 3: JSON格式化** - 对于任何有效的JSON数组，格式化后应该保持数组结构',
          () {
            for (int i = 0; i < 10; i++) {
              // 生成随机的JSON数组
              final jsonArray = _generateRandomJsonArray();
              final compactJson = json.encode(jsonArray);

              // 测试格式化功能
              final formattedJson = service.formatJson(compactJson);

              // 验证格式化后的JSON是有效的
              expect(
                service.isValidJson(formattedJson),
                isTrue,
                reason: 'Formatted JSON array should be valid: $formattedJson',
              );

              // 验证格式化后的JSON包含原始数据
              final formattedData = json.decode(formattedJson);
              expect(
                formattedData,
                equals(jsonArray),
                reason: 'Formatted JSON array should preserve original data',
              );

              // 验证数组结构被保持
              expect(
                formattedJson.trim().startsWith('['),
                isTrue,
                reason: 'Formatted JSON array should start with [',
              );
              expect(
                formattedJson.trim().endsWith(']'),
                isTrue,
                reason: 'Formatted JSON array should end with ]',
              );
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 3: JSON格式化** - 格式化操作应该是幂等的',
          () {
            for (int i = 0; i < 10; i++) {
              // 生成随机的JSON数据
              final jsonData = _generateRandomJsonObject();
              final compactJson = json.encode(jsonData);

              // 第一次格式化
              final firstFormat = service.formatJson(compactJson);

              // 第二次格式化（对已格式化的JSON再次格式化）
              final secondFormat = service.formatJson(firstFormat);

              // 验证两次格式化的结果相同（幂等性）
              expect(
                secondFormat,
                equals(firstFormat),
                reason: 'JSON formatting should be idempotent',
              );
            }
          },
        );
      });

      group('属性 5: 无效JSON错误处理', () {
        test(
          '**Feature: programmer-toolbox, Property 5: 无效JSON错误处理** - 对于任何不包含有效JSON的文本输入，应该显示适当的错误信息',
          () {
            // **验证：需求 1.6**

            for (int i = 0; i < 10; i++) {
              // 生成各种无效的JSON文本
              final invalidJsonTexts = [
                // 纯文本，不包含JSON
                faker.lorem.sentences(random.nextInt(3) + 1).join(' '),
                // 不完整的JSON对象
                '{"name": "test", "value":',
                '{"name": "test"',
                '{name: "test"}', // 缺少引号
                // 不完整的JSON数组
                '[1, 2, 3',
                '[1, 2, 3,]', // 尾随逗号
                // 语法错误的JSON
                '{"name": "test",}', // 尾随逗号
                '{"name": test}', // 值缺少引号
                '{name: "test"}', // 键缺少引号
                // 空字符串和空白字符
                '',
                '   ',
                '\n\t  \n',
              ];

              final invalidText =
                  invalidJsonTexts[random.nextInt(invalidJsonTexts.length)];

              // 测试格式化功能
              final result = service.formatJsonFromText(invalidText);

              // 验证返回失败结果
              expect(
                result.isSuccess,
                isFalse,
                reason: 'Should fail for invalid JSON: $invalidText',
              );

              // 验证包含错误信息
              expect(
                result.error,
                isNotNull,
                reason:
                    'Should provide error message for invalid JSON: $invalidText',
              );
              expect(
                result.error!.isNotEmpty,
                isTrue,
                reason:
                    'Error message should not be empty for invalid JSON: $invalidText',
              );

              // 验证没有格式化结果
              expect(
                result.formattedJson,
                isNull,
                reason:
                    'Should not provide formatted JSON for invalid input: $invalidText',
              );
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 5: 无效JSON错误处理** - 对于任何包含语法错误的JSON，应该提供具体的错误信息',
          () {
            for (int i = 0; i < 10; i++) {
              // 生成明确无效的JSON字符串
              final invalidJsonStrings = [
                // 不完整的对象
                '{"name": "test", "value":',
                '{"name": "test"',
                // 语法错误
                '{"name": "test",}', // 尾随逗号
                '{"name": test}', // 值缺少引号
                '{name: "test"}', // 键缺少引号
                // 不完整的数组
                '[1, 2, 3',
                '[1, 2, 3,]', // 尾随逗号
                // 混合错误
                '{"arr": [1, 2, 3,]}', // 数组尾随逗号
                '{"obj": {"nested":}}', // 嵌套对象值缺失
              ];

              final invalidJson =
                  invalidJsonStrings[random.nextInt(invalidJsonStrings.length)];

              // 测试格式化功能
              final result = service.formatJsonFromText(invalidJson);

              // 验证返回失败结果
              expect(
                result.isSuccess,
                isFalse,
                reason: 'Should fail for invalid JSON: $invalidJson',
              );

              // 验证包含错误信息
              expect(
                result.error,
                isNotNull,
                reason:
                    'Should provide error message for invalid JSON: $invalidJson',
              );
              expect(
                result.error!.isNotEmpty,
                isTrue,
                reason:
                    'Error message should not be empty for invalid JSON: $invalidJson',
              );
            }
          },
        );

        test(
          '**Feature: programmer-toolbox, Property 5: 无效JSON错误处理** - 错误信息应该是用户友好的',
          () {
            final invalidInputs = [
              '',
              '   ',
              'plain text without json',
              '{"invalid": json}',
              '[1, 2, 3,]',
            ];

            for (final invalidInput in invalidInputs) {
              final result = service.formatJsonFromText(invalidInput);

              // 验证错误信息是中文的（用户友好）
              expect(result.error, isNotNull);
              expect(
                result.error!,
                anyOf([
                  contains('输入文本为空'),
                  contains('输入文本不包含有效的JSON格式'),
                  contains('JSON格式化过程中发生错误'),
                ]),
                reason:
                    'Error message should be user-friendly in Chinese for input: $invalidInput',
              );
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

/// 生成随机的JSON数组
List<dynamic> _generateRandomJsonArray() {
  final faker = Faker();
  final random = Random();
  final array = <dynamic>[];

  // 添加1-10个随机元素
  final elementCount = random.nextInt(10) + 1;
  for (int i = 0; i < elementCount; i++) {
    final valueType = random.nextInt(4);

    switch (valueType) {
      case 0:
        array.add(faker.lorem.word());
        break;
      case 1:
        array.add(random.nextInt(1000));
        break;
      case 2:
        array.add(random.nextDouble() * 1000);
        break;
      case 3:
        array.add(random.nextBool());
        break;
    }
  }

  return array;
}
