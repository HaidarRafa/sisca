import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/booking_model.dart';
import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeleton.dart';
import '../application/dashboard_providers.dart';
import 'widgets/in_use_card.dart';

/// Dashboard pengurus (PRD §9). Untuk saat ini menampilkan ringkasan
/// "Sedang Dipinjam"; statistik & "Perlu tindakan" menyusul di F7.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<List<BookingModel>> async = ref.watch(
      inUseBookingsProvider,
    );
    final int? count = async.value?.length;

    return AppShellScaffold(
      currentRoute: AppRoutes.dashboard,
      title: 'Dashboard',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(
            count == null ? 'Sedang Dipinjam' : 'Sedang Dipinjam ($count)',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Barang yang sudah diambil dan belum dikembalikan.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          ...async.when<List<Widget>>(
            loading: () => <Widget>[
              for (int i = 0; i < 3; i++) ...<Widget>[
                const SkeletonBox(height: 160),
                const SizedBox(height: 12),
              ],
            ],
            error: (Object error, StackTrace stack) => <Widget>[
              EmptyState(
                icon: Icons.cloud_off,
                title: 'Gagal memuat data',
                message: 'Periksa koneksi lalu coba lagi.',
                actionLabel: 'Coba Lagi',
                onAction: () => ref.invalidate(inUseBookingsProvider),
              ),
            ],
            data: (List<BookingModel> bookings) {
              if (bookings.isEmpty) {
                return <Widget>[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Tidak ada barang yang sedang dipinjam.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ),
                ];
              }
              return <Widget>[
                for (final BookingModel booking in bookings)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: InUseCard(
                      booking: booking,
                      onTap: () =>
                          context.push(AppRoutes.bookingDetailPath(booking.id)),
                    ),
                  ),
              ];
            },
          ),
        ],
      ),
    );
  }
}
