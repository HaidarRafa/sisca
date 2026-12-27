import 'package:flutter_test/flutter_test.dart';
import 'package:sisca/core/models/booking_model.dart';
import 'package:sisca/features/booking/presentation/widgets/booking_card.dart';

void main() {
  group('bookingItemsSummary', () {
    test('tanpa barang', () {
      expect(bookingItemsSummary(const <BookingItem>[]), 'Tanpa barang');
    });

    test('satu barang menampilkan nama dan qty', () {
      expect(
        bookingItemsSummary(const <BookingItem>[
          BookingItem(itemId: 'i1', name: 'Tenda', qty: 2),
        ]),
        'Tenda × 2',
      );
    });

    test('banyak barang menampilkan sisa', () {
      expect(
        bookingItemsSummary(const <BookingItem>[
          BookingItem(itemId: 'i1', name: 'Tenda', qty: 1),
          BookingItem(itemId: 'i2', name: 'Tikar', qty: 3),
          BookingItem(itemId: 'i3', name: 'Lampu', qty: 1),
        ]),
        'Tenda × 1 +2 lainnya',
      );
    });
  });
}
