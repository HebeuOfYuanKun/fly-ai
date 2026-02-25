import 'package:flutter_test/flutter_test.dart';

import 'package:client_flutter/sync/storage_cleaner.dart';

void main() {
    group('CleanupResult', () {
        test('empty result has zero values', () {
            final result = CleanupResult.empty();
            expect(result.filesDeleted, 0);
            expect(result.freedMB, 0);
            expect(result.limitExceeded, isFalse);
        });

        test('custom result stores values correctly', () {
            const result = CleanupResult(
                filesDeleted: 5,
                freedMB: 100,
                limitExceeded: true,
            );
            expect(result.filesDeleted, 5);
            expect(result.freedMB, 100);
            expect(result.limitExceeded, isTrue);
        });

        test('limitExceeded defaults to false', () {
            const result = CleanupResult(filesDeleted: 1, freedMB: 10);
            expect(result.limitExceeded, isFalse);
        });
    });

    group('StorageCleaner constants', () {
        test('snapshot retention is 24 hours', () {
            expect(StorageCleaner.snapshotRetention.inHours, 24);
        });

        test('video retention is 6 hours', () {
            expect(StorageCleaner.videoRetention.inHours, 6);
        });

        test('max storage is 1024 MB', () {
            expect(StorageCleaner.maxStorageMB, 1024);
        });
    });
}
