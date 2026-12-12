import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/empty_state.dart';

/// Booking Saya milik anggota (PRD §9). Konten dibangun pada F3.
class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppShellScaffold(
      currentRoute: AppRoutes.bookings,
      title: 'Booking Saya',
      child: EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'Belum ada Booking',
        message: 'Booking yang kamu buat akan tampil di sini.',
      ),
    );
  }
}
