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

enum _ApprovalTab { pending, approved }

/// Daftar Persetujuan pengurus (PRD §9, §10 F4).
///
/// Tab "Menunggu" memberi aksi Setujui/Tolak; tab "Disetujui" memberi aksi
/// "Sudah diambil".
class ApprovalsScreen extends ConsumerStatefulWidget {
  const ApprovalsScreen({super.key});

  @override
  ConsumerState<ApprovalsScreen> createState() => _ApprovalsScreenState();
}

class _ApprovalsScreenState extends ConsumerState<ApprovalsScreen> {
  _ApprovalTab _tab = _ApprovalTab.pending;

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<BookingModel>> pendingAsync = ref.watch(
      pendingBookingsProvider,
    );
    final AsyncValue<List<BookingModel>> approvedAsync = ref.watch(
      approvedBookingsProvider,
    );
    final ApprovalActionState action = ref.watch(approvalControllerProvider);

    final int? pendingCount = pendingAsync.value?.length;
    final int? approvedCount = approvedAsync.value?.length;

    return AppShellScaffold(
      currentRoute: AppRoutes.approvals,
      title: 'Persetujuan',
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: SegmentedButton<_ApprovalTab>(
              segments: <ButtonSegment<_ApprovalTab>>[
                ButtonSegment<_ApprovalTab>(
                  value: _ApprovalTab.pending,
                  icon: const Icon(Icons.hourglass_top),
                  label: Text(
                    pendingCount == null
                        ? 'Menunggu'
                        : 'Menunggu ($pendingCount)',
                  ),
                ),
                ButtonSegment<_ApprovalTab>(
                  value: _ApprovalTab.approved,
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(
                    approvedCount == null
                        ? 'Disetujui'
                        : 'Disetujui ($approvedCount)',
                  ),
                ),
              ],
              selected: <_ApprovalTab>{_tab},
              onSelectionChanged: (Set<_ApprovalTab> selection) {
                setState(() => _tab = selection.first);
              },
            ),
          ),
          Expanded(
            child: _tab == _ApprovalTab.pending
                ? _buildList(
                    pendingAsync,
                    emptyIcon: Icons.fact_check_outlined,
                    emptyTitle: 'Tidak ada yang perlu disetujui',
                    emptyMessage: 'Booking yang menunggu persetujuan akan tampil di sini.',
                    onRetry: () => ref.invalidate(pendingBookingsProvider),
                    isPending: true,
                    isBusy: action.isLoading,
                  )
                : _buildList(
                    approvedAsync,
                    emptyIcon: Icons.inventory_outlined,
                    emptyTitle: 'Belum ada Booking disetujui',
                    emptyMessage:
                        'Booking yang disetujui dan menunggu diambil akan '
                        'tampil di sini.',
                    onRetry: () => ref.invalidate(approvedBookingsProvider),
                    isPending: false,
                    isBusy: action.isLoading,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(
    AsyncValue<List<BookingModel>> async, {
    required IconData emptyIcon,
    required String emptyTitle,
    required String emptyMessage,
    required VoidCallback onRetry,
    required bool isPending,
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
              onApprove: isPending ? () => _approve(booking) : null,
              onReject: isPending ? () => _reject(booking) : null,
              onPickedUp: isPending ? null : () => _markPickedUp(booking),
            );
          },
        );
      },
    );
  }

  Future<void> _approve(BookingModel booking) {
    return _run(
      () => ref.read(approvalControllerProvider.notifier).approve(booking.id),
      'Booking disetujui.',
    );
  }

  Future<void> _markPickedUp(BookingModel booking) {
    return _run(
      () => ref
          .read(approvalControllerProvider.notifier)
          .markPickedUp(booking.id),
      'Barang ditandai sudah diambil.',
    );
  }

  Future<void> _reject(BookingModel booking) async {
    final String? reason = await showRejectDialog(context);
    if (reason == null || !mounted) {
      return;
    }
    await _run(
      () => ref
          .read(approvalControllerProvider.notifier)
          .reject(booking.id, reason),
      'Booking ditolak.',
    );
  }

  Future<void> _run(
    Future<bool> Function() action,
    String successMessage,
  ) async {
    final bool ok = await action();
    if (!mounted) {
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
