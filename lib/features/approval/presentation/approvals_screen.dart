import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/booking_model.dart';
import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeleton.dart';
import '../application/approval_controller.dart';
import '../application/approval_providers.dart';
import 'widgets/approval_card.dart';
import 'widgets/reject_dialog.dart';

enum _CardAction { approveReject, pickedUp, verify, resolveIssue }

/// Daftar Persetujuan pengurus (PRD §9, §10 F4/F5).
class ApprovalsScreen extends ConsumerWidget {
  const ApprovalsScreen({super.key, this.initialTab});

  final String? initialTab;

  int _initialIndex() {
    switch (initialTab) {
      case 'approved':
        return 1;
      case 'returns':
        return 2;
      case 'issues':
        return 3;
      case 'pending':
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<BookingModel>> pendingAsync = ref.watch(
      pendingBookingsProvider,
    );
    final AsyncValue<List<BookingModel>> approvedAsync = ref.watch(
      approvedBookingsProvider,
    );
    final AsyncValue<List<BookingModel>> returnsAsync = ref.watch(
      awaitingReturnBookingsProvider,
    );
    final AsyncValue<List<BookingModel>> issuesAsync = ref.watch(
      unresolvedIssueBookingsProvider,
    );
    final ApprovalActionState action = ref.watch(approvalControllerProvider);

    String label(String name, int? count) =>
        count == null ? name : '$name ($count)';

    return DefaultTabController(
      length: 4,
      initialIndex: _initialIndex(),
      child: AppShellScaffold(
        currentRoute: AppRoutes.approvals,
        title: 'Persetujuan',
        child: Column(
          children: <Widget>[
            Material(
              color: Theme.of(context).colorScheme.surface,
              child: TabBar(
                isScrollable: false,
                labelPadding: EdgeInsets.zero,
                tabs: <Widget>[
                  Tab(text: label('Menunggu', pendingAsync.value?.length)),
                  Tab(text: label('Disetujui', approvedAsync.value?.length)),
                  Tab(text: label('Kembali', returnsAsync.value?.length)),
                  Tab(text: label('Masalah', issuesAsync.value?.length)),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: <Widget>[
                  _buildList(
                    context,
                    ref,
                    pendingAsync,
                    emptyIcon: Icons.fact_check_outlined,
                    emptyTitle: 'Tidak ada yang perlu disetujui',
                    emptyMessage: 'Booking yang menunggu persetujuan akan tampil di sini.',
                    onRetry: () => ref.invalidate(pendingBookingsProvider),
                    cardAction: _CardAction.approveReject,
                    isBusy: action.isLoading,
                  ),
                  _buildList(
                    context,
                    ref,
                    approvedAsync,
                    emptyIcon: Icons.inventory_outlined,
                    emptyTitle: 'Belum ada Booking disetujui',
                    emptyMessage:
                        'Booking yang disetujui dan menunggu diambil akan '
                        'tampil di sini.',
                    onRetry: () => ref.invalidate(approvedBookingsProvider),
                    cardAction: _CardAction.pickedUp,
                    isBusy: action.isLoading,
                  ),
                  _buildList(
                    context,
                    ref,
                    returnsAsync,
                    emptyIcon: Icons.assignment_turned_in_outlined,
                    emptyTitle: 'Tidak ada pengembalian menunggu',
                    emptyMessage:
                        'Booking yang menunggu verifikasi pengembalian akan '
                        'tampil di sini.',
                    onRetry: () =>
                        ref.invalidate(awaitingReturnBookingsProvider),
                    cardAction: _CardAction.verify,
                    isBusy: action.isLoading,
                  ),
                  _buildList(
                    context,
                    ref,
                    issuesAsync,
                    emptyIcon: Icons.verified_outlined,
                    emptyTitle: 'Tidak ada tanggung jawab menunggu',
                    emptyMessage:
                        'Booking dengan kerusakan/kehilangan yang belum selesai '
                        'akan tampil di sini.',
                    onRetry: () =>
                        ref.invalidate(unresolvedIssueBookingsProvider),
                    cardAction: _CardAction.resolveIssue,
                    isBusy: action.isLoading,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<BookingModel>> async, {
    required IconData emptyIcon,
    required String emptyTitle,
    required String emptyMessage,
    required VoidCallback onRetry,
    required _CardAction cardAction,
    required bool isBusy,
  }) {
    return async.when(
      loading: () => ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: 5,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, _) => const SkeletonBox(height: 150),
      ),
      error: (Object error, StackTrace stack) => EmptyState(
        icon: Icons.cloud_off,
        title: 'Gagal memuat Booking',
        message: 'Periksa koneksi lalu coba lagi.',
        actionLabel: 'Coba Lagi',
        onAction: onRetry,
      ),
      data: (List<BookingModel> bookings) {
        if (bookings.isEmpty) {
          return EmptyState(
            icon: emptyIcon,
            title: emptyTitle,
            message: emptyMessage,
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: bookings.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (BuildContext context, int index) {
            final BookingModel booking = bookings[index];
            return ApprovalCard(
              booking: booking,
              isBusy: isBusy,
              onTap: () =>
                  context.push(AppRoutes.bookingDetailPath(booking.id)),
              onApprove: cardAction == _CardAction.approveReject
                  ? () => _approve(context, ref, booking)
                  : null,
              onReject: cardAction == _CardAction.approveReject
                  ? () => _reject(context, ref, booking)
                  : null,
              onPickedUp: cardAction == _CardAction.pickedUp
                  ? () => _markPickedUp(context, ref, booking)
                  : null,
              onVerifyReturn: cardAction == _CardAction.verify
                  ? () => _verify(context, booking)
                  : null,
              onResolveIssue: cardAction == _CardAction.resolveIssue
                  ? () => _resolveIssue(context, ref, booking)
                  : null,
            );
          },
        );
      },
    );
  }

  Future<void> _approve(
    BuildContext context,
    WidgetRef ref,
    BookingModel booking,
  ) {
    return _run(
      context,
      ref,
      () => ref.read(approvalControllerProvider.notifier).approve(booking.id),
      'Booking disetujui.',
    );
  }

  void _verify(BuildContext context, BookingModel booking) {
    context.push(AppRoutes.bookingVerifyPath(booking.id));
  }

  Future<void> _markPickedUp(
    BuildContext context,
    WidgetRef ref,
    BookingModel booking,
  ) {
    return _run(
      context,
      ref,
      () => ref
          .read(approvalControllerProvider.notifier)
          .markPickedUp(booking.id),
      'Barang ditandai sudah diambil.',
    );
  }

  Future<void> _reject(
    BuildContext context,
    WidgetRef ref,
    BookingModel booking,
  ) async {
    final String? reason = await showRejectDialog(context);
    if (reason == null || !context.mounted) {
      return;
    }
    await _run(
      context,
      ref,
      () => ref
          .read(approvalControllerProvider.notifier)
          .reject(booking.id, reason),
      'Booking ditolak.',
    );
  }

  Future<void> _resolveIssue(
    BuildContext context,
    WidgetRef ref,
    BookingModel booking,
  ) async {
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
    await _run(
      context,
      ref,
      () => ref
          .read(approvalControllerProvider.notifier)
          .resolveIssue(booking.id),
      'Tanggung jawab ditandai selesai.',
    );
  }

  Future<void> _run(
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
}
