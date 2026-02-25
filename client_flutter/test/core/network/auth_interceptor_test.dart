import 'package:flutter_test/flutter_test.dart';
import 'package:client_flutter/core/network/auth_interceptor.dart';

void main() {
  group('TokenStorage', () {
    late TokenStorage storage;
    setUp(() => storage = TokenStorage());

    test('初始状态 token 为 null', () {
      expect(storage.accessToken, isNull);
    });

    test('保存和读取 token', () {
      storage.setToken('test_token_123');
      expect(storage.accessToken, 'test_token_123');
    });

    test('清除 token', () {
      storage.setToken('test_token_123');
      storage.clear();
      expect(storage.accessToken, isNull);
    });

    test('hasToken 正确反映状态', () {
      expect(storage.hasToken, isFalse);
      storage.setToken('token');
      expect(storage.hasToken, isTrue);
      storage.clear();
      expect(storage.hasToken, isFalse);
    });
  });
}
