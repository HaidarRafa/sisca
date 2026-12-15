import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/booking_model.dart';
import '../../../core/models/booking_transition.dart';
import '../../../core/models/user_model.dart';
import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';
import '../../../core/utils/booking_rules.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/issue_notice_card.dart';
import '../../../core/widgets/reason_input_dialog.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/widgets/status_chip.dart';
import '../../approval/application/approval_controller.dart';
import '../../approval/presentation/widgets/reject_dialog.dart';
import '../../auth/application/auth_providers.dart';
import '../application/booking_controller.dart';
import '../application/booking_providers.dart';
import 'widgets/booking_status_chip.dart';

/// Detail satu Booking; aksi mengikuti status dan role (PRD §9, §10 F3/F4).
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
    final ApprovalActionState approval = ref.watch(approvalControllerProvider);

    final bool isAdmin = user?.isAdmin ?? false;
    final bool isOwner = user != null && user.uid == booking.userId;
    final bool canManage = isOwner || isAdmin;
    final bool isPending = booking.status == BookingStatus.pending;
    final bool isApproved = booking.status == BookingStatus.approved;
    final bool isInUse = booking.status == BookingStatus.inUse;
    final bool isAwaitingReturn =
        booking.status == BookingStatus.awaitingReturn;
    final bool late = booking.isLateAt(DateTime.now());

    final bool canCancel = canManage && (isPending || isApproved);
    final bool canApprove = isAdmin && isPending;
    final bool canPickUp = isAdmin && isApproved;
    final bool canRequestReturn = isOwner && isInUse;
    final bool canVerify = isAdmin && isAwaitingReturn;
    final bool busy = action.isLoading || approval.isLoading;
    final String? errorMessage = approval.errorMessage ?? action.errorMessage;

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
                if (booking.returnedAt != null)
                  _InfoRow(
                    icon: Icons.assignment_turned_in_outlined,
                    label: 'Dikembalikan',
                    value: Formatters.date(booking.returnedAt!),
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
                ListTile(title: Text(line.name), trailing: Text('${line.qty}')),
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
        if (booking.status == BookingStatus.cancelled &&
            booking.cancelReason != null) ...<Widget>[
          const SizedBox(height: 16),
          Card(
            color: theme.colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Alasan dibatalkan',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    booking.cancelReason!,
                    style: TextStyle(color: theme.colorScheme.onErrorContainer),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (booking.hasIssue &&
            booking.status == BookingStatus.completedWithNotes) ...<Widget>[
          const SizedBox(height: 16),
          IssueNoticeCard(
            booking: booking,
            action: isAdmin && BookingRules.hasUnresolvedIssue(booking)
                ? FilledButton.icon(
                    onPressed: busy ? null : () => _resolveIssue(context, ref),
                    icon: const Icon(Icons.verified_outlined),
                    label: const Text('Tandai Tanggung Jawab Selesai'),
                  )
                : null,
          ),
        ] else if (booking.verifierNote != null &&
            booking.verifierNote!.isNotEmpty) ...<Widget>[
          const SizedBox(height: 16),
          Card(
            color: theme.colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Catatan verifikasi',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    booking.verifierNote!,
                    style: TextStyle(
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (errorMessage != null) ...<Widget>[
          const SizedBox(height: 16),
          Text(errorMessage, style: TextStyle(color: theme.colorScheme.error)),
        ],
        if (canApprove) ...<Widget>[
          const SizedBox(height: 24),
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton.icon(
                  onPressed: busy ? null : () => _approve(context, ref),
                  icon: const Icon(Icons.check),
                  label: const Text('Setujui'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: busy ? null : () => _reject(context, ref),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  icon: const Icon(Icons.close),
                  label: const Text('Tolak'),
                ),
              ),
            ],
          ),
        ],
        if (canPickUp) ...<Widget>[
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: busy ? null : () => _markPickedUp(context, ref),
            icon: const Icon(Icons.delivery_dining_outlined),
            label: const Text('Sudah diambil'),
          ),
        ],
        if (canRequestReturn) ...<Widget>[
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: busy ? null : () => _requestReturn(context, ref),
            icon: const Icon(Icons.keyboard_return),
            label: const Text('Ajukan Kembali'),
          ),
        ],
        if (canVerify) ...<Widget>[
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: busy ? null : () => _verifyReturn(context),
            icon: const Icon(Icons.assignment_turned_in_outlined),
            label: const Text('Verifikasi Pengembalian'),
          ),
        ],
        if (canCancel) ...<Widget>[
          const SizedBox(height: 16),
          FilledButton.tonalIcon(
            onPressed: busy ? null : () => _cancel(context, ref),
            icon: const Icon(Icons.cancel_outlined),
            label: const Text('Batalkan Booking'),
          ),
        ],
        const SizedBox(height: 16),
      ],
    );
  }

  Future<void> _approve(BuildContext context, WidgetRef ref) {
    return _runApproval(
      context,
      ref,
      () => ref.read(approvalControllerProvider.notifier).approve(booking.id),
      'Booking disetujui.',
    );
  }

  Future<void> _markPickedUp(BuildContext context, WidgetRef ref) {
    return _runApproval(
      context,
      ref,
      () => ref
          .read(approvalControllerProvider.notifier)
          .markPickedUp(booking.id),
      'Barang ditandai sudah diambil.',
    );
  }

  Future<void> _requestReturn(BuildContext context, WidgetRef ref) async {
    final bool ok = await ref
        .read(bookingControllerProvider.notifier)
        .requestReturn(booking.id);
    if (!context.mounted) {
      return;
    }
    final String? error = ref.read(bookingControllerProvider).errorMessage;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Pengembalian diajukan. Menunggu verifikasi pengurus.'
              : (error ?? 'Gagal mengajukan pengembalian.'),
        ),
      ),
    );
    ref.read(bookingControllerProvider.notifier).clearError();
  }

  void _verifyReturn(BuildContext context) {
    context.push(AppRoutes.bookingVerifyPath(booking.id));
  }

  Future<void> _reject(BuildContext context, WidgetRef ref) async {
    final String? reason = await showRejectDialog(context);
    if (reason == null || !context.mounted) {
      return;
    }
    await _runApproval(
      context,
      ref,
      () => ref
          .read(approvalControllerProvider.notifier)
          .reject(booking.id, reason),
      'Booking ditolak.',
    );
  }

  Future<void> _resolveIssue(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Tandai tanggung jawab selesai?'),
        content: const Text(
          'Pastikan anggota sudah menyelesaikan tanggung jawab kerusakan/kehilangan.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Ya, Selesai'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    await _runApproval(
      context,
      ref,
      () => ref
          .read(approvalControllerProvider.notifier)
          .resolveIssue(booking.id),
      'Tanggung jawab ditandai selesai.',
    );
  }

  Future<void> _runApproval(
    BuildContext context,
    WidgetRef ref,
    Future<bool> Function() action,
    String successMessage,
  ) async {
    final bool ok = await action();
    if (!context.mounted) {
      return;
    }
    final String? error = ref.read(approvalControllerProvider).errorMessage;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? successMessage : (error ?? 'Terjadi kesalahan.')),
      ),
    );
    ref.read(approvalControllerProvider.notifier).clearError();
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    if (booking.status == BookingStatus.approved) {
      // BR-7: batal setelah disetujui wajib beralasan.
      final String? reason = await showReasonDialog(
        context,
        title: 'Batalkan Booking?',
        label: 'Alasan pembatalan',
        helper:
            'Minimal 5 karakter, akan tampil ke anggota. '
            'Stok pesanan akan dilepas.',
        confirmLabel: 'Ya, Batalkan',
        validator: cancelReasonError,
      );
      if (reason == null || !context.mounted) {
        return;
      }
      await _runCancel(context, ref, reason: reason);
      return;
    }

    await _runCancel(context, ref);
  }

  Future<void> _runCancel(
    BuildContext context,
    WidgetRef ref, {
    String? reason,
  }) async {
    final bool ok = await ref
        .read(bookingControllerProvider.notifier)
        .cancelBooking(booking.id, reason: reason);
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
