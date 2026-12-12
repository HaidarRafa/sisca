import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/booking_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/application/auth_providers.dart';
import '../application/booking_controller.dart';
import '../application/booking_providers.dart';
import 'widgets/booking_status_chip.dart';

/// Detail satu Booking; pemilik `pending` bisa membatalkan (BR-3).
class BookingDetailScreen extends ConsumerWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<BookingModel?> async = ref.watch(
      bookingProvider(bookingId),
    );

    return AppShellScaffold(
      currentRoute: AppRoutes.bookings,
      title: 'Detail Booking',
      child: async.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: <Widget>[
              SkeletonBox(height: 32),
              SizedBox(height: 16),
              SkeletonBox(height: 140),
              SizedBox(height: 16),
              SkeletonBox(height: 100),
            ],
          ),
        ),
        error: (Object error, StackTrace stack) => EmptyState(
          icon: Icons.cloud_off,
          title: 'Gagal memuat Booking',
          message: 'Periksa koneksi lalu coba lagi.',
          actionLabel: 'Coba Lagi',
          onAction: () => ref.invalidate(bookingProvider(bookingId)),
        ),
        data: (BookingModel? booking) {
          if (booking == null) {
            return const EmptyState(
              icon: Icons.receipt_long,
              title: 'Booking tidak ditemukan',
              message: 'Data mungkin sudah dihapus atau tautan tidak valid.',
            );
          }
          return _BookingDetail(booking: booking);
        },
      ),
    );
  }
}

class _BookingDetail extends ConsumerWidget {
  const _BookingDetail({required this.booking});

  final BookingModel booking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final UserModel? user = ref.watch(authStateProvider).value;
    final BookingActionState action = ref.watch(bookingControllerProvider);
    final bool isOwner = user != null && user.uid == booking.userId;
    final bool canCancel = isOwner && booking.status == BookingStatus.pending;
    final bool late = booking.isLateAt(DateTime.now());

    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            BookingStatusChip(status: booking.status),
            if (late)
              StatusChip(
                label: 'Terlambat',
                color: theme.colorScheme.error,
                icon: Icons.schedule,
              ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: <Widget>[
                _InfoRow(
                  icon: Icons.person_outline,
                  label: 'Pemohon',
                  value: '${booking.userName} (${booking.nim})',
                ),
                _InfoRow(
                  icon: Icons.calendar_month,
                  label: 'Tanggal pinjam',
                  value: Formatters.date(booking.borrowDate),
                ),
                _InfoRow(
                  icon: Icons.event_available,
                  label: 'Tanggal kembali',
                  value: Formatters.date(booking.returnDate),
                ),
                _InfoRow(
                  icon: Icons.notes,
                  label: 'Tujuan',
                  value: booking.purpose,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Barang', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: <Widget>[
              for (final BookingItem line in booking.items)
                ListTile(
                  title: Text(line.name),
                  trailing: Text('${line.qty}'),
                ),
            ],
          ),
        ),
        if (booking.status == BookingStatus.rejected &&
            booking.rejectReason != null) ...<Widget>[
          const SizedBox(height: 16),
          Card(
            color: theme.colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Alasan ditolak',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    booking.rejectReason!,
                    style: TextStyle(color: theme.colorScheme.onErrorContainer),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (action.errorMessage != null) ...<Widget>[
          const SizedBox(height: 16),
          Text(
            action.errorMessage!,
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ],
        if (canCancel) ...<Widget>[
          const SizedBox(height: 24),
          FilledButton.tonalIcon(
            onPressed: action.isLoading
                ? null
                : () => _cancel(context, ref),
            icon: const Icon(Icons.cancel_outlined),
            label: const Text('Batalkan Booking'),
          ),
        ],
        const SizedBox(height: 16),
      ],
    );
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final bool ok = await ref
        .read(bookingControllerProvider.notifier)
        .cancelBooking(booking.id);
    if (!context.mounted) {
      return;
    }
    final String? error = ref.read(bookingControllerProvider).errorMessage;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Booking dibatalkan.' : (error ?? 'Gagal membatalkan Booking.'),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(label, style: theme.textTheme.bodySmall),
      subtitle: Text(value, style: theme.textTheme.bodyLarge),
    );
  }
}
