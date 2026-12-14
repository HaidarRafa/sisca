import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/booking_model.dart';
import '../../booking/application/booking_providers.dart';

/// Booking `in_use` untuk ringkasan "Sedang Dipinjam" di Dashboard pengurus
/// (PRD §9, F7 awal). Urut jatuh tempo terdekat lebih dulu.
final StreamProvider<List<BookingModel>> inUseBookingsProvider =
    StreamProvider<List<BookingModel>>((Ref ref) {
      return ref.watch(bookingRepositoryProvider).watchInUseBookings();
    });
