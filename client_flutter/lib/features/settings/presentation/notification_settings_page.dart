import 'package:flutter/material.dart';

/// 通知设置页面。
///
/// 提供预警通知总开关和各预警等级（普通/重要/紧急）的独立开关。
class NotificationSettingsPage extends StatefulWidget {
    const NotificationSettingsPage({super.key});

    @override
    State<NotificationSettingsPage> createState() =>
        _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
    bool _alertEnabled = true;
    bool _normalLevel = true;
    bool _importantLevel = true;
    bool _urgentLevel = true;

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(title: const Text('通知设置')),
            body: ListView(
                children: [
                    SwitchListTile(
                        title: const Text('预警通知'),
                        subtitle: const Text('开启后将接收检测预警推送'),
                        secondary: const Icon(Icons.notifications_active),
                        value: _alertEnabled,
                        onChanged: (v) => setState(() {
                            _alertEnabled = v;
                            if (!v) {
                                _normalLevel = false;
                                _importantLevel = false;
                                _urgentLevel = false;
                            }
                        }),
                    ),
                    const Divider(height: 1),
                    Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Text(
                            '预警等级',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                ),
                        ),
                    ),
                    CheckboxListTile(
                        title: const Text('普通'),
                        subtitle: const Text('低风险预警'),
                        value: _normalLevel,
                        enabled: _alertEnabled,
                        onChanged: _alertEnabled
                            ? (v) =>
                                setState(() => _normalLevel = v ?? false)
                            : null,
                    ),
                    CheckboxListTile(
                        title: const Text('重要'),
                        subtitle: const Text('中风险预警'),
                        value: _importantLevel,
                        enabled: _alertEnabled,
                        onChanged: _alertEnabled
                            ? (v) =>
                                setState(() => _importantLevel = v ?? false)
                            : null,
                    ),
                    CheckboxListTile(
                        title: const Text('紧急'),
                        subtitle: const Text('高风险预警，立即通知'),
                        value: _urgentLevel,
                        enabled: _alertEnabled,
                        onChanged: _alertEnabled
                            ? (v) =>
                                setState(() => _urgentLevel = v ?? false)
                            : null,
                    ),
                ],
            ),
        );
    }
}
