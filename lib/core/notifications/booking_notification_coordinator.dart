import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/booking_model.dart';
import '../models/user_model.dart';
import '../utils/formatters.dart';
import '../../features/approval/application/approval_providers.dart';
import '../../features/auth/application/auth_providers.dart';
import '../../features/booking/application/booking_providers.dart';
import '../../features/booking/data/booking_preferences.dart';
import '../../features/dashboard/application/dashboard_providers.dart';
import 'booking_notification_rules.dart';
import 'notification_service.dart';

final Provider<NotificationService> notificationServiceProvider =
    Provider<NotificationService>((Ref ref) => NotificationService());

/// F8 Notifikasi dasar (O-2): listener Firestore + notifikasi lokal saat app
/// berjalan. Tidak memakai FCM/Cloud Functions.
class BookingNotificationCoordinator {
  BookingNotificationCoordinator(this._ref) {
    _authSub = _ref.listen(authStateProvider, (previous, next) {
      final UserModel? user = next.value;
      final bool isLoggedIn = user != null && user.active;
      final String? uid = isLoggedIn ? user.uid : null;
      final bool? isAdmin = isLoggedIn ? user.isAdmin : null;
      if (uid == _activeUid && isAdmin == _activeIsAdmin) {
        return;
      }
      final bool accountChanged = _activeUid != null && _activeUid != uid;
      _activeUid = uid;
      _activeIsAdmin = isAdmin;
      _resetTracking();
      if (accountChanged) {
        unawaited(_ref.read(bookingPreferencesProvider).clearAccountData());
      }
      if (isLoggedIn) {
        unawaited(_bindForUser(user));
      }
    }, fireImmediately: true);
  }

  final Ref _ref;
  final Map<String, String> _lastStatusByBooking = <String, String>{};
  final Set<String> _knownPendingIds = <String>{};
  bool _pendingSnapshotReady = false;
  bool _memberSnapshotReady = false;
  ProviderSubscription<AsyncValue<UserModel?>>? _authSub;
  ProviderSubscription<AsyncValue<List<BookingModel>>>? _pendingSub;
  ProviderSubscription<AsyncValue<List<BookingModel>>>? _myBookingsSub;
  ProviderSubscription<AsyncValue<List<BookingModel>>>? _inUseSub;
  Timer? _reminderTimer;
  String? _activeUid;
  bool? _activeIsAdmin;

  void _resetTracking() {
    _reminderTimer?.cancel();
    _reminderTimer = null;
    _pendingSub?.close();
    _myBookingsSub?.close();
    _inUseSub?.close();
    _pendingSub = null;
    _myBookingsSub = null;
    _inUseSub = null;
    _lastStatusByBooking.clear();
    _knownPendingIds.clear();
    _pendingSnapshotReady = false;
    _memberSnapshotReady = false;
  }

  Future<void> _bindForUser(UserModel user) async {
    final NotificationService service = _ref.read(notificationServiceProvider);
    try {
      await service.initialize();
    } catch (error) {
      debugPrint('Gagal inisialisasi notifikasi: $error');
      return;
    }

    // Firestore stream hanya memancarkan perubahan data. Timer ini memastikan
    // pengingat H-1/hari-H/terlambat tetap dievaluasi saat app terus berjalan.
    _reminderTimer?.cancel();
    _reminderTimer = Timer.periodic(const Duration(hours: 1), (_) {
      _recheckReminders(user);
    });

    if (user.isAdmin) {
      _pendingSub = _ref.listen(pendingBookingsProvider, (previous, next) {
        next.whenData((List<BookingModel> bookings) {
          unawaited(_handlePendingSnapshot(bookings));
        });
      }, fireImmediately: true);
      _inUseSub = _ref.listen(inUseBookingsProvider, (previous, next) {
        next.whenData((List<BookingModel> bookings) {
          unawaited(_handleInUseSnapshot(bookings, user.uid));
        });
      }, fireImmediately: true);
      return;
    }

    // Anggota memakai query terfilter `userId` (PRD §14 kuota Spark), bukan
    // listener seluruh koleksi `bookings`.
    _myBookingsSub = _ref.listen(myBookingsProvider, (previous, next) {
      next.whenData((List<BookingModel> bookings) {
        unawaited(_handleMemberSnapshot(bookings, user.uid));
      });
    }, fireImmediately: true);
  }

