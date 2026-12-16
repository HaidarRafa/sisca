import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan preferensi lokal formulir Booking (F3) dan state notifikasi F8.
///
/// Catatan: paket `shared_preferences` di luar daftar paket Fase 1 di PRD;
/// penyimpangan sudah tercatat dan perlu persetujuan tim.
class BookingPreferences {
  static const String _lastPurposeKey = 'booking.lastPurpose';
  static const String _notifiedBookingPrefix = 'notif.booking.';
  static const String _reminderPrefix = 'notif.reminder.';

  Future<String?> lastPurpose() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? value = prefs.getString(_lastPurposeKey);
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return value;
  }

  Future<void> saveLastPurpose(String purpose) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastPurposeKey, purpose.trim());
  }

  Future<String?> notifiedBookingState(String bookingId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('$_notifiedBookingPrefix$bookingId');
  }

  Future<void> setNotifiedBookingState(String bookingId, String state) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_notifiedBookingPrefix$bookingId', state);
  }

  Future<bool> wasReminderSent(String key) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool('$_reminderPrefix$key') ?? false;
  }

  Future<void> markReminderSent(String key) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$_reminderPrefix$key', true);
  }
}
