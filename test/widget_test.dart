// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:programmer_toolbox/main.dart';

void main() {
  testWidgets('App starts and shows home page', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProgrammerToolboxApp());

    // Wait for async initialization
    await tester.pumpAndSettle();

    // Verify that the app title is displayed
    expect(find.text('程序员百宝箱'), findsOneWidget);
    
    // Verify that the welcome text is displayed
    expect(find.text('欢迎使用程序员百宝箱'), findsOneWidget);
    
    // Verify that module cards are displayed
    expect(find.text('JSON格式化'), findsOneWidget);
    expect(find.text('ADB管理'), findsOneWidget);
  });
}
