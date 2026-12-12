import '../../../core/models/booking_model.dart';

/// Antarmuka Booking (PRD §10 F3). Akses Firebase hanya di implementasi.
abstract class BookingRepository {
  Stream<List<BookingModel>> watchMyBookings(String userId);

  Stream<BookingModel?> watchBooking(String id);

  /// Membuat Booking baru berstatus `pending`; mengembalikan id dokumen.
  ///
  /// BR-4/BR-13/BR-15 dicek ulang di dalam Transaction.
  Future<String> createBooking(BookingModel booking);

  /// BR-3: anggota membatalkan Booking miliknya selagi `pending`.
  Future<void> cancelBooking(String id);
}
