import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/booking_model.dart';
import '../../../core/models/item_model.dart';
import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeleton.dart';
import '../../inventory/application/inventory_providers.dart';
import '../application/dashboard_providers.dart';
import '../application/dashboard_summary.dart';
import 'widgets/in_use_card.dart';
import 'widgets/stat_card.dart';

/// Dashboard pengurus (PRD Â§9, F7-lite).
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<List<ItemModel>> itemsAsync = ref.watch(itemsProvider);
    final AsyncValue<List<BookingModel>> pendingAsync = ref.watch(
      dashboardPendingBookingsProvider,
    );
    final AsyncValue<List<BookingModel>> awaitingAsync = ref.watch(
      dashboardAwaitingReturnBookingsProvider,
    );
    final AsyncValue<List<BookingModel>> issuesAsync = ref.watch(
      dashboardUnresolvedIssueBookingsProvider,
    );
    final AsyncValue<List<BookingModel>> inUseAsync = ref.watch(
      inUseBookingsProvider,
    );

    final List<BookingModel> pending =
        pendingAsync.value ?? const <BookingModel>[];
    final List<BookingModel> awaiting =
        awaitingAsync.value ?? const <BookingModel>[];
    final List<BookingModel> issues =
        issuesAsync.value ?? const <BookingModel>[];
    final List<BookingModel> inUse = inUseAsync.value ?? const <BookingModel>[];
    final List<BookingModel> late = DashboardSummary.lateBookings(
      inUse,
      now: DateTime.now(),
    );
    final int actionCount = DashboardSummary.needsActionCount(
      pending: pending.length,
      awaitingReturn: awaiting.length,
      late: late.length,
      unresolvedIssues: issues.length,
    );

    return AppShellScaffold(
      currentRoute: AppRoutes.dashboard,
      title: 'Dashboard',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(
            actionCount == 0
                ? 'Perlu Tindakan'
                : 'Perlu Tindakan ($actionCount)',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: <Widget>[
                _ActionRow(
                  icon: Icons.hourglass_top,
                  label: 'Menunggu persetujuan',
                  count: pendingAsync.value?.length,
                  onTap: () => context.go(AppRoutes.approvalsTab('pending')),
                ),
                const Divider(height: 1),
                _ActionRow(
                  icon: Icons.assignment_turned_in_outlined,
                  label: 'Menunggu verifikasi kembali',
                  count: awaitingAsync.value?.length,
                  onTap: () => context.go(AppRoutes.approvalsTab('returns')),
                ),
                const Divider(height: 1),
                _ActionRow(
                  icon: Icons.warning_amber_rounded,
                  label: 'Tanggung jawab belum selesai',
                  count: issuesAsync.value?.length,
                  onTap: () => context.go(AppRoutes.approvalsTab('issues')),
                ),
                const Divider(height: 1),
                _ActionRow(
                  icon: Icons.schedule,
                  label: 'Terlambat dikembalikan',
                  count: inUseAsync.hasValue ? late.length : null,
                  onTap: () => context.go(AppRoutes.dashboard),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Statistik Barang', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          itemsAsync.when(
            loading: () => const _StatsSkeleton(),
            error: (Object error, StackTrace stack) => EmptyState(
              icon: Icons.cloud_off,
              title: 'Gagal memuat statistik',
              message: 'Periksa koneksi lalu coba lagi.',
              actionLabel: 'Coba Lagi',
              onAction: () => ref.invalidate(itemsProvider),
            ),
            data: (List<ItemModel> items) => GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.45,
              children: <Widget>[
                StatCard(
                  icon: Icons.inventory_2_outlined,
                  label: 'Total barang',
                  value: '${DashboardSummary.totalUnits(items)}',
                  color: theme.colorScheme.primary,
                ),
                StatCard(
                  icon: Icons.check_circle_outline,
                  label: 'Tersedia',
                  value: '${DashboardSummary.availableUnits(items)}',
                  color: AppColors.statusApproved,
                ),
                StatCard(
                  icon: Icons.play_circle_outline,
                  label: 'Sedang dipakai',
                  value: '${DashboardSummary.borrowedUnits(items)}',
                  color: AppColors.statusInUse,
                ),
                StatCard(
                  icon: Icons.build_outlined,
                  label: 'Rusak',
                  value: '${DashboardSummary.brokenUnits(items)}',
                  color: AppColors.statusRejected,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            inUseAsync.value == null
                ? 'Sedang Dipinjam'
                : 'Sedang Dipinjam (${inUse.length})',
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
          ...inUseAsync.when<List<Widget>>(
            loading: () => <Widget>[
              for (int i = 0; i < 2; i++) ...<Widget>[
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

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.label,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int? count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool highlight = (count ?? 0) > 0;
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (count == null)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: highlight
                    ? theme.colorScheme.errorContainer
                    : theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: highlight
                      ? theme.colorScheme.onErrorContainer
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right),
        ],
      ),
      onTap: onTap,
    );
  }
}

class _StatsSkeleton extends StatelessWidget {
  const _StatsSkeleton();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.45,
      children: const <Widget>[
        SkeletonBox(height: 96),
        SkeletonBox(height: 96),
        SkeletonBox(height: 96),
        SkeletonBox(height: 96),
      ],
    );
  }
}
