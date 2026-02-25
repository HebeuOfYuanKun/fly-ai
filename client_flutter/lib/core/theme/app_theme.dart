import 'package:flutter/material.dart';

/// 应用主题配置，提供 Material 3 的亮色和暗色主题。
class AppTheme {
    static const _seedColor = Color(0xFF1565C0);

    /// 亮色主题
    static final ThemeData light = ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
            seedColor: _seedColor,
            brightness: Brightness.light,
        ),
        cardTheme: const CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
        ),
        appBarTheme: const AppBarTheme(centerTitle: true),
    );

    /// 暗色主题
    static final ThemeData dark = ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
            seedColor: _seedColor,
            brightness: Brightness.dark,
        ),
        cardTheme: const CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
        ),
        appBarTheme: const AppBarTheme(centerTitle: true),
    );
}
