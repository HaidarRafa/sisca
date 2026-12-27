import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/booking_model.dart';
import '../../../../core/models/item_model.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../inventory/application/inventory_providers.dart';
import '../../application/booking_cart.dart';

/// Bottom sheet pemilih barang untuk form Booking (PRD §10 F3).
class ItemPickerSheet extends ConsumerWidget {
  const ItemPickerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<List<ItemModel>> itemsAsync = ref.watch(itemsProvider);
    final List<BookingItem> cart = ref.watch(bookingCartProvider);
    final Map<String, int> qtyById = <String, int>{
      for (final BookingItem line in cart) line.itemId: line.qty,
    };

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text('Pilih Barang', style: theme.textTheme.titleLarge),
              ),
              IconButton(
                tooltip: 'Tutup',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        Expanded(
          child: itemsAsync.when(
            loading: () => ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: 6,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, _) => const SkeletonBox(height: 56),
            ),
            error: (Object error, StackTrace stack) => const EmptyState(
              icon: Icons.cloud_off,
              title: 'Gagal memuat barang',
              message: 'Periksa koneksi lalu coba lagi.',
            ),
            data: (List<ItemModel> items) {
              final List<ItemModel> bookable = items
                  .where((ItemModel item) => item.availableToBook > 0)
                  .toList(growable: false);
              if (bookable.isEmpty) {
                return const EmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: 'Belum ada barang tersedia',
                  message:
                      'Semua barang sedang dipinjam atau tidak bisa dipesan.',
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
                itemCount: bookable.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (BuildContext context, int index) {
                  final ItemModel item = bookable[index];
                  final int qty = qtyById[item.id] ?? 0;
                  return ListTile(
                    title: Text(item.name),
                    subtitle: Text(
                      '${item.code} • Tersedia ${item.availableToBook}',
                    ),
                    trailing: qty == 0
                        ? IconButton.filledTonal(
                            tooltip: 'Tambah',
                            onPressed: () => ref
                                .read(bookingCartProvider.notifier)
                                .addOrIncrement(item),
                            icon: const Icon(Icons.add),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              IconButton(
                                tooltip: 'Kurangi',
                                onPressed: () => ref
                                    .read(bookingCartProvider.notifier)
                                    .decrement(item.id),
                                icon: const Icon(Icons.remove),
                              ),
                              Text('$qty'),
                              IconButton(
                                tooltip: 'Tambah',
                                onPressed: qty >= item.availableToBook
                                    ? null
                                    : () => ref
                                          .read(bookingCartProvider.notifier)
                                          .addOrIncrement(item),
                                icon: const Icon(Icons.add),
                              ),
                            ],
                          ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
