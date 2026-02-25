import 'package:flutter/material.dart';

/// 预警记录列表页面占位。
class AlertListPage extends StatelessWidget {
    const AlertListPage({super.key});

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(title: const Text('预警记录')),
            body: const Center(child: Text('预警记录页面')),
        );
    }
}
