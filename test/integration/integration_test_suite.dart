import 'package:flutter_test/flutter_test.dart';

// Import all integration test files
import 'end_to_end_integration_test.dart' as end_to_end;
import 'comprehensive_property_integration_test.dart' as property_integration;
import 'cross_platform_compatibility_test.dart' as cross_platform;
import 'error_handling_integration_test.dart' as error_handling;
import 'comprehensive_user_scenario_property_test.dart' as user_scenario;
import 'module_integration_correctness_test.dart' as module_integration;

/// 集成测试套件
/// 
/// 这个文件组合了所有的集成测试，提供了一个统一的入口点来运行
/// 完整的端到端集成测试套件。
/// 
/// 测试覆盖范围：
/// 1. 端到端用户工作流程测试
/// 2. 综合属性集成测试
/// 3. 跨平台兼容性测试
/// 4. 错误处理集成测试
/// 5. 综合用户场景属性测试
/// 6. 模块集成正确性测试
/// 
/// 运行方式：
/// ```bash
/// flutter test test/integration/integration_test_suite.dart
/// ```
void main() {
  group('Complete Integration Test Suite', () {
    group('End-to-End Integration Tests', () {
      end_to_end.main();
    });

    group('Comprehensive Property Integration Tests', () {
      property_integration.main();
    });

    group('Cross-Platform Compatibility Tests', () {
      cross_platform.main();
    });

    group('Error Handling Integration Tests', () {
      error_handling.main();
    });

    group('Comprehensive User Scenario Property Tests', () {
      user_scenario.main();
    });

    group('Module Integration Correctness Tests', () {
      module_integration.main();
    });
  });
}