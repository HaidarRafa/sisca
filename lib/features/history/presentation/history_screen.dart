import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/empty_state.dart';

/// Riwayat (PRD §9). Konten dibangun pada F7.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppShellScaffold(
      currentRoute: AppRoutes.history,
      title: 'Riwayat',
      child: EmptyState(
        icon: Icons.history,
        title: 'Belum ada riwayat',
        message: 'Riwayat Booking dan penggunaan SC akan tampil di sini.',
      ),
    );
  }
}
