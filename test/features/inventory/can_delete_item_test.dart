import 'package:flutter_test/flutter_test.dart';
import 'package:sisca/core/models/item_model.dart';

ItemModel _item({int borrowed = 0, int reserved = 0}) {
  return ItemModel(
    id: 'i1',
    name: 'Kursi',
    code: 'MEB-01',
    totalQty: 10,
    borrowedQty: borrowed,
    reservedQty: reserved,
  );
}

void main() {
  group('canDeleteItem - BR-14', () {
    test('boleh dihapus bila tidak dipinjam/dipesan', () {
      expect(canDeleteItem(_item()), isTrue);
    });

    test('ditolak bila masih dipinjam', () {
      expect(canDeleteItem(_item(borrowed: 1)), isFalse);
    });

    test('ditolak bila masih dipesan (reserved)', () {
      expect(canDeleteItem(_item(reserved: 1)), isFalse);
    });
  });
}
