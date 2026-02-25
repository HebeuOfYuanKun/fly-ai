import 'package:flutter/material.dart';

import 'model_detail_page.dart';

/// 模型广场页面。
///
/// 展示公开的模型列表，支持搜索，每个条目显示模型名称、版本、大小、
/// 下载次数和标签 Chip。未下载的模型显示下载按钮，已下载的显示"已下载"徽章。
class MarketplacePage extends StatefulWidget {
    const MarketplacePage({super.key});

    @override
    State<MarketplacePage> createState() => _MarketplacePageState();
}

class _MarketplacePageState extends State<MarketplacePage> {
    final _searchController = TextEditingController();
    List<_DemoModel> _models = [];
    List<_DemoModel> _filtered = [];

    @override
    void initState() {
        super.initState();
        _loadDemoData();
    }

    @override
    void dispose() {
        _searchController.dispose();
        super.dispose();
    }

    void _loadDemoData() {
        _models = const [
            _DemoModel(
                id: 1,
                name: '果蝇检测模型',
                version: 'v2.1.0',
                size: 15728640,
                downloadCount: 128,
                labels: ['果蝇', '蚜虫', '白粉虱'],
                isDownloaded: true,
            ),
            _DemoModel(
                id: 2,
                name: '柑橘病害识别',
                version: 'v1.3.0',
                size: 23068672,
                downloadCount: 56,
                labels: ['黄龙病', '溃疡病', '炭疽病'],
                isDownloaded: false,
            ),
            _DemoModel(
                id: 3,
                name: '通用害虫检测',
                version: 'v3.0.0',
                size: 31457280,
                downloadCount: 342,
                labels: ['蓟马', '红蜘蛛', '蚜虫', '白粉虱', '果蝇'],
                isDownloaded: false,
            ),
            _DemoModel(
                id: 4,
                name: '水稻病虫害',
                version: 'v1.0.0',
                size: 18874368,
                downloadCount: 89,
                labels: ['稻飞虱', '稻纵卷叶螟', '稻瘟病'],
                isDownloaded: true,
            ),
        ];
        _filtered = List.of(_models);
    }

    void _onSearch(String query) {
        setState(() {
            if (query.isEmpty) {
                _filtered = List.of(_models);
            } else {
                _filtered = _models
                    .where((m) =>
                        m.name.contains(query) ||
                        m.labels.any((l) => l.contains(query)))
                    .toList();
            }
        });
    }

    String _formatSize(int bytes) {
        if (bytes >= 1048576) {
            return '${(bytes / 1048576).toStringAsFixed(1)} MB';
        }
        return '${(bytes / 1024).toStringAsFixed(0)} KB';
    }

