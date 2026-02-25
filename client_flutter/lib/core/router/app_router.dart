import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/login_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/detection/presentation/detection_page.dart';
import '../../features/alert/presentation/alert_list_page.dart';

/// 创建应用路由配置。
GoRouter createRouter() {
    return GoRouter(
        initialLocation: '/login',
        routes: [
            GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
            GoRoute(path: '/home', builder: (_, __) => const HomePage()),
            GoRoute(
                path: '/detection',
                builder: (_, __) => const DetectionPage(),
            ),
            GoRoute(
                path: '/alerts',
                builder: (_, __) => const AlertListPage(),
            ),
        ],
    );
}
