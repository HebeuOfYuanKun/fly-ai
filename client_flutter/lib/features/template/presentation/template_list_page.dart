import 'package:flutter/material.dart';

import 'template_edit_page.dart';

/// 检测模板列表页面。
///
/// 展示检测模板列表，包含模板名称、描述、绑定模型名称和状态指示器。
/// 提供 FAB 创建新模板。
class TemplateListPage extends StatefulWidget {
    const TemplateListPage({super.key});

    @override
    State<TemplateListPage> createState() => _TemplateListPageState();
}

class _TemplateListPageState extends State<TemplateListPage> {
    List<_DemoTemplate> _templates = [];

    @override
    void initState() {
        super.initState();
        _loadDemoData();
    }

    void _loadDemoData() {
        _templates = const [
            _DemoTemplate(
                id: 1,
                name: '果蝇巡检模板',
                description: '用于柑橘园日常果蝇检测',
                modelName: '果蝇检测模型 v2.1.0',
                isActive: true,
            ),
            _DemoTemplate(
                id: 2,
                name: '通用害虫检测',
                description: '覆盖常见害虫的通用模板',
                modelName: '通用害虫检测 v3.0.0',
                isActive: true,
            ),
            _DemoTemplate(
                id: 3,
                name: '旧版模板（停用）',
                description: '已停用的旧检测配置',
                modelName: null,
                isActive: false,
            ),
        ];
    }

    @override
    Widget build(BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
            appBar: AppBar(title: const Text('检测模板')),
            floatingActionButton: FloatingActionButton(
                onPressed: () async {
                    final result = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute<bool>(
                            builder: (_) => const TemplateEditPage(),
                        ),
                    );
                    if (result == true) {
                        setState(() => _loadDemoData());
                    }
                },
                child: const Icon(Icons.add),
            ),
            body: _templates.isEmpty
                ? const Center(
                    child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                            Icon(
                                Icons.assignment,
                                size: 64,
                                color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                                '暂无检测模板',
                                style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                ),
                            ),
                        ],
                    ),
                )
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: _templates.length,
                    itemBuilder: (context, index) {
                        final tpl = _templates[index];

                        return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                                leading: CircleAvatar(
                                    backgroundColor:
                                        tpl.isActive
                                            ? colorScheme.primaryContainer
                                            : Colors.grey.withValues(
                                                alpha: 0.2,
                                            ),
                                    child: Icon(
                                        Icons.assignment,
                                        color: tpl.isActive
                                            ? colorScheme.onPrimaryContainer
                                            : Colors.grey,
                                    ),
                                ),
                                title: Text(tpl.name),
                                subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                        if (tpl.description != null)
                                            Text(
                                                tpl.description!,
                                                maxLines: 1,
                                                overflow:
                                                    TextOverflow.ellipsis,
                                            ),
                                        if (tpl.modelName != null)
                                            Text(
                                                '模型: ${tpl.modelName}',
                                                style: TextStyle(
                                                    fontSize: 12,
                                                    color: colorScheme
                                                        .onSurfaceVariant,
                                                ),
                                            ),
                                    ],
                                ),
                                trailing: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: tpl.isActive
                                            ? Colors.green
                                            : Colors.grey,
                                    ),
                                ),
                                onTap: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute<bool>(
                                            builder: (_) => TemplateEditPage(
                                                id: tpl.id,
                                                name: tpl.name,
                                                description: tpl.description,
                                            ),
                                        ),
                                    );
                                },
                            ),
                        );
                    },
                ),
        );
    }
}

/// 演示用检测模板数据。
class _DemoTemplate {
    final int id;
    final String name;
    final String? description;
    final String? modelName;
    final bool isActive;

    const _DemoTemplate({
        required this.id,
        required this.name,
        this.description,
        this.modelName,
        required this.isActive,
    });
}
