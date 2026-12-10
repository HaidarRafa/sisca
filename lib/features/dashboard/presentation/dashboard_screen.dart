import 'package:material_ui/material_ui.dart';

/// Placeholder Dashboard pengurus (PRD §9, Fase 2 / F7).
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: const Center(child: Text('Kerangka Dashboard Pengurus.')),
    );
  }
}
