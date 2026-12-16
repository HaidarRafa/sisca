import 'package:flutter_test/flutter_test.dart';
import 'package:sisca/core/models/booking_model.dart';
import 'package:sisca/core/notifications/booking_notification_rules.dart';

BookingModel _booking({
  required BookingStatus status,
  required DateTime returnDate,
  String? rejectReason,
}) {
  return BookingModel(
    id: 'b1',
    userId: 'u1',
    userName: 'Siti',
    nim: '123',
    type: BookingType.items,
    items: const <BookingItem>[
      BookingItem(itemId: 'i1', name: 'Kabel', qty: 2),
    ],
    borrowDate: returnDate.subtract(const Duration(days: 2)),
    returnDate: returnDate,
    purpose: 'Tes',
    status: status,
    rejectReason: rejectReason,
  );
}

void main() {
  final DateTime today = DateTime(2026, 1, 10, 15, 30);

  group('BookingNotificationRules.reminderKind', () {
    test('H-1, hari-H, dan terlambat mengikuti tanggal kembali', () {
      expect(
        BookingNotificationRules.reminderKind(
          _booking(
            status: BookingStatus.inUse,
            returnDate: DateTime(2026, 1, 11, 23, 59),
          ),
          now: today,
        ),
        BookingReminderKind.h1,
      );
      expect(
        BookingNotificationRules.reminderKind(
          _booking(
            status: BookingStatus.inUse,
            returnDate: DateTime(2026, 1, 10, 23, 59),
          ),
          now: today,
        ),
        BookingReminderKind.h0,
      );
      expect(
        BookingNotificationRules.reminderKind(
          _booking(
            status: BookingStatus.inUse,
            returnDate: DateTime(2026, 1, 9),
          ),
          now: today,
        ),
        BookingReminderKind.late,
      );
    });

    test('tidak mengingatkan sebelum H-1 atau status bukan in_use', () {
      expect(
        BookingNotificationRules.reminderKind(
          _booking(
            status: BookingStatus.inUse,
            returnDate: DateTime(2026, 1, 12),
          ),
          now: today,
        ),
        BookingReminderKind.none,
      );
      expect(
        BookingNotificationRules.reminderKind(
          _booking(
            status: BookingStatus.awaitingReturn,
            returnDate: DateTime(2026, 1, 9),
          ),
          now: today,
        ),
        BookingReminderKind.none,
      );
    });
  });

  group('BookingNotificationRules pesan', () {
    test('pengurus melihat nama anggota dan ringkasan barang', () {
      expect(
        BookingNotificationRules.adminPendingBody(
          _booking(
            status: BookingStatus.pending,
            returnDate: DateTime(2026, 1, 12),
          ),
        ),
        'Siti mengajukan peminjaman Kabel (2).',
      );
    });

    test('anggota melihat pesan status Booking dalam Bahasa Indonesia', () {
      expect(
        BookingNotificationRules.memberStatusMessage(
          _booking(
            status: BookingStatus.approved,
            returnDate: DateTime(2026, 1, 12),
          ),
        ),
        contains('disetujui'),
      );
      expect(
        BookingNotificationRules.memberStatusMessage(
          _booking(
            status: BookingStatus.rejected,
            returnDate: DateTime(2026, 1, 12),
            rejectReason: 'Stok habis',
          ),
        ),
        contains('Alasan: Stok habis'),
      );
      expect(
        BookingNotificationRules.memberStatusMessage(
          _booking(
            status: BookingStatus.completed,
            returnDate: DateTime(2026, 1, 12),
          ),
        ),
        contains('sudah diverifikasi'),
      );
    });

    test(
      'status awal dan awaiting_return tidak mengirim notifikasi status',
      () {
        expect(
          BookingNotificationRules.memberStatusMessage(
            _booking(
              status: BookingStatus.pending,
              returnDate: DateTime(2026, 1, 12),
            ),
          ),
          isNull,
        );
        expect(
          BookingNotificationRules.memberStatusMessage(
            _booking(
              status: BookingStatus.awaitingReturn,
              returnDate: DateTime(2026, 1, 12),
            ),
          ),
          isNull,
        );
      },
    );
  });

  test('kunci dan ID notifikasi stabil serta positif', () {
    final String key = BookingNotificationRules.reminderKey(
      kind: BookingReminderKind.late,
      bookingId: 'b1',
      uid: 'u1',
      due: DateTime(2026, 1, 9),
    );
    expect(key, contains('2026-01-09'));
    expect(
      BookingNotificationRules.notificationId(key),
      BookingNotificationRules.notificationId(key),
    );
    expect(BookingNotificationRules.notificationId(key), greaterThan(0));
  });
}