  /// Dipanggil timer saat tidak ada perubahan Firestore, misalnya app dibiarkan
  /// terbuka sampai memasuki tanggal jatuh tempo.
  void _recheckReminders(UserModel user) {
    if (user.isAdmin) {
      _ref.read(inUseBookingsProvider).whenData((List<BookingModel> bookings) {
        unawaited(_handleInUseSnapshot(bookings, user.uid));
      });
      return;
    }
    _ref.read(myBookingsProvider).whenData((List<BookingModel> bookings) {
      unawaited(_handleMemberReminders(bookings, user.uid));
    });
  }

  Future<void> _handlePendingSnapshot(List<BookingModel> bookings) async {
    final BookingPreferences prefs = _ref.read(bookingPreferencesProvider);
    final NotificationService service = _ref.read(notificationServiceProvider);
    final Set<String> currentIds = bookings
        .map((BookingModel b) => b.id)
        .toSet();

    if (!_pendingSnapshotReady) {
      _knownPendingIds
        ..clear()
        ..addAll(currentIds);
      _pendingSnapshotReady = true;
      // Jangan spam notifikasi lama saat pertama kali app dibuka.
      for (final BookingModel booking in bookings) {
        await prefs.setNotifiedBookingState(
          booking.id,
          'admin-pending-seen:${booking.status.value}',
        );
      }
      return;
    }

    for (final BookingModel booking in bookings) {
      if (_knownPendingIds.contains(booking.id)) {
        continue;
      }
      final String key = 'admin-pending:${booking.id}';
      final String? seen = await prefs.notifiedBookingState(booking.id);
      if (seen == key) {
        continue;
      }
      await service.show(
        id: BookingNotificationRules.notificationId('pending:${booking.id}'),
        title: 'Booking baru menunggu persetujuan',
        body: BookingNotificationRules.adminPendingBody(booking),
      );
      await prefs.setNotifiedBookingState(booking.id, key);
    }

    _knownPendingIds
      ..clear()
      ..addAll(currentIds);
  }

  Future<void> _handleMemberSnapshot(
    List<BookingModel> bookings,
    String uid,
  ) async {
    final BookingPreferences prefs = _ref.read(bookingPreferencesProvider);
    final NotificationService service = _ref.read(notificationServiceProvider);

    if (!_memberSnapshotReady) {
      for (final BookingModel booking in bookings) {
        _lastStatusByBooking[booking.id] = booking.status.value;
        await prefs.setNotifiedBookingState(
          booking.id,
          'member-status:${booking.status.value}',
        );
      }
      _memberSnapshotReady = true;
      await _handleMemberReminders(bookings, uid);
      return;
    }

    for (final BookingModel booking in bookings) {
      final String? previous = _lastStatusByBooking[booking.id];
      _lastStatusByBooking[booking.id] = booking.status.value;
      if (previous == null || previous == booking.status.value) {
        continue;
      }
      if (booking.userId != uid) {
        continue;
      }
      final String stateKey = 'member-status:${booking.status.value}';
      final String? seen = await prefs.notifiedBookingState(booking.id);
      if (seen == stateKey) {
        continue;
      }
      final String? message = BookingNotificationRules.memberStatusMessage(
        booking,
      );
      if (message == null) {
        continue;
      }
      await service.show(
        id: BookingNotificationRules.notificationId(
          'status:${booking.id}:${booking.status.value}',
        ),
        title: 'Status Booking diperbarui',
        body: message,
      );
      await prefs.setNotifiedBookingState(booking.id, stateKey);
    }

    await _handleMemberReminders(bookings, uid);
  }

