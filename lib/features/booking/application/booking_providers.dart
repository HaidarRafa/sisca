import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/booking_model.dart';
import '../../../core/utils/booking_rules.dart';
import '../../auth/application/auth_providers.dart';
import '../data/booking_preferences.dart';
import '../data/booking_repository.dart';
import '../data/firebase_booking_repository.dart';

final Provider<BookingRepository> bookingRepositoryProvider =
    Provider<BookingRepository>((Ref ref) {
      return FirebaseBookingRepository(
        FirebaseAuth.instance,
        FirebaseFirestore.instance,
      );
    });

final Provider<BookingPreferences> bookingPreferencesProvider =
    Provider<BookingPreferences>((Ref ref) => BookingPreferences());

/// Booking milik pengguna aktif (PRD §14: query terfilter `userId`).
final StreamProvider<List<BookingModel>> myBookingsProvider =
    StreamProvider<List<BookingModel>>((Ref ref) {
      final String? uid = ref.watch(authStateProvider).value?.uid;
      if (uid == null) {
        return Stream<List<BookingModel>>.value(const <BookingModel>[]);
      }
      return ref.watch(bookingRepositoryProvider).watchMyBookings(uid);
    });

final bookingProvider = StreamProvider.family<BookingModel?, String>((
  Ref ref,
  String id,
) {
  return ref.watch(bookingRepositoryProvider).watchBooking(id);
});

/// Booking milik anggota yang punya catatan kerusakan/kehilangan belum selesai.
final Provider<List<BookingModel>> myUnresolvedIssueBookingsProvider =
    Provider<List<BookingModel>>((Ref ref) {
      return ref
              .watch(myBookingsProvider)
              .value
              ?.where(BookingRules.hasUnresolvedIssue)
              .toList(growable: false) ??
          const <BookingModel>[];
    });
