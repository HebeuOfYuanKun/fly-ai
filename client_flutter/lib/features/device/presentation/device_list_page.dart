import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/storage/database.dart';
import 'device_detail_page.dart';

/// 设备列表页面。
///
/// 从本地数据库加载设备列表，以卡片形式展示名称、类型和在线状态。
/// FAB 打开添加设备弹窗，支持本地摄像头和流媒体地址两种来源。
class DeviceListPage extends ConsumerStatefulWidget {
    const DeviceListPage({super.key});

    @override
    ConsumerState<DeviceListPage> createState() => _DeviceListPageState();
}

class _DeviceListPageState extends ConsumerState<DeviceListPage> {
    List<Device> _devices = [];
    bool _isLoading = true;

    @override
    void initState() {
        super.initState();
        _loadDevices();
    }

    Future<void> _loadDevices() async {
        final db = ref.read(databaseProvider);
        final list = await db.getAllDevices();
        if (mounted) {
            setState(() {
                _devices = list;
                _isLoading = false;
            });
        }
    }

    void _showAddDeviceSheet() {
        showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (_) => _AddDeviceSheet(
                onAdd: (name, type, source) async {
                    final db = ref.read(databaseProvider);
                    await db.insertDevice(DevicesCompanion.insert(
                        name: name,
                        deviceType: type,
                        source: Value(source),
                        status: Value(source == 'local' ? 1 : 0),
                    ));
                    await _loadDevices();
                },
            ),
        );
    }

    IconData _typeIcon(String deviceType) {
        switch (deviceType) {
            case 'drone':
                return Icons.flight;
            case 'camera':
                return Icons.videocam;
            case 'ipc':
                return Icons.linked_camera;
            default:
                return Icons.devices;
        }
    }

    String _typeName(String deviceType) {
        switch (deviceType) {
            case 'drone':
                return '无人机';
            case 'camera':
                return '摄像头';
            case 'ipc':
                return '网络摄像机';
            default:
                return '其他';
        }
    }

    @override
    Widget build(BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
            appBar: AppBar(title: const Text('设备管理')),
            floatingActionButton: FloatingActionButton(
                onPressed: _showAddDeviceSheet,
                child: const Icon(Icons.add),
            ),
            body: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _devices.isEmpty
                    ? Center(
                        child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                                const Icon(
                                    Icons.devices,
                                    size: 64,
                                    color: Colors.grey,
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                    '暂无设备',
                                    style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey,
                                    ),
                                ),
                                const SizedBox(height: 24),
                                OutlinedButton.icon(
                                    onPressed: _showAddDeviceSheet,
                                    icon: const Icon(Icons.add),
                                    label: const Text('添加设备'),
                                ),
                            ],
                        ),
                    )
                    : RefreshIndicator(
                        onRefresh: _loadDevices,
                        child: ListView.builder(
                            padding: const EdgeInsets.only(
                                left: 8, right: 8, top: 8, bottom: 80,
                            ),
                            itemCount: _devices.length,
                            itemBuilder: (context, index) {
                                final device = _devices[index];
                                final isOnline = device.status == 1;

                                return Card(
                                    margin:
                                        const EdgeInsets.symmetric(vertical: 4),
                                    child: ListTile(
                                        leading: CircleAvatar(
                                            backgroundColor:
                                                colorScheme.primaryContainer,
                                            child: Icon(
                                                _typeIcon(device.deviceType),
                                                color: colorScheme
                                                    .onPrimaryContainer,
                                            ),
                                        ),
                                        title: Text(device.name),
                                        subtitle: Text(
                                            '${_typeName(device.deviceType)}'
                                            '${device.source == "local" ? " · 本地" : ""}',
                                        ),
                                        trailing: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                                Container(
                                                    width: 8,
                                                    height: 8,
                                                    decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        color: isOnline
                                                            ? Colors.green
                                                            : Colors.grey,
                                                    ),
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                    isOnline ? '在线' : '离线',
                                                    style: TextStyle(
                                                        color: isOnline
                                                            ? Colors.green
                                                            : Colors.grey,
                                                        fontSize: 13,
                                                    ),
                                                ),
                                            ],
                                        ),
                                        onTap: () {
                                            Navigator.push(
                                                context,
                                                MaterialPageRoute<void>(
                                                    builder: (_) =>
                                                        DeviceDetailPage(
                                                            id: device.id,
                                                            name: device.name,
                                                            deviceType: device
                                                                .deviceType,
                                                            status:
                                                                device.status,
                                                            createdAt: device
                                                                .updatedAt,
                                                        ),
                                                ),
                                            );
                                        },
                                    ),
                                );
                            },
                        ),
                    ),
        );
    }
}

