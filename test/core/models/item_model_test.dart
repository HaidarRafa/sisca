import 'package:flutter_test/flutter_test.dart';
import 'package:sisca/core/models/item_model.dart';

ItemModel _item({
  int total = 10,
  int borrowed = 0,
  int reserved = 0,
  int broken = 0,
}) {
  return ItemModel(
    id: 'i1',
    name: 'Proyektor',
    code: 'ELK-01',
    totalQty: total,
    borrowedQty: borrowed,
    reservedQty: reserved,
    brokenQty: broken,
  );
}

void main() {
  group('ItemModel - rumus stok (PRD §5)', () {
    test('availableNow = total - borrowed - broken', () {
      final ItemModel item = _item(total: 10, borrowed: 2, broken: 1);
      expect(item.availableNow, 7);
    });

    test('availableToBook = availableNow - reserved', () {
      final ItemModel item = _item(total: 10, borrowed: 2, broken: 1, reserved: 3);
      // availableNow = 7, availableToBook = 4
      expect(item.availableNow, 7);
      expect(item.availableToBook, 4);
    });

    test('tanpa pinjaman/rusak/reservasi, tersedia penuh', () {
      final ItemModel item = _item(total: 5);
      expect(item.availableNow, 5);
      expect(item.availableToBook, 5);
    });

    test('dipesan mengurangi yang bisa dipesan tanpa mengurangi stok fisik', () {
      final ItemModel item = _item(total: 5, reserved: 2);
      expect(item.availableNow, 5);
      expect(item.availableToBook, 3);
    });
  });

  group('isValidItemQuantity', () {
    test('total menutup pinjaman dan rusak', () {
      expect(
        isValidItemQuantity(total: 10, borrowed: 2, broken: 3),
        isTrue,
      );
      expect(isValidItemQuantity(total: 5, borrowed: 5, broken: 0), isTrue);
    });

    test('total kurang dari pinjaman + rusak ditolak', () {
      expect(
        isValidItemQuantity(total: 4, borrowed: 2, broken: 3),
        isFalse,
      );
    });

    test('angka negatif ditolak', () {
      expect(
        isValidItemQuantity(total: -1, borrowed: 0, broken: 0),
        isFalse,
      );
      expect(
        isValidItemQuantity(total: 5, borrowed: -2, broken: 0),
        isFalse,
      );
    });
  });

  group('ItemModel.fromMap', () {
    test('membaca field dan nilai default', () {
      final ItemModel item = ItemModel.fromMap(
        id: 'abc',
        data: const <String, dynamic>{
          'name': 'Meja Lipat',
          'code': 'MEB-02',
          'totalQty': 8,
          'borrowedQty': 1,
          'brokenQty': 2,
          'condition': 'needs_repair',
        },
      );

      expect(item.id, 'abc');
      expect(item.name, 'Meja Lipat');
      expect(item.code, 'MEB-02');
      expect(item.totalQty, 8);
      expect(item.borrowedQty, 1);
      expect(item.brokenQty, 2);
      expect(item.condition, ItemCondition.needsRepair);
      expect(item.reservedQty, 0);
      expect(item.availableNow, 5);
    });

    test('kondisi tidak dikenal jatuh ke good', () {
      final ItemModel item = ItemModel.fromMap(
        id: 'x',
        data: const <String, dynamic>{'condition': 'unknown'},
      );
      expect(item.condition, ItemCondition.good);
    });
  });
}
