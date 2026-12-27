/// Kesalahan domain Booking dengan pesan siap tampil (Bahasa Indonesia).
class BookingException implements Exception {
  const BookingException(this.message);

  final String message;

  @override
  String toString() => message;
}
