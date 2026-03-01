import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/providers.dart';
import 'edit_profile_page.dart';
import 'notification_settings_page.dart';

/// "我的"页面。
///
/// 顶部展示个人头像和资料信息（从后端 /auth/profile 获取），
/// 下方提供通知设置、存储管理、关于等功能入口，底部显示退出登录按钮。
class SettingsPage extends ConsumerStatefulWidget {
    const SettingsPage({super.key});

    @override
    ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
    Map<String, dynamic>? _profile;
    bool _isLoading = true;

    @override
    void initState() {
        super.initState();
        _loadProfile();
    }

    Future<void> _loadProfile() async {
        final authRepo = ref.read(authRepositoryProvider);
        final profile = await authRepo.getProfile();
        if (mounted) {
            setState(() {
                _profile = profile;
                _isLoading = false;
            });
        }
    }

    Future<void> _handleLogout() async {
        final confirmed = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
                title: const Text('退出登录'),
                content: const Text('确定要退出当前账号吗？'),
                actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('取消'),
                    ),
                    FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('确定'),
                    ),
                ],
            ),
        );
        if (confirmed != true || !mounted) return;

        final authRepo = ref.read(authRepositoryProvider);
        await authRepo.logout();
        if (mounted) {
            final router = ref.read(routerProvider);
            router.go('/login');
        }
    }

    String _roleName(int? role) {
        switch (role) {
            case 0:
                return '普通用户';
            case 1:
                return '管理员';
            case 2:
                return '超级管理员';
            default:
                return '检测员';
        }
    }

    @override
    Widget build(BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
            appBar: AppBar(title: const Text('我的')),
            body: ListView(
                children: [
                    _buildProfileCard(context, colorScheme),
                    const SizedBox(height: 8),
                    _buildMenuSection(context),
                    const SizedBox(height: 24),
                    Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: OutlinedButton.icon(
                            onPressed: _handleLogout,
                            icon: const Icon(Icons.logout, color: Colors.red),
                            label: const Text(
                                '退出登录',
                                style: TextStyle(color: Colors.red),
                            ),
                            style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.red),
                                minimumSize: const Size.fromHeight(48),
                            ),
                        ),
                    ),
                    const SizedBox(height: 32),
                ],
            ),
        );
    }

    Widget _buildProfileCard(BuildContext context, ColorScheme colorScheme) {
        if (_isLoading) {
            return const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
            );
        }

        final nickname = _profile?['nickname'] as String? ?? '未设置昵称';
        final email = _profile?['email'] as String? ?? '';
        final phone = _profile?['phone'] as String? ?? '';
        final avatarUrl = _profile?['avatar_url'] as String?;
        final role = _profile?['role'] as int?;
        final contactInfo = email.isNotEmpty ? email : phone;

        return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                gradient: LinearGradient(
                    colors: [
                        colorScheme.primary,
                        colorScheme.primary.withValues(alpha: 0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                ),
            ),
            child: SafeArea(
                bottom: false,
                child: Row(
                    children: [
                        CircleAvatar(
                            radius: 36,
                            backgroundColor: Colors.white24,
                            backgroundImage: avatarUrl != null &&
                                    avatarUrl.isNotEmpty
                                ? NetworkImage(avatarUrl)
                                : null,
                            child: avatarUrl == null || avatarUrl.isEmpty
                                ? Text(
                                    nickname.isNotEmpty
                                        ? nickname[0].toUpperCase()
                                        : '?',
                                    style: const TextStyle(
                                        fontSize: 28,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                    ),
                                )
                                : null,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                    Text(
                                        nickname,
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                        ),
                                    ),
                                    if (contactInfo.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                            contactInfo,
                                            style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 14,
                                            ),
                                        ),
                                    ],
                                    const SizedBox(height: 6),
                                    Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                            color: Colors.white24,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                            _roleName(role),
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12,
                                            ),
                                        ),
                                    ),
                                ],
                            ),
                        ),
                        if (_profile != null)
                            IconButton(
                                onPressed: () async {
                                    final updated =
                                        await Navigator.push<bool>(
                                            context,
                                            MaterialPageRoute(
                                                builder: (_) =>
                                                    EditProfilePage(
                                                        currentProfile:
                                                            _profile,
                                                    ),
                                            ),
                                        );
                                    if (updated == true) _loadProfile();
                                },
                                icon: const Icon(
                                    Icons.edit,
                                    color: Colors.white70,
                                ),
                            ),
                    ],
                ),
            ),
        );
    }

    Widget _buildMenuSection(BuildContext context) {
        return Column(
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
                    leading: const Icon(Icons.security_outlined),
                    title: const Text('账号安全'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('账号安全功能开发中…'),
                            ),
                        );
                    },
                ),
                const Divider(height: 1),
                ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('关于'),
                    subtitle: const Text('AI检测系统 v1.0.0'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                        showAboutDialog(
                            context: context,
                            applicationName: 'AI检测系统',
                            applicationVersion: 'v1.0.0',
                            applicationLegalese: '© 2026 AI检测系统',
                        );
                    },
                ),
            ],
        );
    }
}
