import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// 主应用 Shell，包含底部导航栏。
///
/// 使用 Material 3 NavigationBar 实现四个主要 Tab：
/// 首页、设备、预警、我的。通过 GoRouter 的当前路径
/// 确定选中索引，点击时跳转到对应路由。
class MainShell extends StatelessWidget {
    final Widget child;

    const MainShell({super.key, required this.child});

    static const _tabs = [
        (path: '/home', icon: Icons.home_outlined, selectedIcon: Icons.home, label: '首页'),
        (path: '/devices', icon: Icons.devices_outlined, selectedIcon: Icons.devices, label: '设备'),
        (path: '/alerts', icon: Icons.warning_amber_outlined, selectedIcon: Icons.warning_amber, label: '预警'),
        (path: '/profile', icon: Icons.person_outlined, selectedIcon: Icons.person, label: '我的'),
    ];

    int _currentIndex(BuildContext context) {
        final location = GoRouterState.of(context).uri.path;
        for (int i = 0; i < _tabs.length; i++) {
            if (location.startsWith(_tabs[i].path)) return i;
        }
        return 0;
    }

    @override
    Widget build(BuildContext context) {
        final selectedIndex = _currentIndex(context);

        return Scaffold(
            body: child,
            bottomNavigationBar: NavigationBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: (index) {
                    context.go(_tabs[index].path);
                },
                destinations: _tabs
                    .map((tab) => NavigationDestination(
                        icon: Icon(tab.icon),
                        selectedIcon: Icon(tab.selectedIcon),
                        label: tab.label,
                    ))
                    .toList(),
            ),
        );
    }
}
