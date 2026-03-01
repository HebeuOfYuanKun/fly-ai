import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';

/// 编辑个人资料页面。
///
/// 允许用户修改昵称和头像 URL，保存后调用后端 PUT /auth/profile 接口更新。
class EditProfilePage extends ConsumerStatefulWidget {
    final Map<String, dynamic>? currentProfile;

    const EditProfilePage({super.key, this.currentProfile});

    @override
    ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
    final _formKey = GlobalKey<FormState>();
    late final TextEditingController _nicknameController;
    late final TextEditingController _avatarUrlController;
    bool _isSaving = false;

    @override
    void initState() {
        super.initState();
        _nicknameController = TextEditingController(
            text: widget.currentProfile?['nickname'] as String? ?? '',
        );
        _avatarUrlController = TextEditingController(
            text: widget.currentProfile?['avatar_url'] as String? ?? '',
        );
    }

    @override
    void dispose() {
        _nicknameController.dispose();
        _avatarUrlController.dispose();
        super.dispose();
    }

    Future<void> _save() async {
        if (!_formKey.currentState!.validate()) return;

        setState(() => _isSaving = true);
        try {
            final authRepo = ref.read(authRepositoryProvider);
            await authRepo.updateProfile(
                nickname: _nicknameController.text.trim(),
                avatarUrl: _avatarUrlController.text.trim().isEmpty
                    ? null
                    : _avatarUrlController.text.trim(),
            );
            if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('资料更新成功')),
                );
                Navigator.pop(context, true);
            }
        } catch (e) {
            if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('更新失败：$e'),
                        backgroundColor: Colors.red,
                    ),
                );
            }
        } finally {
            if (mounted) setState(() => _isSaving = false);
        }
    }

    @override
    Widget build(BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;
        final avatarText = _nicknameController.text.isNotEmpty
            ? _nicknameController.text[0].toUpperCase()
            : '?';

        return Scaffold(
            appBar: AppBar(
                title: const Text('编辑资料'),
                actions: [
                    TextButton(
                        onPressed: _isSaving ? null : _save,
                        child: _isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                ),
                            )
                            : const Text('保存'),
                    ),
                ],
            ),
            body: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                    key: _formKey,
                    child: Column(
                        children: [
                            GestureDetector(
                                onTap: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                            content: Text(
                                                '可在下方输入头像 URL 或后续支持本地上传',
                                            ),
                                        ),
                                    );
                                },
                                child: Stack(
                                    children: [
                                        CircleAvatar(
                                            radius: 48,
                                            backgroundColor:
                                                colorScheme.primaryContainer,
                                            child: Text(
                                                avatarText,
                                                style: TextStyle(
                                                    fontSize: 36,
                                                    fontWeight: FontWeight.bold,
                                                    color: colorScheme
                                                        .onPrimaryContainer,
                                                ),
                                            ),
                                        ),
                                        Positioned(
                                            bottom: 0,
                                            right: 0,
                                            child: CircleAvatar(
                                                radius: 16,
                                                backgroundColor:
                                                    colorScheme.primary,
                                                child: Icon(
                                                    Icons.camera_alt,
                                                    size: 16,
                                                    color:
                                                        colorScheme.onPrimary,
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                            const SizedBox(height: 32),
                            TextFormField(
                                controller: _nicknameController,
                                decoration: const InputDecoration(
                                    labelText: '昵称',
                                    prefixIcon: Icon(Icons.person),
                                    border: OutlineInputBorder(),
                                ),
                                onChanged: (_) => setState(() {}),
                                validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                        return '请输入昵称';
                                    }
                                    if (v.trim().length > 20) {
                                        return '昵称不能超过 20 个字符';
                                    }
                                    return null;
                                },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                                controller: _avatarUrlController,
                                decoration: const InputDecoration(
                                    labelText: '头像 URL（可选）',
                                    hintText: 'https://example.com/avatar.png',
                                    prefixIcon: Icon(Icons.link),
                                    border: OutlineInputBorder(),
                                    helperText: '留空使用昵称首字母头像',
                                ),
                                keyboardType: TextInputType.url,
                            ),
                            const SizedBox(height: 16),
                            _buildReadonlyField(
                                '邮箱',
                                Icons.email,
                                widget.currentProfile?['email']
                                        as String? ??
                                    '未绑定',
                            ),
                            const SizedBox(height: 16),
                            _buildReadonlyField(
                                '手机号',
                                Icons.phone,
                                widget.currentProfile?['phone']
                                        as String? ??
                                    '未绑定',
                            ),
                        ],
                    ),
                ),
            ),
        );
    }

    Widget _buildReadonlyField(
        String label, IconData icon, String value) {
        return TextFormField(
            initialValue: value,
            readOnly: true,
            decoration: InputDecoration(
                labelText: label,
                prefixIcon: Icon(icon),
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest
                    .withValues(alpha: 0.3),
            ),
        );
    }
}
