import 'package:flutter_test/flutter_test.dart';

import 'package:client_flutter/app.dart';

void main() {
    testWidgets('应用冒烟测试', (WidgetTester tester) async {
        await tester.pumpWidget(const FlyAiApp());
        await tester.pumpAndSettle();

        expect(find.text('登录'), findsWidgets);
    });
}
