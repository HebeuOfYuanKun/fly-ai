import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:client_flutter/core/network/auth_interceptor.dart';

void main() {
  group('TokenStorage', () {
    late TokenStorage storage;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      storage = TokenStorage(prefs);
    });

    test('初始状态 token 为 null', () {
      expect(storage.accessToken, isNull);
    });

    test('保存和读取 token', () async {
      await storage.setToken('test_token_123');
      expect(storage.accessToken, 'test_token_123');
    });

    test('清除 token', () async {
      await storage.setToken('test_token_123');
      await storage.clear();
      expect(storage.accessToken, isNull);
    });

    test('hasToken 正确反映状态', () async {
      expect(storage.hasToken, isFalse);
      await storage.setToken('token');
      expect(storage.hasToken, isTrue);
      await storage.clear();
      expect(storage.hasToken, isFalse);
    });
  });
}
