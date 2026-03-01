import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers.dart';
import 'core/theme/app_theme.dart';

/// FlyAI 应用根组件，集成 Riverpod、GoRouter 和 Material 3 主题。
///
/// 通过 [routerProvider] 获取全局唯一的 GoRouter 实例，
/// 避免在 build 中重复创建导致导航状态丢失。
class FlyAiApp extends ConsumerWidget {
    const FlyAiApp({super.key});

    @override
    Widget build(BuildContext context, WidgetRef ref) {
        final router = ref.watch(routerProvider);
        return MaterialApp.router(
            title: 'AI检测系统',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            routerConfig: router,
        );
    }
}
