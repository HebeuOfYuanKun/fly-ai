import 'package:flutter/material.dart';

/// 模型详情页面。
///
/// 展示模型的完整信息：名称、版本、描述、大小和支持的标签。
/// 提供下载按钮（含进度指示器）；已下载的模型显示删除选项。
class ModelDetailPage extends StatefulWidget {
    final int id;
    final String name;
    final String version;
    final String description;
    final int size;
    final List<String> labels;
    final bool isDownloaded;

    /// 创建模型详情页面。
    ///
    /// [id] 模型 ID。
    /// [name] 模型名称。
    /// [version] 版本号。
    /// [description] 模型描述。
    /// [size] 文件大小（字节）。
    /// [labels] 支持的检测标签列表。
    /// [isDownloaded] 是否已下载到本地。
    const ModelDetailPage({
        super.key,
        required this.id,
        required this.name,
        required this.version,
        required this.description,
        required this.size,
        required this.labels,
        required this.isDownloaded,
    });

    @override
    State<ModelDetailPage> createState() => _ModelDetailPageState();
}

class _ModelDetailPageState extends State<ModelDetailPage> {
    late bool _isDownloaded;
    bool _isDownloading = false;
    double _progress = 0;

    @override
    void initState() {
        super.initState();
        _isDownloaded = widget.isDownloaded;
    }

    String _formatSize(int bytes) {
        if (bytes >= 1048576) {
            return '${(bytes / 1048576).toStringAsFixed(1)} MB';
        }
        return '${(bytes / 1024).toStringAsFixed(0)} KB';
    }

    Future<void> _simulateDownload() async {
        setState(() {
            _isDownloading = true;
            _progress = 0;
        });
        for (int i = 1; i <= 10; i++) {
            await Future<void>.delayed(const Duration(milliseconds: 200));
            if (!mounted) return;
            setState(() => _progress = i / 10);
        }
        setState(() {
            _isDownloading = false;
            _isDownloaded = true;
        });
        if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('下载完成')),
            );
        }
    }

    void _deleteModel() {
        showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
                title: const Text('确认删除'),
                content: const Text('确定要删除本地缓存的模型文件吗？'),
                actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('取消'),
                    ),
                    FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('删除'),
                    ),
                ],
            ),
        ).then((confirmed) {
            if (confirmed == true && mounted) {
                setState(() => _isDownloaded = false);
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('已删除本地模型')),
                );
            }
        });
    }

    @override
    Widget build(BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
            appBar: AppBar(title: const Text('模型详情')),
            body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                        Card(
                            child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                    children: [
                                        CircleAvatar(
                                            radius: 36,
                                            backgroundColor:
                                                colorScheme.primaryContainer,
                                            child: Icon(
                                                Icons.model_training,
                                                size: 36,
                                                color: colorScheme
                                                    .onPrimaryContainer,
                                            ),
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                            widget.name,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleLarge,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                            widget.version,
                                            style: TextStyle(
                                                color: colorScheme
                                                    .onSurfaceVariant,
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                        const SizedBox(height: 16),
                        Card(
                            child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                        Text(
                                            '模型描述',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(widget.description),
                                        const Divider(height: 24),
                                        _InfoRow(
                                            label: '文件大小',
                                            value: _formatSize(widget.size),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                        const SizedBox(height: 16),
                        Card(
                            child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                        Text(
                                            '支持标签',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall,
                                        ),
                                        const SizedBox(height: 8),
                                        Wrap(
                                            spacing: 8,
                                            runSpacing: 6,
                                            children: widget.labels
                                                .map(
                                                    (l) => Chip(
                                                        label: Text(l),
                                                        backgroundColor:
                                                            colorScheme
                                                                .secondaryContainer,
                                                        side:
                                                            BorderSide.none,
                                                    ),
                                                )
                                                .toList(),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                        const SizedBox(height: 24),
                        if (_isDownloading) ...[
                            LinearProgressIndicator(value: _progress),
                            const SizedBox(height: 8),
                            Center(
                                child: Text(
                                    '下载中 ${(_progress * 100).toStringAsFixed(0)}%',
                                ),
                            ),
                        ] else if (_isDownloaded) ...[
                            Row(
                                children: [
                                    const Expanded(
                                        child: Chip(
                                            avatar: Icon(
                                                Icons.check_circle,
                                                color: Colors.green,
                                                size: 18,
                                            ),
                                            label: Text('已下载'),
                                        ),
                                    ),
                                    const SizedBox(width: 12),
                                    OutlinedButton.icon(
                                        onPressed: _deleteModel,
                                        icon: const Icon(Icons.delete_outline),
                                        label: const Text('删除'),
                                    ),
                                ],
                            ),
                        ] else
                            FilledButton.icon(
                                onPressed: _simulateDownload,
                                icon: const Icon(Icons.download),
                                label: const Text('下载模型'),
                            ),
                    ],
                ),
            ),
        );
    }
}

class _InfoRow extends StatelessWidget {
    final String label;
    final String value;

    const _InfoRow({required this.label, required this.value});

    @override
    Widget build(BuildContext context) {
        return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
                Text(
                    label,
                    style: TextStyle(
                        color:
                            Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                ),
                Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
        );
    }
}
