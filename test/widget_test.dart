import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m/main.dart';

void main() {
  testWidgets('App builds successfully', (WidgetTester tester) async {
    // نحاول تشغيل التطبيق الرئيسي (MyApp)
    await tester.pumpWidget(const MaliApp());

    // التحقق إن واجهة التطبيق ظهرت بدون أخطاء
    expect(find.byType(MaterialApp), findsOneWidget);

    // ممكن تضيفي تحقق بسيط مثل وجود عنصر محدد في أول شاشة:
    // expect(find.text('Welcome'), findsOneWidget);
  });
}
