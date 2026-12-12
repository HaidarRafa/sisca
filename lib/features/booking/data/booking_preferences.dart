import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan preferensi lokal formulir Booking (F3).
///
/// "Tujuan terakhir diingat lokal" — paket `shared_preferences` di luar daftar
/// paket Fase 1 (penyimpangan yang disetujui tim).
class BookingPreferences {
  static const String _lastPurposeKey = 'booking.lastPurpose';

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
}
