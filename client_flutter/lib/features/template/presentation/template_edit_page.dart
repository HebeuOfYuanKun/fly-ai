import 'package:flutter/material.dart';

/// 检测模板编辑页面。
///
/// 支持编辑模板名称、描述，从已下载模型中选择绑定模型，
/// 以及简化版的目标标签配置。
class TemplateEditPage extends StatefulWidget {
    final int? id;
    final String? name;
    final String? description;

    /// 创建检测模板编辑页面。
    ///
    /// [id] 模板 ID（为 null 时表示新建）。
    /// [name] 初始模板名称。
    /// [description] 初始模板描述。
    const TemplateEditPage({super.key, this.id, this.name, this.description});

    @override
    State<TemplateEditPage> createState() => _TemplateEditPageState();
}

class _TemplateEditPageState extends State<TemplateEditPage> {
    final _formKey = GlobalKey<FormState>();
    late final TextEditingController _nameController;
    late final TextEditingController _descController;
    String? _selectedModel;

    static const _downloadedModels = [
        '果蝇检测模型 v2.1.0',
        '水稻病虫害 v1.0.0',
    ];

    @override
    void initState() {
        super.initState();
        _nameController = TextEditingController(text: widget.name);
        _descController = TextEditingController(text: widget.description);
    }

    @override
    void dispose() {
        _nameController.dispose();
        _descController.dispose();
        super.dispose();
    }

    void _save() {
        if (!_formKey.currentState!.validate()) return;

        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('模板已保存')),
        );
        Navigator.pop(context, true);
    }

    bool get _isEditing => widget.id != null;

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(
                title: Text(_isEditing ? '编辑模板' : '新建模板'),
            ),
            body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                    key: _formKey,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                            TextFormField(
                                controller: _nameController,
                                decoration: const InputDecoration(
                                    labelText: '模板名称',
                                    prefixIcon: Icon(Icons.assignment),
                                    border: OutlineInputBorder(),
                                ),
                                validator: (v) => (v == null || v.isEmpty)
                                    ? '请输入模板名称'
                                    : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                                controller: _descController,
                                decoration: const InputDecoration(
                                    labelText: '模板描述',
                                    prefixIcon: Icon(Icons.description),
                                    border: OutlineInputBorder(),
                                ),
                                maxLines: 3,
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                                initialValue: _selectedModel,
                                decoration: const InputDecoration(
                                    labelText: '选择模型',
                                    prefixIcon: Icon(Icons.model_training),
                                    border: OutlineInputBorder(),
                                ),
                                hint: const Text('选择已下载的模型'),
                                items: _downloadedModels
                                    .map(
                                        (m) => DropdownMenuItem(
                                            value: m,
                                            child: Text(m),
                                        ),
                                    )
                                    .toList(),
                                onChanged: (v) =>
                                    setState(() => _selectedModel = v),
                            ),
                            const SizedBox(height: 24),
                            Card(
                                child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                            Text(
                                                '目标标签配置',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleSmall,
                                            ),
                                            const SizedBox(height: 8),
                                            const Text(
                                                '标签配置将根据所选模型自动加载，'
                                                '您可在此调整检测目标。',
                                                style: TextStyle(
                                                    color: Colors.grey,
                                                ),
                                            ),
                                            const SizedBox(height: 12),
                                            const Wrap(
                                                spacing: 8,
                                                runSpacing: 4,
                                                children: [
                                                    Chip(label: Text('果蝇')),
                                                    Chip(label: Text('蚜虫')),
                                                    Chip(
                                                        label: Text('白粉虱'),
                                                    ),
                                                ],
                                            ),
                                        ],
                                    ),
                                ),
                            ),
                            const SizedBox(height: 24),
                            FilledButton.icon(
                                onPressed: _save,
                                icon: const Icon(Icons.save),
                                label: const Text('保存模板'),
                            ),
                        ],
                    ),
                ),
            ),
        );
    }
}
