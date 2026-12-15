import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/booking_model.dart';
import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';
import '../../../core/widgets/issue_notice_card.dart';
import '../../booking/application/booking_providers.dart';

/// Beranda anggota (PRD §9, Fase 1).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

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
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'Status Booking',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go(AppRoutes.bookings),
                        child: const Text('Lihat semua'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  bookingsAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    error: (Object error, StackTrace stack) => Text(
                      'Gagal memuat status Booking.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    data: (List<BookingModel> bookings) => _StatusSummary(
                      bookings: bookings,
                      onTap: () => context.go(AppRoutes.bookings),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusSummary extends StatelessWidget {
  const _StatusSummary({required this.bookings, required this.onTap});

  final List<BookingModel> bookings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    int count(BookingStatus status) =>
        bookings.where((BookingModel b) => b.status == status).length;

    final int pending = count(BookingStatus.pending);
    final int approved = count(BookingStatus.approved);
    final int inUse = count(BookingStatus.inUse);
    final int awaiting = count(BookingStatus.awaitingReturn);
    final int done =
        count(BookingStatus.completed) +
        count(BookingStatus.completedWithNotes);
    final int closed =
        count(BookingStatus.rejected) + count(BookingStatus.cancelled);

    final List<_StatusRowData> rows = <_StatusRowData>[
      _StatusRowData('Menunggu persetujuan', pending, Icons.hourglass_top),
      _StatusRowData(
        'Disetujui / siap diambil',
        approved,
        Icons.check_circle_outline,
      ),
      _StatusRowData('Sedang dipakai', inUse, Icons.play_circle_outline),
      _StatusRowData(
        'Menunggu verifikasi',
        awaiting,
        Icons.fact_check_outlined,
      ),
      _StatusRowData('Selesai', done, Icons.done_all),
      _StatusRowData('Ditolak / dibatalkan', closed, Icons.block),
    ];

    return Column(
      children: <Widget>[
        for (final _StatusRowData row in rows)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(row.icon, size: 20),
            title: Text(row.label),
            trailing: Text(''),
            onTap: onTap,
          ),
        if (bookings.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Belum ada Booking.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
      ],
    );
  }
}

class _StatusRowData {
  const _StatusRowData(this.label, this.count, this.icon);

  final String label;
  final int count;
  final IconData icon;
}
