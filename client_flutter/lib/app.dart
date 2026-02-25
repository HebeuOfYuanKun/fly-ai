import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

/// FlyAI 应用根组件，集成 Riverpod、GoRouter 和 Material 3 主题。
class FlyAiApp extends StatelessWidget {
    const FlyAiApp({super.key});

    @override
    Widget build(BuildContext context) {
        final router = createRouter();
        return ProviderScope(
            child: MaterialApp.router(
                title: 'FlyAI',
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                routerConfig: router,
            ),
        );
    }
}
