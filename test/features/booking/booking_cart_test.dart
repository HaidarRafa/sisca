import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sisca/core/models/booking_model.dart';
import 'package:sisca/core/models/item_model.dart';
import 'package:sisca/features/booking/application/booking_cart.dart';

ItemModel _item({
  String id = 'i1',
  String name = 'Tenda',
  int total = 5,
  int borrowed = 0,
  int reserved = 0,
  int broken = 0,
}) {
  return ItemModel(
    id: id,
    name: name,
    code: 'BRG-1',
    totalQty: total,
    borrowedQty: borrowed,
    reservedQty: reserved,
    brokenQty: broken,
  );
}

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  BookingCart cart() => container.read(bookingCartProvider.notifier);

  List<BookingItem> lines() => container.read(bookingCartProvider);

  test('menambah barang membuat satu baris qty 1 lalu bertambah', () {
    final ItemModel item = _item();
    cart().addOrIncrement(item);
    expect(lines(), <BookingItem>[const BookingItem(itemId: 'i1', name: 'Tenda', qty: 1)]);

    cart().addOrIncrement(item);
    expect(lines().single.qty, 2);
  });

  test('jumlah dibatasi availableToBook', () {
    final ItemModel item = _item(total: 2);
    cart().addOrIncrement(item);
    cart().addOrIncrement(item);
    cart().addOrIncrement(item);
    expect(lines().single.qty, 2);
  });

  test('barang tanpa stok tersedia tidak masuk keranjang', () {
    cart().addOrIncrement(_item(total: 1, broken: 1));
    expect(lines(), isEmpty);
  });

  test('decrement dari qty 1 menghapus baris', () {
    cart().addOrIncrement(_item());
    cart().decrement('i1');
    expect(lines(), isEmpty);
  });

  test('setQty dibatasi 1..max', () {
    cart().addOrIncrement(_item(total: 3));
    cart().setQty('i1', 9, max: 3);
    expect(lines().single.qty, 3);
    cart().setQty('i1', 0, max: 3);
    expect(lines().single.qty, 1);
  });

  test('remove dan clear mengosongkan keranjang', () {
    cart().addOrIncrement(_item(id: 'i1'));
    cart().addOrIncrement(_item(id: 'i2', name: 'Tikar'));
    cart().remove('i1');
    expect(lines().single.itemId, 'i2');
    cart().clear();
    expect(lines(), isEmpty);
  });

  test('qtyFor mengembalikan jumlah atau 0', () {
    cart().addOrIncrement(_item());
    cart().addOrIncrement(_item());
    expect(cart().qtyFor('i1'), 2);
    expect(cart().qtyFor('lain'), 0);
  });
}
