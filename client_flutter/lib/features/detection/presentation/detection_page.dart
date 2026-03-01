import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers.dart';
import '../../../core/storage/database.dart';

/// 实时检测页面。
///
/// 交互流程：从数据库加载在线设备 → 选设备 → 选检测模板 → 开始检测。
/// 本地摄像头设备会调用 camera 插件显示实时预览，
/// 流媒体设备显示连接占位。
class DetectionPage extends ConsumerStatefulWidget {
    final int? preselectedDeviceId;
    final String? preselectedDeviceName;

    const DetectionPage({
        super.key,
        this.preselectedDeviceId,
        this.preselectedDeviceName,
    });

    @override
    ConsumerState<DetectionPage> createState() => _DetectionPageState();
}

class _DetectionPageState extends ConsumerState<DetectionPage> {
    List<Device> _onlineDevices = [];
    Device? _selectedDevice;
    _DemoTemplate? _selectedTemplate;
    bool _isLoadingDevices = true;
    bool _isRunning = false;
    int _detectedCount = 0;
    Timer? _demoTimer;

    CameraController? _cameraController;
    String? _cameraError;

    static const _templates = [
        _DemoTemplate(
            id: 1,
            name: '果蝇巡检模板',
            modelName: '果蝇检测模型 v2.1.0',
            isModelDownloaded: true,
        ),
        _DemoTemplate(
            id: 2,
            name: '通用害虫检测',
            modelName: '通用害虫检测 v3.0.0',
            isModelDownloaded: false,
        ),
        _DemoTemplate(
            id: 3,
            name: '水稻病虫害模板',
            modelName: '水稻病虫害 v1.0.0',
            isModelDownloaded: true,
        ),
    ];

    @override
    void initState() {
        super.initState();
        _loadDevices();
    }

    Future<void> _loadDevices() async {
        final db = ref.read(databaseProvider);
        final devices = await db.getOnlineDevices();
        if (!mounted) return;
        setState(() {
            _onlineDevices = devices;
            _isLoadingDevices = false;
        });
        if (widget.preselectedDeviceId != null) {
            final match = devices
                .where((d) => d.id == widget.preselectedDeviceId)
                .toList();
            if (match.isNotEmpty) {
                setState(() => _selectedDevice = match.first);
            }
        }
    }

    @override
    void dispose() {
        _demoTimer?.cancel();
        _cameraController?.dispose();
        super.dispose();
    }

    Future<void> _startDetection() async {
        if (_selectedDevice == null || _selectedTemplate == null) return;

        setState(() {
            _isRunning = true;
            _detectedCount = 0;
            _cameraError = null;
        });

        if (_selectedDevice!.source == 'local') {
            await _initCamera();
        }

        _demoTimer = Timer.periodic(const Duration(seconds: 2), (_) {
            if (mounted) {
                setState(() => _detectedCount++);
            }
        });
    }

    Future<void> _initCamera() async {
        try {
            final cameras = await availableCameras();
            if (cameras.isEmpty) {
                setState(() => _cameraError = '未找到可用摄像头');
                return;
            }
            _cameraController = CameraController(
                cameras.first,
                ResolutionPreset.medium,
                enableAudio: false,
            );
            await _cameraController!.initialize();
            if (mounted) setState(() {});
        } catch (e) {
            if (mounted) {
                setState(() => _cameraError = '摄像头初始化失败: $e');
            }
        }
    }

    void _stopDetection() {
        _demoTimer?.cancel();
        _demoTimer = null;
        _cameraController?.dispose();
        _cameraController = null;
        setState(() {
            _isRunning = false;
            _cameraError = null;
        });
    }