    @override
    Widget build(BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
            appBar: AppBar(title: const Text('模型广场')),
            body: Column(
                children: [
                    Padding(
                        padding: const EdgeInsets.all(12),
                        child: SearchBar(
                            controller: _searchController,
                            hintText: '搜索模型名称或标签',
                            leading: const Icon(Icons.search),
                            onChanged: _onSearch,
                            trailing: [
                                if (_searchController.text.isNotEmpty)
                                    IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                            _searchController.clear();
                                            _onSearch('');
                                        },
                                    ),
                            ],
                        ),
                    ),
                    Expanded(
                        child: _filtered.isEmpty
                            ? const Center(
                                child: Text(
                                    '暂无匹配模型',
                                    style: TextStyle(color: Colors.grey),
                                ),
                            )
                            : ListView.builder(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                itemCount: _filtered.length,
                                itemBuilder: (context, index) {
                                    final model = _filtered[index];
                                    return Card(
                                        margin: const EdgeInsets.only(
                                            bottom: 8,
                                        ),
                                        child: InkWell(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            onTap: () {
                                                Navigator.push(
                                                    context,
                                                    MaterialPageRoute<void>(
                                                        builder: (_) =>
                                                            ModelDetailPage(
                                                                id: model.id,
                                                                name:
                                                                    model.name,
                                                                version: model
                                                                    .version,
                                                                description:
                                                                    '${model.name}的详细说明',
                                                                size:
                                                                    model.size,
                                                                labels: model
                                                                    .labels,
                                                                isDownloaded:
                                                                    model
                                                                        .isDownloaded,
                                                            ),
                                                    ),
                                                );
                                            },
                                            child: Padding(
                                                padding:
                                                    const EdgeInsets.all(12),
                                                child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                        Row(
                                                            children: [
                                                                Expanded(
                                                                    child: Text(
                                                                        model
                                                                            .name,
                                                                        style: Theme.of(
                                                                                context)
                                                                            .textTheme
                                                                            .titleMedium,
                                                                    ),
                                                                ),
                                                                if (model
                                                                    .isDownloaded)
                                                                    Chip(
                                                                        label: const Text(
                                                                            '已下载',
                                                                            style:
                                                                                TextStyle(fontSize: 11),
                                                                        ),
                                                                        backgroundColor:
                                                                            Colors.green.withValues(alpha: 0.15),
                                                                        side: BorderSide
                                                                            .none,
                                                                        visualDensity:
                                                                            VisualDensity.compact,
                                                                    )
                                                                else
                                                                    IconButton(
                                                                        icon: const Icon(
                                                                            Icons.download,
                                                                        ),
                                                                        onPressed:
                                                                            () {
                                                                            ScaffoldMessenger.of(context).showSnackBar(
                                                                                SnackBar(content: Text('开始下载 ${model.name}')),
                                                                            );
                                                                        },
                                                                    ),
                                                            ],
                                                        ),
                                                        const SizedBox(
                                                            height: 4,
                                                        ),
                                                        Row(
                                                            children: [
                                                                Text(
                                                                    model
                                                                        .version,
                                                                    style:
                                                                        TextStyle(
                                                                        color: colorScheme
                                                                            .onSurfaceVariant,
                                                                        fontSize:
                                                                            13,
                                                                    ),
                                                                ),
                                                                const SizedBox(
                                                                    width: 16,
                                                                ),
                                                                Text(
                                                                    _formatSize(
                                                                        model
                                                                            .size,
                                                                    ),
                                                                    style:
                                                                        TextStyle(
                                                                        color: colorScheme
                                                                            .onSurfaceVariant,
                                                                        fontSize:
                                                                            13,
                                                                    ),
                                                                ),
                                                                const SizedBox(
                                                                    width: 16,
                                                                ),
                                                                Icon(
                                                                    Icons
                                                                        .download_outlined,
                                                                    size: 14,
                                                                    color: colorScheme
                                                                        .onSurfaceVariant,
                                                                ),
                                                                const SizedBox(
                                                                    width: 4,
                                                                ),
                                                                Text(
                                                                    '${model.downloadCount}',
                                                                    style:
                                                                        TextStyle(
                                                                        color: colorScheme
                                                                            .onSurfaceVariant,
                                                                        fontSize:
                                                                            13,
                                                                    ),
                                                                ),
                                                            ],
                                                        ),
                                                        const SizedBox(
                                                            height: 8,
                                                        ),
                                                        Wrap(
                                                            spacing: 6,
                                                            runSpacing: 4,
                                                            children: model
                                                                .labels
                                                                .map(
                                                                    (label) =>
                                                                        Chip(
                                                                            label:
                                                                                Text(label, style: const TextStyle(fontSize: 11)),
                                                                            visualDensity:
                                                                                VisualDensity.compact,
                                                                            side:
                                                                                BorderSide.none,
                                                                            backgroundColor:
                                                                                colorScheme.secondaryContainer,
                                                                        ),
                                                                )
                                                                .toList(),
                                                        ),
                                                    ],
                                                ),
                                            ),
                                        ),
                                    );
                                },
                            ),
                    ),
                ],
            ),
        );
    }
}

/// 演示用模型数据。
class _DemoModel {
    final int id;
    final String name;
    final String version;
    final int size;
    final int downloadCount;
    final List<String> labels;
    final bool isDownloaded;

    const _DemoModel({
        required this.id,
        required this.name,
        required this.version,
        required this.size,
        required this.downloadCount,
        required this.labels,
        required this.isDownloaded,
    });
}
