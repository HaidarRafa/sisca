import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/booking_model.dart';
import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';
import '../../../core/utils/booking_rules.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeleton.dart';
import '../application/booking_providers.dart';
import 'widgets/booking_card.dart';

enum _HistoryFilter { all, completed, cancelled, rejected }

/// Riwayat Booking anggota (selesai/ditolak/dibatalkan).
class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});

  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen> {
  _HistoryFilter _filter = _HistoryFilter.all;

  bool _isHistory(BookingModel booking) {
    if (booking.status == BookingStatus.completed ||
        booking.status == BookingStatus.rejected ||
        booking.status == BookingStatus.cancelled) {
      return true;
    }
    return booking.status == BookingStatus.completedWithNotes &&
        !BookingRules.hasUnresolvedIssue(booking);
  }

  bool _matchesFilter(BookingModel booking) {
    switch (_filter) {
      case _HistoryFilter.all:
        return true;
      case _HistoryFilter.completed:
        return booking.status == BookingStatus.completed ||
            booking.status == BookingStatus.completedWithNotes;
      case _HistoryFilter.cancelled:
        return booking.status == BookingStatus.cancelled;
      case _HistoryFilter.rejected:
        return booking.status == BookingStatus.rejected;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final AsyncValue<List<BookingModel>> bookingsAsync = ref.watch(
      myBookingsProvider,
    );

    return AppShellScaffold(
      currentRoute: AppRoutes.bookings,
      title: 'Riwayat',
      child: bookingsAsync.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 6,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, _) => const SkeletonBox(height: 120),
        ),
        error: (Object error, StackTrace stack) => EmptyState(
          icon: Icons.cloud_off,
          title: 'Gagal memuat riwayat',
          message: 'Periksa koneksi lalu coba lagi.',
          actionLabel: 'Coba Lagi',
          onAction: () => ref.invalidate(myBookingsProvider),
        ),
        data: (List<BookingModel> bookings) {
          final List<BookingModel> history = bookings
              .where(_isHistory)
              .toList(growable: false);

          if (history.isEmpty) {
            return RefreshIndicator(
              color: theme.colorScheme.primary,
              backgroundColor: isDark
                  ? theme.colorScheme.surfaceContainerHigh
                  : theme.colorScheme.surface,
              onRefresh: () async {
                ref.invalidate(myBookingsProvider);
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const <Widget>[
                  SizedBox(height: 40),
                  EmptyState(
                    icon: Icons.history,
                    title: 'Belum ada riwayat',
                    message: 'Booking yang sudah selesai akan tampil di sini.',
                  ),
                ],
              ),
            );
          }

          final List<BookingModel> filtered = history
              .where(_matchesFilter)
              .toList(growable: false);

          return RefreshIndicator(
            color: theme.colorScheme.primary,
            backgroundColor: isDark
                ? theme.colorScheme.surfaceContainerHigh
                : theme.colorScheme.surface,
            onRefresh: () async {
              ref.invalidate(myBookingsProvider);
            },
            child: Column(
              children: <Widget>[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Row(
                    children: <Widget>[
                      ChoiceChip(
                        label: const Text('Semua'),
                        selected: _filter == _HistoryFilter.all,
                        onSelected: (_) =>
                            setState(() => _filter = _HistoryFilter.all),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Selesai'),
                        selected: _filter == _HistoryFilter.completed,
                        onSelected: (_) =>
                            setState(() => _filter = _HistoryFilter.completed),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Dibatalkan'),
                        selected: _filter == _HistoryFilter.cancelled,
                        onSelected: (_) =>
                            setState(() => _filter = _HistoryFilter.cancelled),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Ditolak'),
                        selected: _filter == _HistoryFilter.rejected,
                        onSelected: (_) =>
                            setState(() => _filter = _HistoryFilter.rejected),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const <Widget>[
                            SizedBox(height: 40),
                            EmptyState(
                              icon: Icons.search_off,
                              title: 'Tidak ada riwayat yang cocok',
                              message: 'Coba pilih filter riwayat yang lain.',
                            ),
                          ],
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.all(16),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (BuildContext context, int index) {
                            final BookingModel booking = filtered[index];
                            return BookingCard(
                              booking: booking,
                              onTap: () => context.push(
                                AppRoutes.bookingDetailPath(booking.id),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
