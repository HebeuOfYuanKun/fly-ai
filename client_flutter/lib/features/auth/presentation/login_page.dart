import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';

/// 登录页面。
///
/// 提供用户名/密码表单，通过 Riverpod 获取 [AuthRepository] 完成登录，
/// 成功后导航到首页。
class LoginPage extends ConsumerStatefulWidget {
    const LoginPage({super.key});

    @override
    ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
    final _formKey = GlobalKey<FormState>();
    final _usernameController = TextEditingController();
    final _passwordController = TextEditingController();
    bool _isLoading = false;
    bool _obscurePassword = true;

    @override
    void dispose() {
        _usernameController.dispose();
        _passwordController.dispose();
        super.dispose();
    }

    Future<void> _handleLogin() async {
        if (!_formKey.currentState!.validate()) return;

        setState(() => _isLoading = true);

        try {
            final authRepo = ref.read(authRepositoryProvider);
            await authRepo.login(
                _usernameController.text.trim(),
                _passwordController.text,
            );
            if (mounted) {
                context.go('/home');
            }
        } catch (e) {
            if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('登录失败：$e'),
                        backgroundColor: Colors.red,
                    ),
                );
            }
        } finally {
            if (mounted) {
                setState(() => _isLoading = false);
            }
        }
    }

    @override
    Widget build(BuildContext context) {
        final theme = Theme.of(context);

        return Scaffold(
            body: SafeArea(
                child: Center(
                    child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Form(
                            key: _formKey,
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                    Icon(
                                        Icons.flight,
                                        size: 80,
                                        color: theme.colorScheme.primary,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                        'AI检测系统',
                                        style: theme.textTheme.headlineMedium
                                            ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color:
                                                theme.colorScheme.primary,
                                        ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                        '智能目标检测与预警平台',
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                        ),
                                    ),
                                    const SizedBox(height: 48),
                                    TextFormField(
                                        controller: _usernameController,
                                        decoration: const InputDecoration(
                                            labelText: '邮箱',
                                            prefixIcon: Icon(Icons.email),
                                            border: OutlineInputBorder(),
                                        ),
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        textInputAction: TextInputAction.next,
                                        validator: (value) {
                                            if (value == null ||
                                                value.trim().isEmpty) {
                                                return '请输入邮箱';
                                            }
                                            return null;
                                        },
                                    ),
                                    const SizedBox(height: 16),
                                    TextFormField(
                                        controller: _passwordController,
                                        obscureText: _obscurePassword,
                                        decoration: InputDecoration(
                                            labelText: '密码',
                                            prefixIcon:
                                                const Icon(Icons.lock),
                                            border:
                                                const OutlineInputBorder(),
                                            suffixIcon: IconButton(
                                                icon: Icon(
                                                    _obscurePassword
                                                        ? Icons.visibility_off
                                                        : Icons.visibility,
                                                ),
                                                onPressed: () {
                                                    setState(() {
                                                        _obscurePassword =
                                                            !_obscurePassword;
                                                    });
                                                },
                                            ),
                                        ),
                                        textInputAction: TextInputAction.done,
                                        onFieldSubmitted: (_) =>
                                            _handleLogin(),
                                        validator: (value) {
                                            if (value == null ||
                                                value.isEmpty) {
                                                return '请输入密码';
                                            }
                                            return null;
                                        },
                                    ),
                                    const SizedBox(height: 32),
                                    SizedBox(
                                        width: double.infinity,
                                        height: 48,
                                        child: FilledButton(
                                            onPressed: _isLoading
                                                ? null
                                                : _handleLogin,
                                            child: _isLoading
                                                ? const SizedBox(
                                                    width: 24,
                                                    height: 24,
                                                    child:
                                                        CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        color: Colors.white,
                                                    ),
                                                )
                                                : const Text(
                                                    '登录',
                                                    style: TextStyle(
                                                        fontSize: 16),
                                                ),
                                        ),
                                    ),
                                ],
                            ),
                        ),
                    ),
                ),
            ),
        );
    }
}
