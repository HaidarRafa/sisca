import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/booking_model.dart';
import '../../../core/models/item_model.dart';

final NotifierProvider<BookingCart, List<BookingItem>> bookingCartProvider =
    NotifierProvider<BookingCart, List<BookingItem>>(BookingCart.new);

/// Keranjang barang untuk form Booking (PRD §10 F3).
///
/// Jumlah selalu dibatasi `availableToBook`; validasi final tetap di repository
/// (BR-4, cek ulang di Transaction).
class BookingCart extends Notifier<List<BookingItem>> {
  @override
  List<BookingItem> build() => const <BookingItem>[];

  void addOrIncrement(ItemModel item) {
    final int max = item.availableToBook;
    if (max < 1) {
      return;
    }
    final int index = state.indexWhere(
      (BookingItem line) => line.itemId == item.id,
    );
    if (index < 0) {
      state = List<BookingItem>.unmodifiable(<BookingItem>[
        ...state,
        BookingItem(itemId: item.id, name: item.name, qty: 1),
      ]);
      return;
    }
    final BookingItem current = state[index];
    final int next = (current.qty + 1).clamp(1, max);
    state = _replace(
      index,
      current.copyWith(name: item.name, qty: next),
    );
  }

  void setQty(String itemId, int qty, {required int max}) {
    final int index = state.indexWhere(
      (BookingItem line) => line.itemId == itemId,
    );
    if (index < 0) {
      return;
    }
    final int safeMax = max < 1 ? 1 : max;
    state = _replace(index, state[index].copyWith(qty: qty.clamp(1, safeMax)));
  }

  void decrement(String itemId) {
    final int index = state.indexWhere(
      (BookingItem line) => line.itemId == itemId,
    );
    if (index < 0) {
      return;
    }
    final BookingItem current = state[index];
    if (current.qty <= 1) {
      state = List<BookingItem>.unmodifiable(
        <BookingItem>[...state]..removeAt(index),
      );
      return;
    }
    state = _replace(index, current.copyWith(qty: current.qty - 1));
  }

  void remove(String itemId) {
    state = List<BookingItem>.unmodifiable(
      state.where((BookingItem line) => line.itemId != itemId),
    );
  }

  void clear() {
    state = const <BookingItem>[];
  }

  int qtyFor(String itemId) {
    for (final BookingItem line in state) {
      if (line.itemId == itemId) {
        return line.qty;
      }
    }
    return 0;
  }

  List<BookingItem> _replace(int index, BookingItem value) {
    final List<BookingItem> next = <BookingItem>[...state];
    next[index] = value;
    return List<BookingItem>.unmodifiable(next);
  }
}
