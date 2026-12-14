import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sisca/core/models/booking_model.dart';

BookingModel _booking({
  BookingStatus status = BookingStatus.pending,
  DateTime? returnDate,
  List<BookingItem> items = const <BookingItem>[
    BookingItem(itemId: 'i1', name: 'Proyektor', qty: 2),
  ],
}) {
  return BookingModel(
    id: 'b1',
    userId: 'u1',
    userName: 'Anggota Uji',
    nim: '2210512001',
    type: BookingType.items,
    items: items,
    borrowDate: DateTime(2026, 12, 12),
    returnDate: returnDate ?? DateTime(2026, 12, 14),
    purpose: 'Rapat',
    status: status,
  );
}

void main() {
  group('BookingModel.fromMap', () {
    test('membaca field, item, dan timestamp', () {
      final BookingModel booking = BookingModel.fromMap(
        id: 'abc',
        data: <String, dynamic>{
          'userId': 'u9',
          'userName': 'Budi',
          'nim': '2210',
          'type': 'items',
          'items': <Map<String, dynamic>>[
            <String, dynamic>{'itemId': 'i1', 'name': 'Meja', 'qty': 3},
          ],
          'borrowDate': Timestamp.fromDate(DateTime(2026, 12, 12)),
          'returnDate': Timestamp.fromDate(DateTime(2026, 12, 15)),
          'purpose': 'Acara',
          'status': 'approved',
          'hasIssue': true,
        },
      );

      expect(booking.id, 'abc');
      expect(booking.userId, 'u9');
      expect(booking.type, BookingType.items);
      expect(booking.items.single.qty, 3);
      expect(booking.status, BookingStatus.approved);
      expect(booking.hasIssue, isTrue);
      expect(booking.totalQty, 3);
    });

    test('membaca cancelReason saat Booking dibatalkan', () {
      final BookingModel booking = BookingModel.fromMap(
        id: 'c1',
        data: <String, dynamic>{
          'status': 'cancelled',
          'cancelReason': 'Acara dibatalkan panitia',
        },
      );
      expect(booking.status, BookingStatus.cancelled);
      expect(booking.cancelReason, 'Acara dibatalkan panitia');
    });

    test('status/type tidak dikenal jatuh ke default', () {
      final BookingModel booking = BookingModel.fromMap(
        id: 'x',
        data: <String, dynamic>{'status': 'ngawur', 'type': 'aneh'},
      );
      expect(booking.status, BookingStatus.pending);
      expect(booking.type, BookingType.items);
      expect(booking.items, isEmpty);
    });
  });

  group('totalQty', () {
    test('menjumlahkan qty semua baris', () {
      final BookingModel booking = _booking(
        items: const <BookingItem>[
          BookingItem(itemId: 'i1', name: 'A', qty: 2),
          BookingItem(itemId: 'i2', name: 'B', qty: 3),
        ],
      );
      expect(booking.totalQty, 5);
    });
  });

  group('isLateAt (BR-12)', () {
    test('in_use lewat tanggal kembali dianggap terlambat', () {
      final BookingModel booking = _booking(
        status: BookingStatus.inUse,
        returnDate: DateTime(2026, 12, 10),
      );
      expect(booking.isLateAt(DateTime(2026, 12, 12, 9)), isTrue);
    });

    test('jatuh tempo hari ini belum terlambat', () {
      final BookingModel booking = _booking(
        status: BookingStatus.inUse,
        returnDate: DateTime(2026, 12, 12),
      );
      expect(booking.isLateAt(DateTime(2026, 12, 12, 23)), isFalse);
    });

    test('status selain in_use tidak pernah terlambat', () {
      final BookingModel booking = _booking(
        status: BookingStatus.approved,
        returnDate: DateTime(2026, 12, 1),
      );
      expect(booking.isLateAt(DateTime(2026, 12, 12)), isFalse);
    });
  });

  group('toCreateMap', () {
    test('status selalu pending dan item terserialisasi', () {
      final Map<String, dynamic> map = _booking().toCreateMap();
      expect(map['status'], 'pending');
      expect(map['type'], 'items');
      expect(map.containsKey('cancelReason'), isTrue);
      expect(map['cancelReason'], isNull);
      expect(map['borrowDate'], isA<Timestamp>());
      expect((map['items'] as List).single, <String, dynamic>{
        'itemId': 'i1',
        'name': 'Proyektor',
        'qty': 2,
      });
    });
  });
}
