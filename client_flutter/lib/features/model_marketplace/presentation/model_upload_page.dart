import 'package:flutter/material.dart';

/// 模型上传页面。
///
/// 提供模型文件路径输入、名称、版本、描述和可见性配置，
/// 用户填写完成后可点击上传按钮提交模型。
class ModelUploadPage extends StatefulWidget {
    const ModelUploadPage({super.key});

    @override
    State<ModelUploadPage> createState() => _ModelUploadPageState();
}

class _ModelUploadPageState extends State<ModelUploadPage> {
    final _formKey = GlobalKey<FormState>();
    final _filePathController = TextEditingController();
    final _nameController = TextEditingController();
    final _versionController = TextEditingController();
    final _descriptionController = TextEditingController();
    bool _isPublic = false;
    bool _isUploading = false;

    @override
    void dispose() {
        _filePathController.dispose();
        _nameController.dispose();
        _versionController.dispose();
        _descriptionController.dispose();
        super.dispose();
    }

    Future<void> _upload() async {
        if (!_formKey.currentState!.validate()) return;

        setState(() => _isUploading = true);
        await Future<void>.delayed(const Duration(seconds: 2));
        if (!mounted) return;
        setState(() => _isUploading = false);

        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('模型上传成功')),
        );
        Navigator.pop(context);
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(title: const Text('上传模型')),
            body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                    key: _formKey,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                            TextFormField(
                                controller: _filePathController,
                                decoration: const InputDecoration(
                                    labelText: '模型文件路径',
                                    hintText: '/path/to/model.tflite',
                                    prefixIcon: Icon(Icons.file_present),
                                    border: OutlineInputBorder(),
                                ),
                                validator: (v) =>
                                    (v == null || v.isEmpty) ? '请输入文件路径' : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                                controller: _nameController,
                                decoration: const InputDecoration(
                                    labelText: '模型名称',
                                    prefixIcon: Icon(Icons.label),
                                    border: OutlineInputBorder(),
                                ),
                                validator: (v) =>
                                    (v == null || v.isEmpty) ? '请输入模型名称' : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                                controller: _versionController,
                                decoration: const InputDecoration(
                                    labelText: '版本号',
                                    hintText: 'v1.0.0',
                                    prefixIcon: Icon(Icons.tag),
                                    border: OutlineInputBorder(),
                                ),
                                validator: (v) =>
                                    (v == null || v.isEmpty) ? '请输入版本号' : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                                controller: _descriptionController,
                                decoration: const InputDecoration(
                                    labelText: '模型描述',
                                    prefixIcon: Icon(Icons.description),
                                    border: OutlineInputBorder(),
                                ),
                                maxLines: 3,
                            ),
                            const SizedBox(height: 16),
                            SwitchListTile(
                                title: const Text('公开模型'),
                                subtitle: Text(
                                    _isPublic
                                        ? '所有用户可见'
                                        : '仅自己可见',
                                ),
                                value: _isPublic,
                                onChanged: (v) =>
                                    setState(() => _isPublic = v),
                            ),
                            const SizedBox(height: 24),
                            FilledButton.icon(
                                onPressed: _isUploading ? null : _upload,
                                icon: _isUploading
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                        ),
                                    )
                                    : const Icon(Icons.upload),
                                label: Text(
                                    _isUploading ? '上传中…' : '上传模型',
                                ),
                            ),
                        ],
                    ),
                ),
            ),
        );
    }
}
