import '../models/booking_model.dart';
import '../utils/booking_rules.dart';

/// Jenis pengingat pengembalian yang merupakan turunan dari tanggal (F8).
enum BookingReminderKind { none, h1, h0, late }

/// Logika murni untuk menentukan isi notifikasi F8 (tanpa Firebase/plugin).
class BookingNotificationRules {
  const BookingNotificationRules._();

  /// pengingat H-1, hari-H, dan penanda Terlambat (BR-12).
  ///
  /// Terlambat tetap merupakan tampilan turunan: status Booking tidak diubah.
  static BookingReminderKind reminderKind(
    BookingModel booking, {
    required DateTime now,
  }) {
    if (booking.status != BookingStatus.inUse) {
      return BookingReminderKind.none;
    }

    final DateTime due = BookingRules.dateOnly(booking.returnDate);
    final DateTime today = BookingRules.dateOnly(now);
    final int dayDiff = due.difference(today).inDays;

    if (dayDiff == 1) {
      return BookingReminderKind.h1;
    }
    if (dayDiff == 0) {
      return BookingReminderKind.h0;
    }
    if (dayDiff < 0) {
      return BookingReminderKind.late;
    }
    return BookingReminderKind.none;
  }

  /// Ringkasan singkat barang untuk teks notifikasi (Bahasa Indonesia).
  static String itemSummary(BookingModel booking) {
    if (booking.items.isEmpty) {
      return 'barang';
    }
    if (booking.items.length == 1) {
      final BookingItem item = booking.items.first;
      return '${item.name} (${item.qty})';
    }
    return '${booking.items.first.name} dan ${booking.items.length - 1} barang lain';
  }

  /// Pengurus diberi tahu saat ada Booking baru menunggu persetujuan.
  static String adminPendingBody(BookingModel booking) {
    return '${booking.userName} mengajukan peminjaman ${itemSummary(booking)}.';
  }

  /// Anggota diberi tahu saat status Booking-nya berubah.
  ///
  /// `awaiting_return` tidak di-notifikasi terpisah karena sudah menjadi
  /// pengingat pengembalian hari-H; `pending` adalah status saat Booking dibuat.
  static String? memberStatusMessage(BookingModel booking) {
    switch (booking.status) {
      case BookingStatus.approved:
        return 'Booking ${itemSummary(booking)} disetujui. '
            'Silakan ambil sesuai kesepakatan.';
      case BookingStatus.rejected:
        final String reason = booking.rejectReason?.trim() ?? '';
        return reason.isEmpty
            ? 'Booking ${itemSummary(booking)} ditolak.'
            : 'Booking ${itemSummary(booking)} ditolak. Alasan: $reason';
      case BookingStatus.inUse:
        return 'Booking ${itemSummary(booking)} sudah ditandai diambil.';
      case BookingStatus.completed:
        return 'Pengembalian ${itemSummary(booking)} sudah diverifikasi. '
            'Terima kasih.';
      case BookingStatus.completedWithNotes:
        return 'Pengembalian ${itemSummary(booking)} selesai dengan catatan. '
            'Cek detail Booking.';
      case BookingStatus.cancelled:
        return 'Booking ${itemSummary(booking)} dibatalkan.';
      case BookingStatus.pending:
      case BookingStatus.awaitingReturn:
        return null;
    }
  }

  /// Kunci idempoten agar notifikasi yang sama tidak muncul dua kali.
  static String reminderKey({
    required BookingReminderKind kind,
    required String bookingId,
    required String uid,
    required DateTime due,
  }) {
    final String suffix = kind == BookingReminderKind.late
        ? ':${BookingRules.dateOnly(due).toIso8601String()}'
        : '';
    return '${kind.name}:$bookingId:$uid$suffix';
  }

  /// ID lokal harus positif 31-bit dan stabil untuk satu Booking + jenis notif.
  static int notificationId(String input) {
    const int mask = 0x7fffffff;
    int hash = 0;
    for (final int code in input.codeUnits) {
      hash = ((hash * 31) + code) & mask;
    }
    return hash == 0 ? 1 : hash;
  }
}
