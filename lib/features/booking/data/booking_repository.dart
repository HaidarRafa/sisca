import '../../../core/models/booking_model.dart';

/// Antarmuka Booking (PRD §10 F3/F4). Akses Firebase hanya di implementasi.
abstract class BookingRepository {
  Stream<List<BookingModel>> watchMyBookings(String userId);

  Stream<BookingModel?> watchBooking(String id);

  /// Pengurus: Booking berstatus `pending` (antrean persetujuan).
  Stream<List<BookingModel>> watchPendingBookings();

  /// Pengurus: Booking berstatus `approved` (menunggu "Sudah diambil").
  Stream<List<BookingModel>> watchApprovedBookings();

  /// Pengurus: Booking berstatus `in_use` (barang sedang dipinjam), urut jatuh
  /// tempo terdekat lebih dulu (PRD F7 ringkasan).
  Stream<List<BookingModel>> watchInUseBookings();

  /// Pengurus: Booking berstatus `awaiting_return` (menunggu verifikasi
  /// pengembalian, PRD §10 F5).
  Stream<List<BookingModel>> watchAwaitingReturnBookings();

  /// Pengurus: Booking `completed_with_notes` yang tanggung jawabnya belum
  /// ditandai selesai.
  Stream<List<BookingModel>> watchUnresolvedIssueBookings();

  /// Membuat Booking baru berstatus `pending`; mengembalikan id dokumen.
  ///
  /// BR-4/BR-13/BR-15 dicek ulang di dalam Transaction.
  Future<String> createBooking(BookingModel booking);

  /// BR-3/BR-7: anggota membatalkan Booking miliknya, pengurus boleh
  /// membatalkan Booking mana pun. `approved` melepas `reservedQty` dan
  /// mewajibkan `reason` (minimal 5 karakter).
  Future<void> cancelBooking(String id, {String? reason});

  /// BR-4/BR-5: pengurus menyetujui Booking `pending`; `reservedQty += qty`.
  Future<void> approveBooking(String id);

  /// BR-8: pengurus menolak Booking `pending` dengan alasan wajib.
  Future<void> rejectBooking(String id, String reason);

  /// BR-5: "Sudah diambil" untuk Booking `approved`; pindahkan stok dari
  /// `reservedQty` ke `borrowedQty` dan catat `pickedUpAt`.
  Future<void> markPickedUp(String id);

  /// F5: anggota mengajukan pengembalian Booking `in_use` miliknya; status
  /// menjadi `awaiting_return` dan `returnedAt` dicatat. Stok belum berubah.
  Future<void> requestReturn(String id);

  /// F5/BR-6: pengurus memverifikasi pengembalian Booking `awaiting_return`.
  ///
  /// `damagedByItem` berisi jumlah barang rusak/hilang per `itemId`.
  /// `borrowedQty -= qty`, barang rusak/hilang menambah `brokenQty`, dan
  /// `lateCount`/`damageCount` anggota bertambah bila perlu. Catatan wajib
  /// bila `withNotes` atau ada kerusakan/kehilangan.
  Future<void> verifyReturn(
    String id, {
    required bool withNotes,
    String? note,
    required Map<String, int> damagedByItem,
  });

  /// Pengurus menandai tanggung jawab Booking `completed_with_notes` selesai.
  Future<void> resolveIssue(String id);
}
