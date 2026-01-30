import 'package:flutter_test/flutter_test.dart';
import 'package:programmer_toolbox/core/utils/json_utils.dart';

void main() {
  group('JsonUtils', () {
    group('isValidJson', () {
      test('should return true for valid JSON object', () {
        const validJson = '{"name": "test", "value": 123}';
        expect(JsonUtils.isValidJson(validJson), isTrue);
      });

      test('should return true for valid JSON array', () {
        const validJson = '[1, 2, 3, "test"]';
        expect(JsonUtils.isValidJson(validJson), isTrue);
      });

      test('should return false for invalid JSON', () {
        const invalidJson = '{"name": "test", "value":}';
        expect(JsonUtils.isValidJson(invalidJson), isFalse);
      });

      test('should return false for empty string', () {
        expect(JsonUtils.isValidJson(''), isFalse);
      });
    });

    group('formatJson', () {
      test('should format JSON with default indentation', () {
        const input = '{"name":"test","value":123}';
        const expected = '{\n  "name": "test",\n  "value": 123\n}';
        expect(JsonUtils.formatJson(input), equals(expected));
      });

      test('should format JSON with custom indentation', () {
        const input = '{"name":"test"}';
        const expected = '{\n    "name": "test"\n}';
        expect(JsonUtils.formatJson(input, indent: 4), equals(expected));
      });

      test('should throw FormatException for invalid JSON', () {
        const invalidJson = '{"name": "test",}';
        expect(() => JsonUtils.formatJson(invalidJson), throwsFormatException);
      });
    });

    group('extractJsonFromText', () {
      test('should extract JSON object from mixed text', () {
        const text = 'Some text before {"name": "test", "value": 123} some text after';
        const expected = '{"name": "test", "value": 123}';
        expect(JsonUtils.extractJsonFromText(text), equals(expected));
      });

      test('should extract JSON array from mixed text', () {
        const text = 'Response: [1, 2, 3] end';
        const expected = '[1, 2, 3]';
        expect(JsonUtils.extractJsonFromText(text), equals(expected));
      });

      test('should return original text if it is valid JSON', () {
        const validJson = '{"name": "test"}';
        expect(JsonUtils.extractJsonFromText(validJson), equals(validJson));
      });

      test('should return null for text without JSON', () {
        const text = 'This is just plain text without any JSON';
        expect(JsonUtils.extractJsonFromText(text), isNull);
      });

      test('should return null for empty string', () {
        expect(JsonUtils.extractJsonFromText(''), isNull);
      });

      test('should handle nested JSON objects', () {
        const text = 'Data: {"user": {"name": "test", "age": 25}, "active": true} done';
        const expected = '{"user": {"name": "test", "age": 25}, "active": true}';
        expect(JsonUtils.extractJsonFromText(text), equals(expected));
      });
    });

    group('compactJson', () {
      test('should remove unnecessary whitespace', () {
        const input = '{\n  "name": "test",\n  "value": 123\n}';
        const expected = '{"name":"test","value":123}';
        expect(JsonUtils.compactJson(input), equals(expected));
      });

      test('should throw FormatException for invalid JSON', () {
        const invalidJson = '{"name": "test",}';
        expect(() => JsonUtils.compactJson(invalidJson), throwsFormatException);
      });
    });
  });
}