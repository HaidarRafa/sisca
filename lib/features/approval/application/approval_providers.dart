import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/booking_model.dart';
import '../../booking/application/booking_providers.dart';

/// Antrean persetujuan pengurus: Booking `pending` (PRD §9, F4).
final StreamProvider<List<BookingModel>> pendingBookingsProvider =
    StreamProvider<List<BookingModel>>((Ref ref) {
      return ref.watch(bookingRepositoryProvider).watchPendingBookings();
    });

/// Booking `approved` yang menunggu aksi "Sudah diambil" (PRD §10 F4).
final StreamProvider<List<BookingModel>> approvedBookingsProvider =
    StreamProvider<List<BookingModel>>((Ref ref) {
      return ref.watch(bookingRepositoryProvider).watchApprovedBookings();
    });

/// Booking `awaiting_return` yang menunggu verifikasi pengembalian (F5).
final StreamProvider<List<BookingModel>> awaitingReturnBookingsProvider =
    StreamProvider<List<BookingModel>>((Ref ref) {
      return ref.watch(bookingRepositoryProvider).watchAwaitingReturnBookings();
    });

/// Booking dengan kerusakan/kehilangan yang tanggung jawabnya belum selesai.
final StreamProvider<List<BookingModel>> unresolvedIssueBookingsProvider =
    StreamProvider<List<BookingModel>>((Ref ref) {
      return ref
          .watch(bookingRepositoryProvider)
          .watchUnresolvedIssueBookings();
    });
