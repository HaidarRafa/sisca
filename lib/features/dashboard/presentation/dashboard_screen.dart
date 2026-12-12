import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';

/// Dashboard pengurus (PRD §9, Fase 2 / F7).
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppShellScaffold(
      currentRoute: AppRoutes.dashboard,
      title: 'Dashboard',
      child: Center(child: Text('Kerangka Dashboard Pengurus.')),
    );
  }
}
