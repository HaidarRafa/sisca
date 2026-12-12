import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/booking_model.dart';
import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeleton.dart';
import '../application/booking_providers.dart';
import 'widgets/booking_card.dart';

/// Daftar Booking milik anggota, terbaru dulu (PRD §9, F3).
class BookingsScreen extends ConsumerWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<BookingModel>> bookingsAsync = ref.watch(
      myBookingsProvider,
    );

    return AppShellScaffold(
      currentRoute: AppRoutes.bookings,
      title: 'Booking Saya',
      child: bookingsAsync.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 6,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, _) => const SkeletonBox(height: 120),
        ),
        error: (Object error, StackTrace stack) => EmptyState(
          icon: Icons.cloud_off,
          title: 'Gagal memuat Booking',
          message: 'Periksa koneksi lalu coba lagi.',
          actionLabel: 'Coba Lagi',
          onAction: () => ref.invalidate(myBookingsProvider),
        ),
        data: (List<BookingModel> bookings) {
          if (bookings.isEmpty) {
            return EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Belum ada Booking',
              message: 'Booking yang kamu buat akan tampil di sini.',
              actionLabel: 'Pinjam Barang',
              onAction: () => context.push(AppRoutes.bookingNew),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: bookings.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (BuildContext context, int index) {
              final BookingModel booking = bookings[index];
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
