import 'package:flutter_test/flutter_test.dart';
import 'package:sisca/core/models/booking_model.dart';
import 'package:sisca/core/models/item_model.dart';
import 'package:sisca/features/dashboard/application/dashboard_summary.dart';

BookingModel _booking({
  required String id,
  required BookingStatus status,
  DateTime? returnDate,
}) {
  final DateTime now = DateTime(2026, 1, 10);
  return BookingModel(
    id: id,
    userId: 'u1',
    userName: 'A',
    nim: '1',
    type: BookingType.items,
    items: const <BookingItem>[
      BookingItem(itemId: 'i1', name: 'Kabel', qty: 1),
    ],
    borrowDate: now,
    returnDate: returnDate ?? DateTime(2026, 1, 12),
    purpose: 'Tes',
    status: status,
  );
}

ItemModel _item({
  required int total,
  required int borrowed,
  required int reserved,
  required int broken,
}) {
  return ItemModel(
    id: 'i',
    name: 'Item',
    code: 'C',
    totalQty: total,
    borrowedQty: borrowed,
    reservedQty: reserved,
    brokenQty: broken,
  );
}

void main() {
  group('DashboardSummary', () {
    test('menghitung booking terlambat dari booking in_use', () {
      final List<BookingModel> inUse = <BookingModel>[
        _booking(
          id: '1',
          status: BookingStatus.inUse,
          returnDate: DateTime(2026, 1, 1),
        ),
        _booking(
          id: '2',
          status: BookingStatus.inUse,
          returnDate: DateTime(2026, 1, 20),
        ),
      ];

      final List<BookingModel> late = DashboardSummary.lateBookings(
        inUse,
        now: DateTime(2026, 1, 10),
      );

      expect(late.map((BookingModel b) => b.id), <String>['1']);
      expect(DashboardSummary.lateCount(inUse, now: DateTime(2026, 1, 10)), 1);
    });

    test('menghitung total aksi yang perlu ditangani', () {
      expect(
        DashboardSummary.needsActionCount(
          pending: 2,
          awaitingReturn: 1,
          late: 3,
          unresolvedIssues: 1,
        ),
        7,
      );
    });

    test('menghitung statistik unit barang', () {
      final List<ItemModel> items = <ItemModel>[
        _item(total: 10, borrowed: 2, reserved: 1, broken: 1),
        _item(total: 5, borrowed: 1, reserved: 0, broken: 2),
      ];

      expect(DashboardSummary.totalUnits(items), 15);
      expect(DashboardSummary.availableUnits(items), 9);
      expect(DashboardSummary.borrowedUnits(items), 3);
      expect(DashboardSummary.brokenUnits(items), 3);
    });
  });
}
