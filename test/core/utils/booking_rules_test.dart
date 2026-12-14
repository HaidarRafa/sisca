import 'package:flutter_test/flutter_test.dart';
import 'package:sisca/core/models/booking_model.dart';
import 'package:sisca/core/models/item_model.dart';
import 'package:sisca/core/utils/booking_rules.dart';

ItemModel _item({
  String id = 'i1',
  String name = 'Proyektor',
  int total = 5,
  int reserved = 2,
}) {
  return ItemModel(
    id: id,
    name: name,
    code: 'ELK-01',
    totalQty: total,
    reservedQty: reserved,
  );
}

void main() {
  group('BookingRules.dateOnly', () {
    test('menghapus jam', () {
      final DateTime result = BookingRules.dateOnly(
        DateTime(2026, 12, 12, 15, 30),
      );
      expect(result, DateTime(2026, 12, 12));
    });
  });

  group('BookingRules - tanggal (BR-13)', () {
    final DateTime now = DateTime(2026, 12, 12, 10);

    test('tanggal pinjam di masa lalu ditolak', () {
      expect(
        BookingRules.borrowDateError(DateTime(2026, 12, 11), now: now),
        isNotNull,
      );
    });

    test('hari ini dan besok diterima', () {
      expect(BookingRules.borrowDateError(now, now: now), isNull);
      expect(
        BookingRules.borrowDateError(DateTime(2026, 12, 13), now: now),
        isNull,
      );
    });

    test('tanggal kembali sebelum pinjam ditolak', () {
      expect(
        BookingRules.returnDateError(
          borrowDate: DateTime(2026, 12, 12),
          returnDate: DateTime(2026, 12, 11),
        ),
        isNotNull,
      );
    });

    test('tanggal kembali sama atau setelah pinjam diterima', () {
      expect(
        BookingRules.returnDateError(
          borrowDate: DateTime(2026, 12, 12),
          returnDate: DateTime(2026, 12, 12),
        ),
        isNull,
      );
      expect(
        BookingRules.returnDateError(
          borrowDate: DateTime(2026, 12, 12),
          returnDate: DateTime(2026, 12, 14),
        ),
        isNull,
      );
    });
  });

  group('BookingRules.purposeError', () {
    test('kosong ditolak', () {
      expect(BookingRules.purposeError(null), isNotNull);
      expect(BookingRules.purposeError('   '), isNotNull);
    });

    test('terisi diterima', () {
      expect(BookingRules.purposeError('Rapat'), isNull);
    });
  });

  group('BookingRules.quantityError (BR-4)', () {
    test('keranjang kosong ditolak', () {
      expect(
        BookingRules.quantityError(
          cart: const <BookingItem>[],
          itemsById: <String, ItemModel>{},
        ),
        isNotNull,
      );
    });

    test('qty dalam batas availableToBook diterima', () {
      final ItemModel item = _item(total: 5, reserved: 2); // availableToBook=3
      expect(
        BookingRules.quantityError(
          cart: const <BookingItem>[
            BookingItem(itemId: 'i1', name: 'Proyektor', qty: 3),
          ],
          itemsById: <String, ItemModel>{'i1': item},
        ),
        isNull,
      );
    });

    test('qty melebihi availableToBook ditolak', () {
      final ItemModel item = _item(total: 5, reserved: 2);
      expect(
        BookingRules.quantityError(
          cart: const <BookingItem>[
            BookingItem(itemId: 'i1', name: 'Proyektor', qty: 4),
          ],
          itemsById: <String, ItemModel>{'i1': item},
        ),
        isNotNull,
      );
    });

    test('barang tidak ditemukan ditolak', () {
      expect(
        BookingRules.quantityError(
          cart: const <BookingItem>[
            BookingItem(itemId: 'x', name: 'Hilang', qty: 1),
          ],
          itemsById: <String, ItemModel>{},
        ),
        isNotNull,
      );
    });

    test('qty kurang dari 1 ditolak', () {
      final ItemModel item = _item();
      expect(
        BookingRules.quantityError(
          cart: const <BookingItem>[
            BookingItem(itemId: 'i1', name: 'Proyektor', qty: 0),
          ],
          itemsById: <String, ItemModel>{'i1': item},
        ),
        isNotNull,
      );
    });
  });

  group('BookingRules - perubahan stok (BR-5, BR-7)', () {
    test('menyetujui menambah reservedQty', () {
      expect(BookingRules.reservedOnApprove(2, 3), 5);
    });

    test('Sudah diambil memindahkan reserved ke borrowed', () {
      final (
        int reserved,
        int borrowed,
      ) = BookingRules.reservedBorrowedOnPickUp(
        reservedQty: 5,
        borrowedQty: 1,
        qty: 3,
      );
      expect(reserved, 2);
      expect(borrowed, 4);
    });

    test('batal setelah approved melepas reservedQty', () {
      expect(BookingRules.reservedOnCancelApproved(5, 3), 2);
    });
  });
}
