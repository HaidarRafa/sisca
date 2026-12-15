import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/booking_model.dart';
import '../../approval/application/approval_providers.dart';
import '../../booking/application/booking_providers.dart';

/// Booking in_use untuk ringkasan "Sedang Dipinjam" di Dashboard pengurus
/// (PRD §9, F7). Urut jatuh tempo terdekat lebih dulu.
final StreamProvider<List<BookingModel>> inUseBookingsProvider =
    StreamProvider<List<BookingModel>>((Ref ref) {
      return ref.watch(bookingRepositoryProvider).watchInUseBookings();
    });

final StreamProvider<List<BookingModel>> dashboardPendingBookingsProvider =
    pendingBookingsProvider;

final StreamProvider<List<BookingModel>>
dashboardAwaitingReturnBookingsProvider = awaitingReturnBookingsProvider;

final StreamProvider<List<BookingModel>>
dashboardUnresolvedIssueBookingsProvider = unresolvedIssueBookingsProvider;
