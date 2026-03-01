import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/providers.dart';
import 'notification_settings_page.dart';

/// 设置页面。
///
/// 提供用户信息展示、通知设置、存储管理和关于信息的入口。
class SettingsPage extends ConsumerWidget {
    const SettingsPage({super.key});

    Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
        final confirmed = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
                title: const Text('退出登录'),
                content: const Text('确定要退出登录吗？'),
                actions: [
                    TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('取消'),
                    ),
                    FilledButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('退出'),
                    ),
                ],
            ),
        );

        if (confirmed == true && context.mounted) {
            try {
                final authRepo = ref.read(authRepositoryProvider);
                await authRepo.logout();
                // 清除用户信息状态
                ref.read(userProfileProvider.notifier).clear();
                if (context.mounted) {
                    context.go('/login');
                }
            } catch (e) {
                if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text('退出登录失败：$e'),
                            backgroundColor: Colors.red,
                        ),
                    );
                }
            }
        }
    }

    @override
    Widget build(BuildContext context, WidgetRef ref) {
        final userProfile = ref.watch(userProfileProvider);
        final theme = Theme.of(context);

        return Scaffold(
            appBar: AppBar(title: const Text('设置')),
            body: ListView(
                children: [
                    // 用户信息卡片
                    if (userProfile != null)
                        Card(
                            margin: const EdgeInsets.all(16),
                            child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                    children: [
                                        CircleAvatar(
                                            radius: 32,
                                            backgroundColor:
                                                theme.colorScheme.primaryContainer,
                                            backgroundImage: userProfile.avatarUrl != null
                                                ? NetworkImage(userProfile.avatarUrl!)
                                                : null,
                                            child: userProfile.avatarUrl == null
                                                ? Text(
                                                    userProfile.nickname.isNotEmpty
                                                        ? userProfile.nickname[0]
                                                        : 'U',
                                                    style: TextStyle(
                                                        fontSize: 24,
                                                        color: theme.colorScheme
                                                            .onPrimaryContainer,
                                                    ),
                                                )
                                                : null,
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                            child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                    Text(
                                                        userProfile.nickname,
                                                        style: theme.textTheme.titleLarge
                                                            ?.copyWith(
                                                            fontWeight: FontWeight.bold,
                                                        ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                        userProfile.isAdmin ? '管理员' : '操作员',
                                                        style: theme.textTheme.bodyMedium
                                                            ?.copyWith(
                                                            color: theme.colorScheme
                                                                .onSurfaceVariant,
                                                        ),
                                                    ),
                                                ],
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                    // 设置选项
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
                    const SizedBox(height: 24),
                    // 退出登录按钮
                    Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: FilledButton.icon(
                            onPressed: () => _handleLogout(context, ref),
                            icon: const Icon(Icons.logout),
                            label: const Text('退出登录'),
                            style: FilledButton.styleFrom(
                                backgroundColor: theme.colorScheme.error,
                                foregroundColor: theme.colorScheme.onError,
                            ),
                        ),
                    ),
                    const SizedBox(height: 16),
                ],
            ),
        );
    }
}
