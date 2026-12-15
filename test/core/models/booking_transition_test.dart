import 'package:flutter_test/flutter_test.dart';
import 'package:sisca/core/models/booking_model.dart';
import 'package:sisca/core/models/booking_transition.dart';

void main() {
  bool allowed(
    BookingStatus? from,
    BookingStatus to, {
    bool isAdmin = false,
    bool isOwner = true,
    bool hasRejectReason = false,
  }) {
    return canTransition(
      from: from,
      to: to,
      isAdmin: isAdmin,
      isOwner: isOwner,
      hasRejectReason: hasRejectReason,
    );
  }

  group('canTransition - pembuatan', () {
    test('Booking baru hanya menjadi pending', () {
      expect(allowed(null, BookingStatus.pending), isTrue);
      expect(allowed(null, BookingStatus.approved), isFalse);
    });
  });

  group('canTransition - pending', () {
    test('pengurus menyetujui, anggota tidak', () {
      expect(
        allowed(BookingStatus.pending, BookingStatus.approved, isAdmin: true),
        isTrue,
      );
      expect(allowed(BookingStatus.pending, BookingStatus.approved), isFalse);
    });

    test('penolakan wajib alasan (BR-8)', () {
      expect(
        allowed(
          BookingStatus.pending,
          BookingStatus.rejected,
          isAdmin: true,
          hasRejectReason: true,
        ),
        isTrue,
      );
      expect(
        allowed(BookingStatus.pending, BookingStatus.rejected, isAdmin: true),
        isFalse,
      );
      expect(
        allowed(
          BookingStatus.pending,
          BookingStatus.rejected,
          hasRejectReason: true,
        ),
        isFalse,
      );
    });

    test('pemilik atau pengurus bisa membatalkan (BR-3)', () {
      expect(allowed(BookingStatus.pending, BookingStatus.cancelled), isTrue);
      expect(
        allowed(
          BookingStatus.pending,
          BookingStatus.cancelled,
          isOwner: false,
          isAdmin: true,
        ),
        isTrue,
      );
      expect(
        allowed(BookingStatus.pending, BookingStatus.cancelled, isOwner: false),
        isFalse,
      );
    });
  });

  group('canTransition - approved', () {
    test('hanya pengurus boleh Sudah diambil', () {
      expect(
        allowed(BookingStatus.approved, BookingStatus.inUse, isAdmin: true),
        isTrue,
      );
      expect(allowed(BookingStatus.approved, BookingStatus.inUse), isFalse);
    });

    test('batal setelah approved oleh pemilik/pengurus (BR-7)', () {
      expect(allowed(BookingStatus.approved, BookingStatus.cancelled), isTrue);
      expect(
        allowed(
          BookingStatus.approved,
          BookingStatus.cancelled,
          isOwner: false,
          isAdmin: true,
        ),
        isTrue,
      );
    });
  });

  group('canTransition - in_use & pengembalian', () {
    test('pemilik mengajukan kembali', () {
      expect(
        allowed(BookingStatus.inUse, BookingStatus.awaitingReturn),
        isTrue,
      );
      expect(
        allowed(
          BookingStatus.inUse,
          BookingStatus.awaitingReturn,
          isOwner: false,
        ),
        isFalse,
      );
    });

    test('pengurus menyelesaikan', () {
      expect(
        allowed(
          BookingStatus.awaitingReturn,
          BookingStatus.completed,
          isAdmin: true,
        ),
        isTrue,
      );
      expect(
        allowed(
          BookingStatus.awaitingReturn,
          BookingStatus.completedWithNotes,
          isAdmin: true,
        ),
        isTrue,
      );
      expect(
        allowed(BookingStatus.awaitingReturn, BookingStatus.completed),
        isFalse,
      );
    });
  });

  group('canTransition - status akhir tidak bisa berubah', () {
    for (final BookingStatus terminal in <BookingStatus>[
      BookingStatus.completed,
      BookingStatus.completedWithNotes,
      BookingStatus.rejected,
      BookingStatus.cancelled,
    ]) {
      test('${terminal.value} tetap', () {
        expect(
          allowed(terminal, BookingStatus.approved, isAdmin: true),
          isFalse,
        );
        expect(
          allowed(terminal, BookingStatus.cancelled, isAdmin: true),
          isFalse,
        );
      });
    }
  });

  group('rejectReasonError (BR-8)', () {
    test('kurang dari 5 karakter ditolak', () {
      expect(rejectReasonError(null), isNotNull);
      expect(rejectReasonError('  a  '), isNotNull);
      expect(rejectReasonError('mpat'), isNotNull);
    });

    test('minimal 5 karakter diterima', () {
      expect(rejectReasonError('salah'), isNull);
      expect(rejectReasonError('  barang rusak  '), isNull);
    });
  });

  group('cancelReasonError (BR-7)', () {
    test('kurang dari 5 karakter ditolak', () {
      expect(cancelReasonError(null), isNotNull);
      expect(cancelReasonError('  a  '), isNotNull);
      expect(cancelReasonError('bata'), isNotNull);
    });

    test('minimal 5 karakter diterima', () {
      expect(cancelReasonError('acara batal'), isNull);
      expect(cancelReasonError('  tidak jadi  '), isNull);
    });
  });

  group('verifierNoteError (F5)', () {
    test('Selesai tanpa catatan tidak mewajibkan catatan', () {
      expect(verifierNoteError(null, withNotes: false), isNull);
      expect(verifierNoteError('', withNotes: false), isNull);
    });

    test('Selesai dengan Catatan wajib minimal 5 karakter', () {
      expect(verifierNoteError(null, withNotes: true), isNotNull);
      expect(verifierNoteError('  a  ', withNotes: true), isNotNull);
      expect(verifierNoteError('bata', withNotes: true), isNotNull);
    });

    test('Selesai dengan Catatan menerima catatan valid', () {
      expect(verifierNoteError('satu rusak', withNotes: true), isNull);
      expect(verifierNoteError('  ada goresan  ', withNotes: true), isNull);
    });
  });
}
