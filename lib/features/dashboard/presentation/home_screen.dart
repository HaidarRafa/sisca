import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';

/// Beranda anggota (PRD §9, Fase 1).
///
/// Tombol Pinjam Barang, Pakai SC, dan Booking aktif diisi pada fase fitur.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppShellScaffold(
      currentRoute: AppRoutes.home,
      title: 'Beranda',
      child: Center(child: Text('Kerangka Beranda Anggota.')),
    );
  }
}
