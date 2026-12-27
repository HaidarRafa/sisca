import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/booking_model.dart';
import '../../../core/models/item_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/navigation/app_shell.dart';
import '../../../core/router/routes.dart';
import '../../../core/utils/booking_rules.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/application/auth_providers.dart';
import '../../inventory/application/inventory_providers.dart';
import '../application/booking_cart.dart';
import '../application/booking_controller.dart';
import '../application/booking_providers.dart';
import 'widgets/item_picker_sheet.dart';

/// Form membuat Booking barang (PRD §10 F3, BR-3/BR-4/BR-13).
class BookingFormScreen extends ConsumerStatefulWidget {
  const BookingFormScreen({super.key});

  @override
  ConsumerState<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends ConsumerState<BookingFormScreen> {
  final TextEditingController _purposeController = TextEditingController();
  late DateTime _borrowDate;
  late DateTime _returnDate;

  @override
  void initState() {
    super.initState();
    _borrowDate = BookingRules.dateOnly(DateTime.now());
    _returnDate = _borrowDate;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      ref.read(bookingCartProvider.notifier).clear();
      ref.read(bookingControllerProvider.notifier).clearError();
      _prefillPurpose();
    });
  }

  @override
  void dispose() {
    _purposeController.dispose();
    super.dispose();
  }

  DateTime get _today => BookingRules.dateOnly(DateTime.now());

  DateTime get _tomorrow => _today.add(const Duration(days: 1));

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<void> _prefillPurpose() async {
    final String? last = await ref
        .read(bookingPreferencesProvider)
        .lastPurpose();
    if (!mounted || last == null || _purposeController.text.isNotEmpty) {
      return;
    }
    _purposeController.text = last;
  }

  void _selectBorrow(DateTime value) {
    setState(() {
      _borrowDate = BookingRules.dateOnly(value);
      if (_returnDate.isBefore(_borrowDate)) {
        _returnDate = _borrowDate;
      }
    });
    ref.read(bookingControllerProvider.notifier).clearError();
  }

  Future<void> _pickBorrowDate() async {
    final DateTime now = _today;
    final DateTime initial = _borrowDate.isBefore(now) ? now : _borrowDate;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      helpText: 'Pilih tanggal pinjam',
    );
    if (picked != null) {
      _selectBorrow(picked);
    }
  }

  Future<void> _pickReturnDate() async {
    final DateTime initial = _returnDate.isBefore(_borrowDate)
        ? _borrowDate
        : _returnDate;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: _borrowDate,
      lastDate: _borrowDate.add(const Duration(days: 365)),
      helpText: 'Pilih tanggal kembali',
    );
    if (picked != null) {
      setState(() => _returnDate = BookingRules.dateOnly(picked));
      ref.read(bookingControllerProvider.notifier).clearError();
    }
  }

  Future<void> _openPicker() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext _) => const FractionallySizedBox(
        heightFactor: 0.75,
        child: ItemPickerSheet(),
      ),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final UserModel? user = ref.read(authStateProvider).value;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sesi berakhir. Silakan masuk kembali.')),
      );
      return;
    }

    final String? id = await ref
        .read(bookingControllerProvider.notifier)
        .createBooking(
          user: user,
          items: ref.read(bookingCartProvider),
          borrowDate: _borrowDate,
          returnDate: _returnDate,
          purpose: _purposeController.text,
        );
    if (!mounted || id == null) {
      return;
    }

    ref.read(bookingCartProvider.notifier).clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Booking terkirim. Menunggu persetujuan pengurus.'),
      ),
    );
    context.pushReplacement(AppRoutes.bookingDetailPath(id));
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final UserModel? user = ref.watch(authStateProvider).value;
    final List<BookingItem> cart = ref.watch(bookingCartProvider);
    final AsyncValue<List<ItemModel>> itemsAsync = ref.watch(itemsProvider);
    final BookingActionState action = ref.watch(bookingControllerProvider);
    final Map<String, ItemModel> itemsById = <String, ItemModel>{
      for (final ItemModel item in itemsAsync.value ?? const <ItemModel>[])
        item.id: item,
    };
    final bool isToday = _sameDay(_borrowDate, _today);
    final bool isTomorrow = _sameDay(_borrowDate, _tomorrow);

    return AppShellScaffold(
      currentRoute: AppRoutes.bookings,
      title: 'Buat Booking',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          const _SectionTitle(title: 'Identitas peminjam'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: Icon(
                    Icons.person_outline,
                    color: theme.colorScheme.primary,
                  ),
                  title: const Text('Nama'),
                  subtitle: Text(user?.name ?? '—'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.badge_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: const Text('NIM'),
                  subtitle: Text(user?.nim ?? '—'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SectionTitle(
            title: 'Barang yang dipinjam',
            trailing: TextButton.icon(
              onPressed: _openPicker,
              icon: const Icon(Icons.add),
              label: const Text('Tambah'),
            ),
          ),
          if (cart.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: <Widget>[
                    Text(
                      'Belum ada barang dipilih.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _openPicker,
                      icon: const Icon(Icons.inventory_2_outlined),
                      label: const Text('Pilih Barang'),
                    ),
                  ],
                ),
              ),
            )
          else
            Card(
              child: Column(
                children: <Widget>[
                  for (int index = 0; index < cart.length; index++) ...<Widget>[
                    _CartTile(
                      line: cart[index],
                      available: itemsById[cart[index].itemId]?.availableToBook,
                      onDecrement: () => ref
                          .read(bookingCartProvider.notifier)
                          .decrement(cart[index].itemId),
                      onIncrement: () => _increment(cart[index], itemsById),
                    ),
                    if (index != cart.length - 1) const Divider(height: 1),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 20),
          const _SectionTitle(title: 'Tanggal pinjam'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: <Widget>[
              ChoiceChip(
                label: const Text('Hari ini'),
                selected: isToday,
                onSelected: (_) => _selectBorrow(_today),
              ),
              ChoiceChip(
                label: const Text('Besok'),
                selected: isTomorrow,
                onSelected: (_) => _selectBorrow(_tomorrow),
              ),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _pickBorrowDate,
            icon: const Icon(Icons.calendar_month),
            label: Text(Formatters.date(_borrowDate)),
          ),
          const SizedBox(height: 20),
          const _SectionTitle(title: 'Tanggal kembali'),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _pickReturnDate,
            icon: const Icon(Icons.event_available),
            label: Text(Formatters.date(_returnDate)),
          ),
          const SizedBox(height: 20),
          const _SectionTitle(title: 'Tujuan / acara peminjaman'),
          const SizedBox(height: 8),
          TextField(
            controller: _purposeController,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Tujuan / acara',
              hintText: 'Contoh: Rapat kerja himpunan (HIMATIK)',
              helperText: 'Jelaskan acara/kegiatan dan keperluan peminjaman.',
              border: OutlineInputBorder(),
            ),
          ),
          if (action.errorMessage != null) ...<Widget>[
            const SizedBox(height: 16),
            _ErrorBanner(message: action.errorMessage!),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: action.isLoading ? null : _submit,
            icon: action.isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send),
            label: Text(action.isLoading ? 'Mengirim...' : 'Kirim Booking'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _increment(BookingItem line, Map<String, ItemModel> itemsById) {
    final ItemModel? item = itemsById[line.itemId];
    if (item == null) {
      return;
    }
    ref.read(bookingCartProvider.notifier).addOrIncrement(item);
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      children: <Widget>[
        Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
        ?trailing,
      ],
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({
    required this.line,
    required this.available,
    required this.onDecrement,
    required this.onIncrement,
  });

  final BookingItem line;
  final int? available;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final bool canIncrease = available != null && line.qty < available!;
    return ListTile(
      title: Text(line.name),
      subtitle: Text(
        available == null ? 'Jumlah ${line.qty}' : 'Tersedia $available',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          IconButton(
            tooltip: 'Kurangi',
            onPressed: onDecrement,
            icon: const Icon(Icons.remove),
          ),
          Text('${line.qty}'),
          IconButton(
            tooltip: 'Tambah',
            onPressed: canIncrease ? onIncrement : null,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            Icon(
              Icons.error_outline,
              color: theme.colorScheme.onErrorContainer,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: theme.colorScheme.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
