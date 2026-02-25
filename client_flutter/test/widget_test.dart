import 'package:flutter_test/flutter_test.dart';

import 'package:client_flutter/main.dart';

void main() {
    testWidgets('App smoke test', (WidgetTester tester) async {
        await tester.pumpWidget(const FlyAiApp());

        expect(find.text('实时检测 Demo'), findsOneWidget);
        expect(find.text('性能 Benchmark'), findsOneWidget);
    });
}