  Future<void> _handleInUseSnapshot(
    List<BookingModel> bookings,
    String adminUid,
  ) async {
    final BookingPreferences prefs = _ref.read(bookingPreferencesProvider);
    final NotificationService service = _ref.read(notificationServiceProvider);
    final DateTime now = DateTime.now();

    for (final BookingModel booking in bookings) {
      if (booking.userId == adminUid) {
        continue;
      }
      await _notifyForInUseBooking(
        booking: booking,
        uid: adminUid,
        now: now,
        prefs: prefs,
        service: service,
      );
    }
  }

  Future<void> _handleMemberReminders(
    List<BookingModel> bookings,
    String uid,
  ) async {
    final BookingPreferences prefs = _ref.read(bookingPreferencesProvider);
    final NotificationService service = _ref.read(notificationServiceProvider);
    final DateTime now = DateTime.now();

    for (final BookingModel booking in bookings) {
      if (booking.userId != uid || booking.status != BookingStatus.inUse) {
        continue;
      }
      await _notifyForInUseBooking(
        booking: booking,
        uid: uid,
        now: now,
        prefs: prefs,
        service: service,
      );
    }
  }

  Future<void> _notifyForInUseBooking({
    required BookingModel booking,
    required String uid,
    required DateTime now,
    required BookingPreferences prefs,
    required NotificationService service,
  }) async {
    final BookingReminderKind kind = BookingNotificationRules.reminderKind(
      booking,
      now: now,
    );
    if (kind == BookingReminderKind.none) {
      return;
    }
    final String idSeed = '${kind.name}:${booking.id}:$uid';
    final int id = BookingNotificationRules.notificationId(idSeed);
    final String key = BookingNotificationRules.reminderKey(
      kind: kind,
      bookingId: booking.id,
      uid: uid,
      due: booking.returnDate,
    );
    final String summary = BookingNotificationRules.itemSummary(booking);
    final String date = Formatters.date(booking.returnDate);

    switch (kind) {
      case BookingReminderKind.h1:
        await _notifyReminder(
          prefs: prefs,
          service: service,
          key: key,
          id: id,
          title: 'Pengingat pengembalian H-1',
          body: 'Booking $summary jatuh tempo besok ($date).',
        );
      case BookingReminderKind.h0:
        await _notifyReminder(
          prefs: prefs,
          service: service,
          key: key,
          id: id,
          title: 'Pengingat pengembalian hari ini',
          body: 'Booking $summary jatuh tempo hari ini ($date).',
        );
      case BookingReminderKind.late:
        await _notifyReminder(
          prefs: prefs,
          service: service,
          key: key,
          id: id,
          title: 'Booking terlambat',
          body: 'Booking $summary sudah melewati batas pengembalian ($date).',
        );
      case BookingReminderKind.none:
        return;
    }
  }

  Future<void> _notifyReminder({
    required BookingPreferences prefs,
    required NotificationService service,
    required String key,
    required int id,
    required String title,
    required String body,
  }) async {
    if (await prefs.wasReminderSent(key)) {
      return;
    }
    await service.show(id: id, title: title, body: body);
    await prefs.markReminderSent(key);
  }

  void dispose() {
    _reminderTimer?.cancel();
    _reminderTimer = null;
    _authSub?.close();
    _pendingSub?.close();
    _myBookingsSub?.close();
    _inUseSub?.close();
  }
}

final Provider<BookingNotificationCoordinator>
bookingNotificationCoordinatorProvider =
    Provider<BookingNotificationCoordinator>((Ref ref) {
      final BookingNotificationCoordinator coordinator =
          BookingNotificationCoordinator(ref);
      ref.onDispose(coordinator.dispose);
      return coordinator;
    });
