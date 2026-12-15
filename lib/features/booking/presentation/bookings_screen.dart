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

/// Riwayat Booking anggota (selesai/ditolak/dibatalkan).
class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  bool _isHistory(BookingModel booking) {
    if (booking.status == BookingStatus.completed ||
        booking.status == BookingStatus.rejected ||
        booking.status == BookingStatus.cancelled) {
      return true;
    }
    return booking.status == BookingStatus.completedWithNotes &&
        !BookingRules.hasUnresolvedIssue(booking);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            return const EmptyState(
              icon: Icons.history,
              title: 'Belum ada riwayat',
              message: 'Booking yang sudah selesai akan tampil di sini.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: history.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (BuildContext context, int index) {
              final BookingModel booking = history[index];
              return BookingCard(
                booking: booking,
                onTap: () =>
                    context.push(AppRoutes.bookingDetailPath(booking.id)),
              );
            },
          );
        },
      ),
    );
  }
}