/// 添加设备底部弹窗。
class _AddDeviceSheet extends StatefulWidget {
    final Future<void> Function(String name, String type, String source) onAdd;

    const _AddDeviceSheet({required this.onAdd});

    @override
    State<_AddDeviceSheet> createState() => _AddDeviceSheetState();
}

class _AddDeviceSheetState extends State<_AddDeviceSheet> {
    final _formKey = GlobalKey<FormState>();
    final _nameController = TextEditingController();
    final _urlController = TextEditingController();
    String _deviceType = 'camera';
    String _sourceType = 'local';
    bool _isSaving = false;

    static const _deviceTypes = [
        ('camera', '摄像头', Icons.videocam),
        ('drone', '无人机', Icons.flight),
        ('ipc', '网络摄像机', Icons.linked_camera),
    ];

    @override
    void dispose() {
        _nameController.dispose();
        _urlController.dispose();
        super.dispose();
    }

    Future<void> _submit() async {
        if (!_formKey.currentState!.validate()) return;
        setState(() => _isSaving = true);
        final source =
            _sourceType == 'local' ? 'local' : _urlController.text.trim();
        await widget.onAdd(_nameController.text.trim(), _deviceType, source);
        if (mounted) Navigator.pop(context);
    }

    @override
    Widget build(BuildContext context) {
        final bottomInset = MediaQuery.of(context).viewInsets.bottom;

        return Padding(
            padding: EdgeInsets.only(
                left: 20, right: 20, top: 20, bottom: 20 + bottomInset,
            ),
            child: Form(
                key: _formKey,
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                        Row(
                            children: [
                                Text(
                                    '添加设备',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge,
                                ),
                                const Spacer(),
                                IconButton(
                                    onPressed: () => Navigator.pop(context),
                                    icon: const Icon(Icons.close),
                                ),
                            ],
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                                labelText: '设备名称',
                                hintText: '例如：果园 A 区摄像头',
                                prefixIcon: Icon(Icons.label),
                                border: OutlineInputBorder(),
                            ),
                            validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                    return '请输入设备名称';
                                }
                                return null;
                            },
                        ),
                        const SizedBox(height: 16),
                        Text(
                            '设备类型',
                            style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<String>(
                            segments: _deviceTypes
                                .map(
                                    (t) => ButtonSegment(
                                        value: t.$1,
                                        label: Text(t.$2),
                                        icon: Icon(t.$3),
                                    ),
                                )
                                .toList(),
                            selected: {_deviceType},
                            onSelectionChanged: (v) =>
                                setState(() => _deviceType = v.first),
                        ),
                        const SizedBox(height: 16),
                        Text(
                            '视频来源',
                            style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<String>(
                            segments: const [
                                ButtonSegment(
                                    value: 'local',
                                    label: Text('本地摄像头'),
                                    icon: Icon(Icons.camera_alt),
                                ),
                                ButtonSegment(
                                    value: 'stream',
                                    label: Text('流媒体地址'),
                                    icon: Icon(Icons.link),
                                ),
                            ],
                            selected: {_sourceType},
                            onSelectionChanged: (v) =>
                                setState(() => _sourceType = v.first),
                        ),
                        if (_sourceType == 'stream') ...[
                            const SizedBox(height: 16),
                            TextFormField(
                                controller: _urlController,
                                decoration: const InputDecoration(
                                    labelText: '流媒体地址',
                                    hintText: 'rtsp://192.168.1.100:554/live',
                                    prefixIcon: Icon(Icons.link),
                                    border: OutlineInputBorder(),
                                    helperText: '支持 RTSP、RTMP、HTTP-FLV 协议',
                                ),
                                keyboardType: TextInputType.url,
                                validator: (v) {
                                    if (v == null || v.trim().isEmpty) {
                                        return '请输入流媒体地址';
                                    }
                                    final url = v.trim().toLowerCase();
                                    if (!url.startsWith('rtsp://') &&
                                        !url.startsWith('rtmp://') &&
                                        !url.startsWith('http://') &&
                                        !url.startsWith('https://')) {
                                        return '请输入有效的流媒体地址';
                                    }
                                    return null;
                                },
                            ),
                        ],
                        const SizedBox(height: 24),
                        SizedBox(
                            height: 48,
                            child: FilledButton.icon(
                                onPressed: _isSaving ? null : _submit,
                                icon: _isSaving
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                        ),
                                    )
                                    : const Icon(Icons.add),
                                label: const Text('添加设备'),
                            ),
                        ),
                    ],
                ),
            ),
        );
    }
}
