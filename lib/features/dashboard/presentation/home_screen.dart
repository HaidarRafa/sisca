import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/booking_model.dart';
import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';
import '../../../core/utils/booking_rules.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/issue_notice_card.dart';
import '../../../core/widgets/skeleton.dart';
import '../../booking/application/booking_providers.dart';
import '../../booking/presentation/widgets/booking_card.dart';

/// Beranda anggota: menampilkan Booking aktif (PRD §9, Fase 1).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  bool _isActive(BookingModel booking) {
    if (booking.status == BookingStatus.pending ||
        booking.status == BookingStatus.approved ||
        booking.status == BookingStatus.inUse ||
        booking.status == BookingStatus.awaitingReturn) {
      return true;
    }
    return BookingRules.hasUnresolvedIssue(booking);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final List<BookingModel> issues = ref.watch(
      myUnresolvedIssueBookingsProvider,
    );
    final BookingModel? issue = issues.isEmpty ? null : issues.first;
    final AsyncValue<List<BookingModel>> bookingsAsync = ref.watch(
      myBookingsProvider,
    );

    return AppShellScaffold(
      currentRoute: AppRoutes.home,
      title: 'Beranda',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          if (issue != null) ...<Widget>[
            IssueNoticeCard(
              booking: issue,
              action: Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.tonal(
                  onPressed: () =>
                      context.push(AppRoutes.bookingDetailPath(issue.id)),
                  child: const Text('Lihat detail Booking'),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Mau meminjam barang?',
                    style: theme.textTheme.titleMedium,
                  ),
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
          const SizedBox(height: 20),
          Text('Booking Aktif', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          bookingsAsync.when(
            loading: () => const Column(
              children: <Widget>[
                SkeletonBox(height: 120),
                SizedBox(height: 12),
                SkeletonBox(height: 120),
              ],
            ),
            error: (Object error, StackTrace stack) => EmptyState(
              icon: Icons.cloud_off,
              title: 'Gagal memuat Booking',
              message: 'Periksa koneksi lalu coba lagi.',
              actionLabel: 'Coba Lagi',
              onAction: () => ref.invalidate(myBookingsProvider),
            ),
            data: (List<BookingModel> bookings) {
              final List<BookingModel> active = bookings
                  .where(_isActive)
                  .toList(growable: false);
              if (active.isEmpty) {
                return const EmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: 'Tidak ada booking aktif',
                  message: 'Booking yang sedang diproses atau dipakai akan tampil di sini.',
                );
              }
              return Column(
                children: <Widget>[
                  for (final BookingModel booking in active) ...<Widget>[
                    BookingCard(
                      booking: booking,
                      onTap: () =>
                          context.push(AppRoutes.bookingDetailPath(booking.id)),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