    @override
    Widget build(BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
            appBar: AppBar(title: const Text('实时检测')),
            body: _isLoadingDevices
                ? const Center(child: CircularProgressIndicator())
                : _isRunning
                    ? _buildRunningView(context, colorScheme)
                    : _buildSetupView(context, colorScheme),
        );
    }

    /// 检测运行中视图：本地摄像头显示预览，流媒体显示占位。
    Widget _buildRunningView(BuildContext context, ColorScheme colorScheme) {
        final isLocal = _selectedDevice!.source == 'local';

        return Column(
            children: [
                Expanded(
                    child: Container(
                        color: Colors.black,
                        child: isLocal
                            ? _buildCameraView(colorScheme)
                            : _buildStreamPlaceholder(colorScheme),
                    ),
                ),
                _buildRunningStats(colorScheme),
                SafeArea(
                    child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: FilledButton.icon(
                                onPressed: _stopDetection,
                                icon: const Icon(Icons.stop),
                                label: const Text('停止检测'),
                                style: FilledButton.styleFrom(
                                    backgroundColor: Colors.red,
                                ),
                            ),
                        ),
                    ),
                ),
            ],
        );
    }

    Widget _buildCameraView(ColorScheme colorScheme) {
        if (_cameraError != null) {
            return Center(
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                        const Icon(Icons.videocam_off,
                            size: 64, color: Colors.white54),
                        const SizedBox(height: 16),
                        Text(
                            _cameraError!,
                            style: const TextStyle(color: Colors.white70),
                            textAlign: TextAlign.center,
                        ),
                    ],
                ),
            );
        }
        if (_cameraController == null ||
            !_cameraController!.value.isInitialized) {
            return const Center(
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                        CircularProgressIndicator(color: Colors.white),
                        SizedBox(height: 16),
                        Text('正在打开摄像头…',
                            style: TextStyle(color: Colors.white)),
                    ],
                ),
            );
        }
        return CameraPreview(_cameraController!);
    }

    Widget _buildStreamPlaceholder(ColorScheme colorScheme) {
        return Center(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                    Icon(Icons.link, size: 64, color: colorScheme.primary),
                    const SizedBox(height: 16),
                    Text(
                        '正在连接 ${_selectedDevice!.source}',
                        style: const TextStyle(color: Colors.white70),
                        textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                        '流媒体播放功能将在后续版本实现',
                        style: TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                ],
            ),
        );
    }

    Widget _buildRunningStats(ColorScheme colorScheme) {
        return Container(
            color: Colors.black87,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
                children: [
                    _miniStat(Icons.videocam, _selectedDevice!.name),
                    const SizedBox(width: 16),
                    _miniStat(Icons.bug_report, '$_detectedCount 个目标'),
                ],
            ),
        );
    }

    Widget _miniStat(IconData icon, String text) {
        return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
                Icon(icon, color: Colors.white70, size: 16),
                const SizedBox(width: 4),
                Flexible(
                    child: Text(
                        text,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                    ),
                ),
            ],
        );
    }

    /// 配置选择视图。
    Widget _buildSetupView(BuildContext context, ColorScheme colorScheme) {
        final canStart = _selectedDevice != null &&
            _selectedTemplate != null &&
            _selectedTemplate!.isModelDownloaded;

        return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                    _buildStepHeader(context, '1', '选择设备'),
                    const SizedBox(height: 8),
                    if (_onlineDevices.isEmpty)
                        Card(
                            color: Colors.orange.withValues(alpha: 0.1),
                            child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                    children: [
                                        const Row(
                                            children: [
                                                Icon(Icons.info_outline,
                                                    color: Colors.orange),
                                                SizedBox(width: 12),
                                                Expanded(
                                                    child: Text(
                                                        '暂无在线设备，请先在设备管理中添加设备。',
                                                    ),
                                                ),
                                            ],
                                        ),
                                        const SizedBox(height: 12),
                                        OutlinedButton.icon(
                                            onPressed: () =>
                                                context.go('/devices'),
                                            icon: const Icon(Icons.add),
                                            label: const Text('去添加设备'),
                                        ),
                                    ],
                                ),
                            ),
                        )
                    else
                        DropdownButtonFormField<Device>(
                            value: _selectedDevice,
                            decoration: const InputDecoration(
                                labelText: '在线设备',
                                prefixIcon: Icon(Icons.videocam),
                                border: OutlineInputBorder(),
                            ),
                            hint: const Text('请选择在线设备'),
                            items: _onlineDevices
                                .map(
                                    (d) => DropdownMenuItem(
                                        value: d,
                                        child: Text(d.name),
                                    ),
                                )
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _selectedDevice = v),
                        ),
                    const SizedBox(height: 24),
                    _buildStepHeader(context, '2', '选择检测模板'),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<_DemoTemplate>(
                        value: _selectedTemplate,
                        decoration: const InputDecoration(
                            labelText: '检测模板',
                            prefixIcon: Icon(Icons.assignment),
                            border: OutlineInputBorder(),
                        ),
                        hint: const Text('请选择检测模板'),
                        items: _templates
                            .map(
                                (t) => DropdownMenuItem(
                                    value: t,
                                    child: Text(t.name),
                                ),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _selectedTemplate = v),
                    ),
                    if (_selectedDevice != null &&
                        _selectedTemplate != null) ...[
                        const SizedBox(height: 24),
                        _buildSummaryCard(context, colorScheme),
                        const SizedBox(height: 16),
                        if (!_selectedTemplate!.isModelDownloaded) ...[
                            _buildModelWarning(),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                                onPressed: () => context.push('/marketplace'),
                                icon: const Icon(Icons.download),
                                label: const Text('去下载'),
                            ),
                        ],
                    ],
                    const SizedBox(height: 32),
                    SizedBox(
                        height: 48,
                        child: FilledButton.icon(
                            onPressed: canStart ? _startDetection : null,
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('开始检测'),
                        ),
                    ),
                ],
            ),
        );
    }

    Widget _buildStepHeader(
        BuildContext context, String step, String title) {
        final colorScheme = Theme.of(context).colorScheme;
        return Row(
            children: [
                CircleAvatar(
                    radius: 14,
                    backgroundColor: colorScheme.primary,
                    child: Text(
                        step,
                        style: TextStyle(
                            color: colorScheme.onPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                        ),
                    ),
                ),
                const SizedBox(width: 8),
                Text(
                    title,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                ),
            ],
        );
    }

    Widget _buildSummaryCard(BuildContext context, ColorScheme colorScheme) {
        return Card(
            child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        Text('检测配置',
                            style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 12),
                        _infoRow(Icons.videocam, '设备',
                            _selectedDevice!.name, colorScheme),
                        const SizedBox(height: 8),
                        _infoRow(
                            Icons.sensors,
                            '来源',
                            _selectedDevice!.source == 'local'
                                ? '本地摄像头'
                                : _selectedDevice!.source,
                            colorScheme),
                        const SizedBox(height: 8),
                        _infoRow(Icons.assignment, '模板',
                            _selectedTemplate!.name, colorScheme),
                        const SizedBox(height: 8),
                        _infoRow(Icons.smart_toy, '模型',
                            _selectedTemplate!.modelName, colorScheme),
                    ],
                ),
            ),
        );
    }

    Widget _infoRow(
        IconData icon, String label, String value, ColorScheme colorScheme) {
        return Row(
            children: [
                Icon(icon, size: 18, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text('$label: ',
                    style: const TextStyle(fontWeight: FontWeight.w500)),
                Expanded(child: Text(value)),
            ],
        );
    }

    Widget _buildModelWarning() {
        return Card(
            color: Colors.orange.withValues(alpha: 0.1),
            child: const Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                    children: [
                        Icon(Icons.warning_amber, color: Colors.orange),
                        SizedBox(width: 12),
                        Expanded(
                            child: Text(
                                '该模板绑定的模型尚未下载，'
                                '请先下载模型后再开始检测。',
                            ),
                        ),
                    ],
                ),
            ),
        );
    }
}

class _DemoTemplate {
    final int id;
    final String name;
    final String modelName;
    final bool isModelDownloaded;

    const _DemoTemplate({
        required this.id,
        required this.name,
        required this.modelName,
        required this.isModelDownloaded,
    });
}
