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
    final bool isDark = theme.brightness == Brightness.dark;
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
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDark
                          ? theme.colorScheme.onSurface.withValues(alpha: 0.78)
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      FilledButton.icon(
                        onPressed: () => context.push(AppRoutes.bookingNew),
                        icon: const Icon(Icons.add_shopping_cart, size: 18),
                        label: const Text('Pinjam Barang'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => context.go(AppRoutes.inventory),
                        icon: const Icon(Icons.inventory_2_outlined, size: 18),
                        label: const Text('Lihat Inventaris'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          bookingsAsync.when(
            loading: () => const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Booking Aktif',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                SkeletonBox(height: 120),
                SizedBox(height: 12),
                SkeletonBox(height: 120),
              ],
            ),
            error: (Object error, StackTrace stack) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Booking Aktif', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                EmptyState(
                  icon: Icons.cloud_off,
                  title: 'Gagal memuat Booking',
                  message: 'Periksa koneksi lalu coba lagi.',
                  actionLabel: 'Coba Lagi',
                  onAction: () => ref.invalidate(myBookingsProvider),
                ),
              ],
            ),
            data: (List<BookingModel> bookings) {
              final List<BookingModel> active = bookings
                  .where(_isActive)
                  .toList(growable: false);
              final int pendingCount = active
                  .where((BookingModel b) => b.status == BookingStatus.pending)
                  .length;
              final int inUseCount = active
                  .where((BookingModel b) => b.status == BookingStatus.inUse)
                  .length;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text('Booking Aktif', style: theme.textTheme.titleMedium),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: active.isNotEmpty
                              ? theme.colorScheme.primaryContainer
                              : (isDark
                                  ? theme.colorScheme.surfaceContainerHigh
                                  : theme.colorScheme.surfaceContainerHighest),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          active.isNotEmpty
                              ? '${active.length} aktif'
                              : '0 aktif',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: active.isNotEmpty
                                ? theme.colorScheme.onPrimaryContainer
                                : theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    active.isNotEmpty
                        ? '$pendingCount diproses • $inUseCount sedang dipakai'
                        : 'Belum ada pengajuan pinjaman aktif saat ini',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isDark
                          ? theme.colorScheme.onSurface.withValues(alpha: 0.75)
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (active.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: EmptyState(
                          icon: Icons.inventory_2_outlined,
                          title: 'Tidak ada booking aktif',
                          message:
                              'Booking yang sedang diproses atau dipakai akan tampil di sini.',
                        ),
                      ),
                    )
                  else
                    Column(
                      children: <Widget>[
                        for (final BookingModel booking in active) ...<Widget>[
                          BookingCard(
                            booking: booking,
                            onTap: () => context
                                .push(AppRoutes.bookingDetailPath(booking.id)),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ],
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}


