import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../network/auth_interceptor.dart';
import '../../features/alert/presentation/alert_list_page.dart';
import '../../features/auth/presentation/login_page.dart';
import '../../features/detection/presentation/detection_page.dart';
import '../../features/device/presentation/device_list_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/home/presentation/main_shell.dart';
import '../../features/mission/presentation/mission_list_page.dart';
import '../../features/model_marketplace/presentation/marketplace_page.dart';
import '../../features/model_marketplace/presentation/model_upload_page.dart';
import '../../features/model_marketplace/presentation/my_models_page.dart';
import '../../features/report/presentation/report_list_page.dart';
import '../../features/settings/presentation/notification_settings_page.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../../features/template/presentation/template_list_page.dart';

/// 全局导航 Key，用于 ShellRoute 嵌套导航。
final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

/// 创建应用路由配置。
///
/// 使用 ShellRoute 实现底部导航栏页面（首页/设备/预警/我的），
/// 其余页面作为独立路由不含底部导航栏。
/// [tokenStorage] 用于判断登录状态，实现路由认证守卫。
GoRouter createRouter(TokenStorage tokenStorage) {
    return GoRouter(
        navigatorKey: _rootNavigatorKey,
        initialLocation: '/login',
        redirect: (context, state) {
            final isLoggedIn = tokenStorage.hasToken;
            final isLoginRoute = state.uri.path == '/login';
            if (!isLoggedIn && !isLoginRoute) return '/login';
            if (isLoggedIn && isLoginRoute) return '/home';
            return null;
        },
        routes: [
            GoRoute(
                path: '/login',
                builder: (_, __) => const LoginPage(),
            ),
            ShellRoute(
                navigatorKey: _shellNavigatorKey,
                builder: (_, __, child) => MainShell(child: child),
                routes: [
                    GoRoute(
                        path: '/home',
                        builder: (_, __) => const HomePage(),
                    ),
                    GoRoute(
                        path: '/devices',
                        builder: (_, __) => const DeviceListPage(),
                    ),
                    GoRoute(
                        path: '/alerts',
                        builder: (_, __) => const AlertListPage(),
                    ),
                    GoRoute(
                        path: '/profile',
                        builder: (_, __) => const SettingsPage(),
                    ),
                ],
            ),
            GoRoute(
                path: '/detection',
                builder: (_, state) {
                    final deviceId = int.tryParse(
                        state.uri.queryParameters['deviceId'] ?? '',
                    );
                    final deviceName =
                        state.uri.queryParameters['deviceName'];
                    return DetectionPage(
                        preselectedDeviceId: deviceId,
                        preselectedDeviceName: deviceName,
                    );
                },
            ),
            GoRoute(
                path: '/marketplace',
                builder: (_, __) => const MarketplacePage(),
            ),
            GoRoute(
                path: '/my-models',
                builder: (_, __) => const MyModelsPage(),
            ),
            GoRoute(
                path: '/upload-model',
                builder: (_, __) => const ModelUploadPage(),
            ),
            GoRoute(
                path: '/templates',
                builder: (_, __) => const TemplateListPage(),
            ),
            GoRoute(
                path: '/missions',
                builder: (_, __) => const MissionListPage(),
            ),
            GoRoute(
                path: '/reports',
                builder: (_, __) => const ReportListPage(),
            ),
            GoRoute(
                path: '/notification-settings',
                builder: (_, __) => const NotificationSettingsPage(),
            ),
        ],
    );
}
