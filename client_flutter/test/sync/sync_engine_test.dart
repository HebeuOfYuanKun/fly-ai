import 'package:flutter_test/flutter_test.dart';

import 'package:client_flutter/sync/sync_engine.dart';

void main() {
    group('RetryPolicy', () {
        const policy = RetryPolicy(maxRetries: 10);

        test('退避延迟依次为 5, 15, 45, 120, 300 秒', () {
            expect(policy.getDelay(0), const Duration(seconds: 5));
            expect(policy.getDelay(1), const Duration(seconds: 15));
            expect(policy.getDelay(2), const Duration(seconds: 45));
            expect(policy.getDelay(3), const Duration(seconds: 120));
            expect(policy.getDelay(4), const Duration(seconds: 300));
        });

        test('超过 delays 列表长度后延迟固定在 300 秒', () {
            expect(policy.getDelay(5), const Duration(seconds: 300));
            expect(policy.getDelay(6), const Duration(seconds: 300));
            expect(policy.getDelay(9), const Duration(seconds: 300));
        });

        test('超过 maxRetries 时返回 null', () {
            expect(policy.getDelay(10), isNull);
            expect(policy.getDelay(11), isNull);
            expect(policy.getDelay(100), isNull);
        });

        test('自定义 maxRetries', () {
            const custom = RetryPolicy(maxRetries: 3);
            expect(custom.getDelay(0), const Duration(seconds: 5));
            expect(custom.getDelay(2), const Duration(seconds: 45));
            expect(custom.getDelay(3), isNull);
        });
    });
}
