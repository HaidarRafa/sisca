import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';

/// Beranda anggota (PRD §9, Fase 1).
///
/// Tombol Pakai SC dan ringkasan Booking aktif menyusul di F6/F7.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return AppShellScaffold(
      currentRoute: AppRoutes.home,
      title: 'Beranda',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Mau meminjam barang?', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Pilih barang dari inventaris, tentukan tanggal, lalu kirim '
                    'Booking untuk disetujui pengurus.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => context.push(AppRoutes.bookingNew),
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text('Pinjam Barang'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
