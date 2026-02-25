import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import 'notification_settings_page.dart';

/// 设置页面。
///
/// 提供通知设置、存储管理和关于信息的入口。
class SettingsPage extends StatelessWidget {
    const SettingsPage({super.key});

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(title: const Text('设置')),
            body: ListView(
                children: [
                    ListTile(
                        leading: const Icon(Icons.notifications_outlined),
                        title: const Text('通知设置'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                    builder: (_) =>
                                        const NotificationSettingsPage(),
                                ),
                            );
                        },
                    ),
                    const Divider(height: 1),
                    ListTile(
                        leading: const Icon(Icons.storage_outlined),
                        title: const Text('存储管理'),
                        subtitle: const Text(
                            '已使用 156 MB / ${AppConfig.maxLocalStorageMB} MB',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text('存储管理功能开发中…'),
                                ),
                            );
                        },
                    ),
                    const Divider(height: 1),
                    ListTile(
                        leading: const Icon(Icons.info_outline),
                        title: const Text('关于'),
                        subtitle: const Text('${AppConfig.appName} v1.0.0'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                            showAboutDialog(
                                context: context,
                                applicationName: AppConfig.appName,
                                applicationVersion: 'v1.0.0',
                                applicationLegalese: '© 2026 FlyAI Team',
                            );
                        },
                    ),
                ],
            ),
        );
    }
}
