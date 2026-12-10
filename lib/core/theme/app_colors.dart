import 'package:material_ui/material_ui.dart';

/// Palet warna aplikasi.
///
/// Seed utama: Hijau/Teal (keputusan tim). Warna status Booking mengikuti PRD §7.
class AppColors {
  const AppColors._();

  static const Color seed = Color(0xFF009688);

  static const Color statusPending = Color(0xFFF9A825);
  static const Color statusApproved = Color(0xFF2E7D32);
  static const Color statusInUse = Color(0xFF1565C0);
  static const Color statusAwaitingReturn = Color(0xFFEF6C00);
  static const Color statusCompleted = Color(0xFF757575);
  static const Color statusWithNotes = Color(0xFF757575);
  static const Color statusRejected = Color(0xFFC62828);
  static const Color statusCancelled = Color(0xFF9E9E9E);
  static const Color statusLate = Color(0xFFD32F2F);
}
