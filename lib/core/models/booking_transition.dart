import 'booking_model.dart';

/// Tabel transisi status Booking (PRD §7).
///
/// `from == null` berarti Booking baru. Aktor diperiksa lewat `isAdmin` dan
/// `isOwner`. Penolakan wajib punya alasan (BR-8) yang sudah divalidasi
/// panjangnya oleh `hasRejectReason`.
bool canTransition({
  required BookingStatus? from,
  required BookingStatus to,
  required bool isAdmin,
  required bool isOwner,
  bool hasRejectReason = false,
}) {
  if (from == null) {
    return to == BookingStatus.pending;
  }

  switch (from) {
    case BookingStatus.pending:
      if (to == BookingStatus.approved) {
        return isAdmin;
      }
      if (to == BookingStatus.rejected) {
        return isAdmin && hasRejectReason;
      }
      if (to == BookingStatus.cancelled) {
        return isOwner || isAdmin;
      }
      return false;
    case BookingStatus.approved:
      if (to == BookingStatus.inUse) {
        return isAdmin;
      }
      if (to == BookingStatus.cancelled) {
        return isOwner || isAdmin;
      }
      return false;
    case BookingStatus.inUse:
      return to == BookingStatus.awaitingReturn && isOwner;
    case BookingStatus.awaitingReturn:
      if (to == BookingStatus.completed ||
          to == BookingStatus.completedWithNotes) {
        return isAdmin;
      }
      return false;
    case BookingStatus.completed:
    case BookingStatus.completedWithNotes:
    case BookingStatus.rejected:
    case BookingStatus.cancelled:
      return false;
  }
}

/// Alasan penolakan wajib minimal 5 karakter (BR-8).
String? rejectReasonError(String? value) {
  final String text = value?.trim() ?? '';
  if (text.length < 5) {
    return 'Alasan penolakan minimal 5 karakter.';
  }
  return null;
}

/// Alasan pembatalan Booking `approved` wajib minimal 5 karakter (BR-7).
String? cancelReasonError(String? value) {
  final String text = value?.trim() ?? '';
  if (text.length < 5) {
    return 'Alasan pembatalan minimal 5 karakter.';
  }
  return null;
}

/// Catatan verifikasi "Selesai dengan Catatan" wajib minimal 5 karakter
/// (PRD §7, F5). Untuk "Selesai" biasa catatan tidak diwajibkan.
String? verifierNoteError(String? value, {required bool withNotes}) {
  if (!withNotes) {
    return null;
  }
  final String text = value?.trim() ?? '';
  if (text.length < 5) {
    return 'Catatan verifikasi minimal 5 karakter.';
  }
  return null;
}
