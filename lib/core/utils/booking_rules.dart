import '../models/booking_model.dart';
import '../models/item_model.dart';

/// Aturan validasi Booking yang murni (tanpa Firebase) agar mudah diuji.
class BookingRules {
  const BookingRules._();

  /// Tanggal Booking disimpan sebagai awal hari lokal.
  static DateTime dateOnly(DateTime value) {
    final DateTime local = value.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  /// BR-13: `borrowDate` tidak boleh di masa lalu.
  static String? borrowDateError(DateTime borrowDate, {required DateTime now}) {
    if (dateOnly(borrowDate).isBefore(dateOnly(now))) {
      return 'Tanggal pinjam tidak boleh di masa lalu.';
    }
    return null;
  }

  /// BR-13: `returnDate` harus ≥ `borrowDate`.
  static String? returnDateError({
    required DateTime borrowDate,
    required DateTime returnDate,
  }) {
    if (dateOnly(returnDate).isBefore(dateOnly(borrowDate))) {
      return 'Tanggal kembali tidak boleh sebelum tanggal pinjam.';
    }
    return null;
  }

  static String? purposeError(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Tujuan wajib diisi.';
    }
    return null;
  }

  /// BR-4: tiap jumlah barang ≤ `availableToBook` (cek ulang di Transaction).
  static String? quantityError({
    required List<BookingItem> cart,
    required Map<String, ItemModel> itemsById,
  }) {
    if (cart.isEmpty) {
      return 'Pilih minimal satu barang.';
    }
    for (final BookingItem line in cart) {
      final ItemModel? item = itemsById[line.itemId];
      if (item == null) {
        return 'Barang "${line.name}" tidak ditemukan.';
      }
      if (line.qty < 1) {
        return 'Jumlah "${line.name}" minimal 1.';
      }
      if (line.qty > item.availableToBook) {
        return 'Jumlah "${line.name}" melebihi stok yang bisa dipesan '
            '(${item.availableToBook}).';
      }
    }
    return null;
  }

  /// BR-5: menyetujui Booking menambah `reservedQty`.
  static int reservedOnApprove(int reservedQty, int qty) {
    return reservedQty + qty;
  }

  /// BR-5: "Sudah diambil" memindahkan `reservedQty` ke `borrowedQty`.
  static (int, int) reservedBorrowedOnPickUp({
    required int reservedQty,
    required int borrowedQty,
    required int qty,
  }) {
    return (reservedQty - qty, borrowedQty + qty);
  }

  /// BR-7: batal setelah `approved` melepas `reservedQty`.
  static int reservedOnCancelApproved(int reservedQty, int qty) {
    return reservedQty - qty;
  }

  /// BR-6: saat pengembalian diverifikasi, `borrowedQty -= qty` dan barang yang
  /// rusak/hilang menambah `brokenQty`.
  static (int, int) borrowedBrokenOnReturn({
    required int borrowedQty,
    required int brokenQty,
    required int qty,
    required int damagedQty,
  }) {
    if (damagedQty < 0 || damagedQty > qty) {
      throw ArgumentError('Jumlah rusak/hilang harus antara 0 dan $qty.');
    }
    if (borrowedQty < qty) {
      throw ArgumentError('Stok dipinjam tidak konsisten.');
    }
    return (borrowedQty - qty, brokenQty + damagedQty);
  }

  /// BR-12: terlambat bila tanggal kembali sudah lewat (tanpa memandang status)
  /// dipakai saat verifikasi pengembalian.
  static bool isOverdueAt({
    required DateTime returnDate,
    required DateTime now,
  }) {
    return dateOnly(now).isAfter(dateOnly(returnDate));
  }

  /// Kondisi barang setelah pengembalian mencatat kerusakan/kehilangan.
  ///
  /// Tanpa kerusakan baru, kondisi lama dipertahankan. Bila semua unit rusak,
  /// kondisi menjadi `broken`; bila sebagian, menjadi `needs_repair`.
  static ItemCondition conditionAfterDamage({
    required ItemCondition current,
    required int totalQty,
    required int brokenQty,
    required int damagedQty,
  }) {
    if (damagedQty <= 0) {
      return current;
    }
    if (totalQty <= 0 || brokenQty >= totalQty) {
      return ItemCondition.broken;
    }
    return ItemCondition.needsRepair;
  }

  /// Booking selesai dengan catatan yang tanggung jawabnya belum diverifikasi
  /// pengurus.
  static bool hasUnresolvedIssue(BookingModel booking) {
    return booking.status == BookingStatus.completedWithNotes &&
        booking.hasIssue &&
        !booking.issueResolved;
  }
}
