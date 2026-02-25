import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/providers.dart';

/// 应用启动入口。
///
/// 初始化 SharedPreferences 后通过 ProviderScope.overrides 注入，
/// 确保 TokenStorage 等依赖在首帧渲染前就绑。
void main() async {
    WidgetsFlutterBinding.ensureInitialized();
    final prefs = await SharedPreferences.getInstance();
    runApp(
        ProviderScope(
            overrides: [
                sharedPreferencesProvider.overrideWithValue(prefs),
            ],
            child: const FlyAiApp(),
        ),
    );
}
