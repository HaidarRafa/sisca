import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/empty_state.dart';

/// Daftar inventaris (PRD §9). Konten dibangun pada F2.
class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppShellScaffold(
      currentRoute: AppRoutes.inventory,
      title: 'Inventaris',
      child: EmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'Belum ada barang',
        message: 'Data inventaris akan tampil di sini.',
      ),
    );
  }
}
