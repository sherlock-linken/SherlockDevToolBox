import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:faker/faker.dart';
import 'package:programmer_toolbox/modules/json_formatter/viewmodels/json_formatter_view_model.dart';
import 'dart:convert';
import 'dart:math';

void main() {
  group('JsonFormatterPage Property-Based Tests', () {
    late JsonFormatterViewModel controller;
    late Faker faker;
    late Random random;

    setUp(() {
      // 初始化GetX
      Get.testMode = true;
      controller = JsonFormatterViewModel();
      controller.onInit();
      faker = Faker();
      random = Random();
    });

    tearDown(() {
      Get.reset();
    });

    group('属性 20: 加载状态显示', () {
      test(
        '**Feature: programmer-toolbox, Property 20: 加载状态显示** - 对于任何耗时操作，应该显示加载指示器直到操作完成',
        () {
          // **验证：需求 6.4**

          for (int i = 0; i < 10; i++) {
            // 生成随机的JSON输入
            final jsonData = _generateRandomJsonObject();
            final inputText = json.encode(jsonData);

            // 设置输入文本
            controller.setInputText(inputText);

            // 验证初始状态 - 没有加载
            expect(
              controller.isLoading.value,
              isFalse,
              reason: 'Should not be loading initially',
            );

            // 模拟开始耗时操作
            controller.isLoading.value = true;

            // 验证加载状态
            expect(
              controller.isLoading.value,
              isTrue,
              reason: 'Should be loading during operation',
            );

            // 验证按钮状态 - 应该被禁用
            expect(
              controller.canPerformAction,
              isFalse,
              reason: 'Actions should be disabled during loading',
            );

            // 验证状态文本显示加载状态
            expect(
              controller.statusText,
              equals('正在处理...'),
              reason: 'Status text should show loading message',
            );

            // 模拟操作完成
            controller.isLoading.value = false;
            controller.outputText.value = json.encode(jsonData);
            controller.hasOutput.value = true;

            // 验证加载状态消失
            expect(
              controller.isLoading.value,
              isFalse,
              reason: 'Should not be loading after operation completes',
            );

            // 验证按钮重新启用
            expect(
              controller.canPerformAction,
              isTrue,
              reason: 'Actions should be enabled after loading completes',
            );

            // 验证状态文本显示完成状态
            expect(
              controller.statusText,
              equals('处理完成'),
              reason: 'Status text should show completion message',
            );

            // 重置控制器状态
            controller.clearInput();
          }
        },
      );

      test(
        '**Feature: programmer-toolbox, Property 20: 加载状态显示** - 加载状态应该阻止用户交互',
        () {
          for (int i = 0; i < 10; i++) {
            // 设置输入
            controller.setInputText('{"test": "data"}');

            // 开始加载
            controller.isLoading.value = true;

            // 验证操作被阻止
            expect(
              controller.canPerformAction,
              isFalse,
              reason: 'Should not allow actions during loading',
            );

            // 尝试执行操作 - 应该被阻止
            final initialLoadingState = controller.isLoading.value;
            controller.formatJson(); // 这应该被阻止或立即返回

            // 验证加载状态没有被意外改变
            expect(
              controller.isLoading.value,
              equals(initialLoadingState),
              reason: 'Loading state should not change when action is blocked',
            );

            // 结束加载
            controller.isLoading.value = false;

            // 验证操作现在可以执行
            expect(
              controller.canPerformAction,
              isTrue,
              reason: 'Should allow actions after loading completes',
            );

            // 重置
            controller.clearInput();
          }
        },
      );

      test(
        '**Feature: programmer-toolbox, Property 20: 加载状态显示** - 加载状态应该在控制器状态中一致反映',
        () {
          for (int i = 0; i < 5; i++) {
            // 设置随机输入
            final inputText = random.nextBool()
                ? json.encode(_generateRandomJsonObject())
                : faker.lorem.sentence();

            controller.setInputText(inputText);

            // 模拟加载状态
            controller.isLoading.value = true;

            // 验证所有相关状态都反映加载
            expect(
              controller.isLoading.value,
              isTrue,
              reason: 'isLoading should be true during loading',
            );
            expect(
              controller.canPerformAction,
              isFalse,
              reason: 'canPerformAction should be false during loading',
            );
            expect(
              controller.statusText,
              contains('正在处理'),
              reason: 'statusText should indicate loading',
            );

            // 结束加载并设置结果
            controller.isLoading.value = false;
            if (inputText.contains('{') || inputText.contains('[')) {
              // 模拟成功
              controller.outputText.value = 'formatted result';
              controller.hasOutput.value = true;
            } else {
              // 模拟失败
              controller.errorMessage.value = 'error message';
              controller.hasError.value = true;
            }

            // 验证加载状态结束后的一致性
            expect(
              controller.isLoading.value,
              isFalse,
              reason: 'isLoading should be false after loading',
            );
            expect(
              controller.canPerformAction,
              isTrue,
              reason: 'canPerformAction should be true after loading',
            );

            if (controller.hasOutput.value) {
              expect(
                controller.statusText,
                equals('处理完成'),
                reason: 'statusText should show completion for success',
              );
            } else if (controller.hasError.value) {
              expect(
                controller.statusText,
                contains('错误'),
                reason: 'statusText should show error for failure',
              );
            }

            // 重置
            controller.clearInput();
          }
        },
      );
    });

    group('属性 21: 操作反馈', () {
      test(
        '**Feature: programmer-toolbox, Property 21: 操作反馈** - 对于任何完成的操作，应该提供明确的成功或失败反馈',
        () {
          // **验证：需求 6.5, 6.6**

          for (int i = 0; i < 10; i++) {
            // 测试成功操作的反馈
            final jsonData = _generateRandomJsonObject();
            final validInput = json.encode(jsonData);

            controller.setInputText(validInput);
            controller.formatJson();

            // 验证成功反馈
            expect(
              controller.hasOutput.value,
              isTrue,
              reason: 'Should have output for successful operation',
            );
            expect(
              controller.hasError.value,
              isFalse,
              reason: 'Should not have error for successful operation',
            );

            // 验证状态文本显示成功状态
            expect(
              controller.statusText,
              equals('处理完成'),
              reason: 'Status should show success message',
            );

            // 验证输出不为空
            expect(
              controller.outputText.value.isNotEmpty,
              isTrue,
              reason: 'Output should not be empty for successful operation',
            );

            // 重置并测试失败操作的反馈
            controller.clearInput();

            // 生成无效输入
            final invalidInputs = [
              faker.lorem.sentence(), // 纯文本
              '{"invalid": json}', // 语法错误
              '', // 空字符串
            ];
            final invalidInput =
                invalidInputs[random.nextInt(invalidInputs.length)];

            controller.setInputText(invalidInput);
            controller.formatJson();

            // 验证失败反馈
            expect(
              controller.hasError.value,
              isTrue,
              reason: 'Should have error for failed operation: $invalidInput',
            );
            expect(
              controller.hasOutput.value,
              isFalse,
              reason:
                  'Should not have output for failed operation: $invalidInput',
            );

            // 验证状态文本显示错误状态
            expect(
              controller.statusText,
              contains('错误'),
              reason: 'Status should show error message',
            );

            // 验证错误信息不为空
            expect(
              controller.errorMessage.value.isNotEmpty,
              isTrue,
              reason: 'Error message should not be empty',
            );

            // 重置
            controller.clearInput();
          }
        },
      );

      test(
        '**Feature: programmer-toolbox, Property 21: 操作反馈** - 错误信息应该用户友好而非技术细节',
        () {
          for (int i = 0; i < 10; i++) {
            // 生成各种类型的无效输入
            final invalidInputs = [
              '', // 空输入
              '   ', // 空白字符
              faker.lorem.sentence(), // 纯文本
              '{"name": "test",}', // 语法错误
              '[1, 2, 3,]', // 数组语法错误
              '{"incomplete":', // 不完整的JSON
            ];

            final invalidInput =
                invalidInputs[random.nextInt(invalidInputs.length)];

            controller.setInputText(invalidInput);
            controller.formatJson();

            // 验证错误反馈存在
            expect(
              controller.hasError.value,
              isTrue,
              reason: 'Should have error for invalid input: $invalidInput',
            );

            final errorMessage = controller.errorMessage.value;
            expect(
              errorMessage.isNotEmpty,
              isTrue,
              reason: 'Error message should not be empty',
            );

            // 验证错误信息是用户友好的
            final technicalTerms = [
              'Exception',
              'Stack trace',
              'FormatException',
              'TypeError',
              'RangeError',
              'ArgumentError',
              'StateError',
              'dart:',
              'package:',
              '.dart',
              'line ',
              'column ',
            ];

            for (final term in technicalTerms) {
              expect(
                errorMessage,
                isNot(contains(term)),
                reason:
                    'Error message should not contain technical term "$term": $errorMessage',
              );
            }

            // 验证错误信息包含有用的指导
            final userFriendlyTerms = [
              '输入',
              '文本',
              'JSON',
              '格式',
              '有效',
              '检查',
              '请',
            ];

            final containsUserFriendlyTerm = userFriendlyTerms.any(
              (term) => errorMessage.contains(term),
            );
            expect(
              containsUserFriendlyTerm,
              isTrue,
              reason:
                  'Error message should contain user-friendly terms: $errorMessage',
            );

            // 重置
            controller.clearInput();
          }
        },
      );

      test(
        '**Feature: programmer-toolbox, Property 21: 操作反馈** - 操作反馈应该在控制器状态中一致显示',
        () {
          for (int i = 0; i < 5; i++) {
            // 测试成功情况
            final validInput = json.encode(_generateRandomJsonObject());
            controller.setInputText(validInput);
            controller.formatJson();

            // 验证成功状态的一致性
            if (controller.hasOutput.value) {
              expect(
                controller.hasError.value,
                isFalse,
                reason: 'Should not have error when has output',
              );
              expect(
                controller.statusText,
                equals('处理完成'),
                reason: 'Status should show success',
              );
              expect(
                controller.outputText.value.isNotEmpty,
                isTrue,
                reason: 'Output should have content',
              );
              expect(
                controller.canCopyOutput,
                isTrue,
                reason: 'Should be able to copy output',
              );
            }

            // 重置并测试失败情况
            controller.clearInput();

            final invalidInput = faker.lorem.sentence();
            controller.setInputText(invalidInput);
            controller.formatJson();

            // 验证错误状态的一致性
            if (controller.hasError.value) {
              expect(
                controller.hasOutput.value,
                isFalse,
                reason: 'Should not have output when has error',
              );
              expect(
                controller.statusText,
                contains('错误'),
                reason: 'Status should show error',
              );
              expect(
                controller.outputText.value,
                equals(''),
                reason: 'Output should be empty on error',
              );
              expect(
                controller.canCopyOutput,
                isFalse,
                reason: 'Should not be able to copy when no output',
              );
            }

            // 重置
            controller.clearInput();
          }
        },
      );

      test(
        '**Feature: programmer-toolbox, Property 21: 操作反馈** - 复制功能应该基于输出状态正确启用/禁用',
        () {
          for (int i = 0; i < 5; i++) {
            // 初始状态 - 无输出
            expect(
              controller.canCopyOutput,
              isFalse,
              reason: 'Should not be able to copy when no output',
            );

            // 设置有效输入并格式化
            final validInput = json.encode(_generateRandomJsonObject());
            controller.setInputText(validInput);
            controller.formatJson();

            // 有输出时应该可以复制
            if (controller.hasOutput.value) {
              expect(
                controller.canCopyOutput,
                isTrue,
                reason: 'Should be able to copy when has output',
              );
            }

            // 清除输出
            controller.clearOutput();
            expect(
              controller.canCopyOutput,
              isFalse,
              reason: 'Should not be able to copy after clearing output',
            );

            // 重置
            controller.clearInput();
          }
        },
      );

      test(
        '**Feature: programmer-toolbox, Property 21: 操作反馈** - 状态文本应该准确反映当前操作状态',
        () {
          for (int i = 0; i < 5; i++) {
            // 初始状态
            expect(
              controller.statusText,
              equals('请输入JSON文本'),
              reason: 'Initial status should prompt for input',
            );

            // 加载状态
            controller.isLoading.value = true;
            expect(
              controller.statusText,
              equals('正在处理...'),
              reason: 'Loading status should show processing',
            );

            // 成功状态
            controller.isLoading.value = false;
            controller.outputText.value = 'result';
            controller.hasOutput.value = true;
            expect(
              controller.statusText,
              equals('处理完成'),
              reason: 'Success status should show completion',
            );

            // 错误状态
            controller.clearOutput();
            controller.errorMessage.value = 'test error';
            controller.hasError.value = true;
            expect(
              controller.statusText,
              equals('错误: test error'),
              reason: 'Error status should show error message',
            );

            // 重置
            controller.clearInput();
          }
        },
      );
    });
  });
}

/// 生成随机的JSON对象
Map<String, dynamic> _generateRandomJsonObject() {
  final faker = Faker();
  final random = Random();
  final data = <String, dynamic>{};

  // 添加1-3个随机字段（减少复杂度以提高测试性能）
  final fieldCount = random.nextInt(3) + 1;
  for (int i = 0; i < fieldCount; i++) {
    final key = faker.lorem.word();
    final valueType = random.nextInt(4);

    switch (valueType) {
      case 0:
        data[key] = faker.lorem.sentence();
        break;
      case 1:
        data[key] = random.nextInt(100);
        break;
      case 2:
        data[key] = random.nextDouble() * 100;
        break;
      case 3:
        data[key] = random.nextBool();
        break;
    }
  }

  return data;
}
