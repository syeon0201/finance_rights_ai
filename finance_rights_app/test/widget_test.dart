// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:finance_rights_app/main.dart';

void main() {
  testWidgets('Finance Rights App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const FinanceRightsApp());

    // Verify that the app title is displayed
    expect(find.text('금융권리보호 AI'), findsOneWidget);
    
    // Verify that main features are displayed
    expect(find.text('AI 상담'), findsOneWidget);
    expect(find.text('마이데이터'), findsOneWidget);
    expect(find.text('재무분석'), findsOneWidget);
    expect(find.text('도움말'), findsOneWidget);
  });
}
