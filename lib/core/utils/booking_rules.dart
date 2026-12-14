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
}
