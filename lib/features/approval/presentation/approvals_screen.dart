import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/empty_state.dart';

/// Daftar Persetujuan pengurus (PRD §9). Konten dibangun pada F4.
class ApprovalsScreen extends StatelessWidget {
  const ApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppShellScaffold(
      currentRoute: AppRoutes.approvals,
      title: 'Persetujuan',
      child: EmptyState(
        icon: Icons.fact_check_outlined,
        title: 'Tidak ada yang perlu disetujui',
        message: 'Booking yang menunggu persetujuan akan tampil di sini.',
      ),
    );
  }
}
