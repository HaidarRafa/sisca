import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/booking_model.dart';
import '../../../core/models/booking_transition.dart';
import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';
import '../../../core/utils/booking_rules.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/widgets/status_chip.dart';
import '../../approval/application/approval_controller.dart';
import '../application/booking_providers.dart';
import 'widgets/booking_status_chip.dart';

/// Verifikasi pengembalian oleh pengurus (PRD §9, §10 F5).
///
/// Pengurus memeriksa barang, mencatat jumlah rusak/hilang per barang, memilih
/// Selesai atau Selesai dengan Catatan, lalu stok dikembalikan (BR-6).
class VerifyReturnScreen extends ConsumerWidget {
  const VerifyReturnScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<BookingModel?> async = ref.watch(
      bookingProvider(bookingId),
    );

    return AppShellScaffold(
      currentRoute: AppRoutes.approvals,
      title: 'Verifikasi Pengembalian',
      child: async.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: <Widget>[
              SkeletonBox(height: 32),
              SizedBox(height: 16),
              SkeletonBox(height: 160),
              SizedBox(height: 16),
              SkeletonBox(height: 120),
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
          if (booking.status != BookingStatus.awaitingReturn) {
            return const EmptyState(
              icon: Icons.assignment_turned_in_outlined,
              title: 'Tidak ada yang perlu diverifikasi',
              message:
                  'Booking ini tidak berada pada status menunggu '
                  'verifikasi pengembalian.',
            );
          }
          return _VerifyReturnForm(booking: booking);
        },
      ),
    );
  }
}

class _ReturnLine {
  const _ReturnLine({
    required this.itemId,
    required this.name,
    required this.qty,
  });

  final String itemId;
  final String name;
  final int qty;
}

class _VerifyReturnForm extends ConsumerStatefulWidget {
  const _VerifyReturnForm({required this.booking});

  final BookingModel booking;

  @override
  ConsumerState<_VerifyReturnForm> createState() => _VerifyReturnFormState();
}

class _VerifyReturnFormState extends ConsumerState<_VerifyReturnForm> {
  late final List<_ReturnLine> _lines;
  late final Map<String, int> _damaged;
  final TextEditingController _noteController = TextEditingController();
  String? _noteError;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final Map<String, int> qtyById = <String, int>{};
    final Map<String, String> nameById = <String, String>{};
    for (final BookingItem line in widget.booking.items) {
      qtyById[line.itemId] = (qtyById[line.itemId] ?? 0) + line.qty;
      nameById[line.itemId] = line.name;
    }
    _lines = <_ReturnLine>[
      for (final MapEntry<String, int> entry in qtyById.entries)
        _ReturnLine(
          itemId: entry.key,
          name: nameById[entry.key] ?? entry.key,
          qty: entry.value,
        ),
    ];
    _damaged = <String, int>{
      for (final _ReturnLine line in _lines) line.itemId: 0,
    };
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  int get _totalDamaged =>
      _damaged.values.fold(0, (int sum, int value) => sum + value);

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ApprovalActionState action = ref.watch(approvalControllerProvider);
    final bool busy = _submitting || action.isLoading;
    final BookingModel booking = widget.booking;
    final bool late = BookingRules.isOverdueAt(
      returnDate: booking.returnDate,
      now: DateTime.now(),
    );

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
        if (late) ...<Widget>[
          const SizedBox(height: 12),
          Text(
            'Pengembalian melewati tanggal kembali. Jumlah keterlambatan '
            'anggota akan bertambah setelah diverifikasi.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text('Kondisi barang', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          'Catat jumlah barang yang rusak atau hilang.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: <Widget>[
              for (final _ReturnLine line in _lines)
                ListTile(
                  title: Text(line.name),
                  subtitle: Text('Dipinjam: ${line.qty}'),
                  trailing: _DamageStepper(
                    value: _damaged[line.itemId] ?? 0,
                    max: line.qty,
                    enabled: !busy,
                    onChanged: (int value) {
                      setState(() => _damaged[line.itemId] = value);
                    },
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _noteController,
          enabled: !busy,
          maxLines: 4,
          textInputAction: TextInputAction.newline,
          decoration: InputDecoration(
            labelText: 'Catatan verifikasi',
            hintText: 'Contoh: 1 kursi rusak pada bagian kaki.',
            helperText: _totalDamaged > 0
                ? 'Wajib diisi karena ada barang rusak/hilang.'
                : 'Wajib diisi bila memilih Selesai dengan Catatan.',
            errorText: _noteError,
            border: const OutlineInputBorder(),
          ),
          onChanged: (_) {
            if (_noteError != null) {
              setState(() => _noteError = null);
            }
          },
        ),
        if (_totalDamaged > 0) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            'Total rusak/hilang: $_totalDamaged. Stok rusak akan ditambah dan '
            'gunakan Selesai dengan Catatan.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
        if (action.errorMessage != null) ...<Widget>[
          const SizedBox(height: 12),
          Text(
            action.errorMessage!,
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ],
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: busy || _totalDamaged > 0
              ? null
              : () => _submit(withNotes: false),
          icon: const Icon(Icons.task_alt),
          label: const Text('Selesai'),
        ),
        const SizedBox(height: 12),
        FilledButton.tonalIcon(
          onPressed: busy ? null : () => _submit(withNotes: true),
          icon: const Icon(Icons.edit_note),
          label: const Text('Selesai dengan Catatan'),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Future<void> _submit({required bool withNotes}) async {
    final bool mustNote = withNotes || _totalDamaged > 0;
    final String? noteError = verifierNoteError(
      _noteController.text,
      withNotes: mustNote,
    );
    if (noteError != null) {
      setState(() => _noteError = noteError);
      return;
    }
    setState(() {
      _noteError = null;
      _submitting = true;
    });

    final bool ok = await ref
        .read(approvalControllerProvider.notifier)
        .verifyReturn(
          widget.booking.id,
          withNotes: withNotes,
          note: _noteController.text.trim(),
          damagedByItem: Map<String, int>.from(_damaged),
        );

    if (!mounted) {
      return;
    }
    setState(() => _submitting = false);

    final String? error = ref.read(approvalControllerProvider).errorMessage;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Pengembalian diverifikasi.'
              : (error ?? 'Gagal menyelesaikan pengembalian.'),
        ),
      ),
    );
    ref.read(approvalControllerProvider.notifier).clearError();
    if (ok) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.approvals);
      }
    }
  }
}

class _DamageStepper extends StatelessWidget {
  const _DamageStepper({
    required this.value,
    required this.max,
    required this.enabled,
    required this.onChanged,
  });

  final int value;
  final int max;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IconButton(
          onPressed: enabled && value > 0 ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove_circle_outline),
          tooltip: 'Kurangi',
        ),
        Text('$value', style: Theme.of(context).textTheme.titleMedium),
        IconButton(
          onPressed: enabled && value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add_circle_outline),
          tooltip: 'Tambah',
        ),
      ],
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
