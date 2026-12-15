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

  group('BookingRules - pengembalian (BR-6, BR-12)', () {
    test('mengembalikan borrowedQty dan menambah brokenQty', () {
      final (int borrowed, int broken) = BookingRules.borrowedBrokenOnReturn(
        borrowedQty: 4,
        brokenQty: 1,
        qty: 3,
        damagedQty: 1,
      );
      expect(borrowed, 1);
      expect(broken, 2);
    });

    test('tanpa kerusakan hanya mengurangi borrowedQty', () {
      final (int borrowed, int broken) = BookingRules.borrowedBrokenOnReturn(
        borrowedQty: 4,
        brokenQty: 0,
        qty: 2,
        damagedQty: 0,
      );
      expect(borrowed, 2);
      expect(broken, 0);
    });

    test('jumlah rusak di luar 0..qty ditolak', () {
      expect(
        () => BookingRules.borrowedBrokenOnReturn(
          borrowedQty: 4,
          brokenQty: 0,
          qty: 2,
          damagedQty: 3,
        ),
        throwsArgumentError,
      );
    });

    test('terlambat hanya bila tanggal kembali sudah lewat (BR-12)', () {
      expect(
        BookingRules.isOverdueAt(
          returnDate: DateTime(2026, 12, 12),
          now: DateTime(2026, 12, 13, 9),
        ),
        isTrue,
      );
      expect(
        BookingRules.isOverdueAt(
          returnDate: DateTime(2026, 12, 12),
          now: DateTime(2026, 12, 12, 23),
        ),
        isFalse,
      );
    });
  });

  group('BookingRules.conditionAfterDamage', () {
    test('tanpa kerusakan mempertahankan kondisi', () {
      expect(
        BookingRules.conditionAfterDamage(
          current: ItemCondition.good,
          totalQty: 5,
          brokenQty: 0,
          damagedQty: 0,
        ),
        ItemCondition.good,
      );
    });

    test('kerusakan sebagian menjadi perlu perbaikan', () {
      expect(
        BookingRules.conditionAfterDamage(
          current: ItemCondition.good,
          totalQty: 5,
          brokenQty: 2,
          damagedQty: 1,
        ),
        ItemCondition.needsRepair,
      );
    });

    test('semua unit rusak menjadi rusak', () {
      expect(
        BookingRules.conditionAfterDamage(
          current: ItemCondition.good,
          totalQty: 2,
          brokenQty: 2,
          damagedQty: 1,
        ),
        ItemCondition.broken,
      );
    });
  });

  group('BookingRules.hasUnresolvedIssue', () {
    test('hanya completed_with_notes yang belum diselesaikan', () {
      BookingModel booking({
        required BookingStatus status,
        bool resolved = false,
        bool hasIssue = true,
      }) {
        return BookingModel(
          id: 'b1',
          userId: 'u1',
          userName: 'A',
          nim: '1',
          type: BookingType.items,
          items: const <BookingItem>[
            BookingItem(itemId: 'i1', name: 'Kabel', qty: 1),
          ],
          borrowDate: DateTime(2026, 1, 1),
          returnDate: DateTime(2026, 1, 2),
          purpose: 'Tes',
          status: status,
          hasIssue: hasIssue,
          issueResolved: resolved,
        );
      }

      expect(
        BookingRules.hasUnresolvedIssue(
          booking(status: BookingStatus.completedWithNotes),
        ),
        isTrue,
      );
      expect(
        BookingRules.hasUnresolvedIssue(
          booking(status: BookingStatus.completedWithNotes, resolved: true),
        ),
        isFalse,
      );
      expect(
        BookingRules.hasUnresolvedIssue(
          booking(status: BookingStatus.completed),
        ),
        isFalse,
      );
      expect(
        BookingRules.hasUnresolvedIssue(
          booking(status: BookingStatus.completedWithNotes, hasIssue: false),
        ),
        isFalse,
      );
    });
  });
}
