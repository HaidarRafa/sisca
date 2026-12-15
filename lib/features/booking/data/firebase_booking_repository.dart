import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/firestore_paths.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/models/booking_transition.dart';
import '../../../core/models/item_model.dart';
import '../../../core/utils/booking_rules.dart';
import 'booking_exception.dart';
import 'booking_repository.dart';

/// Implementasi [BookingRepository] memakai Cloud Firestore.
///
/// Semua perubahan status lewat Transaction dan dicatat ke `activityLogs`
/// (PRD §6, §7).
class FirebaseBookingRepository implements BookingRepository {
  FirebaseBookingRepository(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _bookings =>
      _firestore.collection(FirestorePaths.bookings);

  CollectionReference<Map<String, dynamic>> get _items =>
      _firestore.collection(FirestorePaths.items);

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(FirestorePaths.users);

  CollectionReference<Map<String, dynamic>> get _logs =>
      _firestore.collection(FirestorePaths.activityLogs);

  @override
  Stream<List<BookingModel>> watchMyBookings(String userId) {
    return _bookings
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) =>
              _sortedByCreatedAt(snapshot),
        );
  }

  @override
  Stream<List<BookingModel>> watchPendingBookings() {
    return _bookings
        .where('status', isEqualTo: BookingStatus.pending.value)
        .snapshots()
        .map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) =>
              _sortedByCreatedAt(snapshot),
        );
  }

  @override
  Stream<List<BookingModel>> watchApprovedBookings() {
    return _bookings
        .where('status', isEqualTo: BookingStatus.approved.value)
        .snapshots()
        .map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) =>
              _sortedByCreatedAt(snapshot),
        );
  }

  @override
  Stream<List<BookingModel>> watchInUseBookings() {
    return _bookings
        .where('status', isEqualTo: BookingStatus.inUse.value)
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snapshot) {
          final List<BookingModel> list = snapshot.docs
              .map(BookingModel.fromFirestore)
              .toList();
          list.sort(
            (BookingModel a, BookingModel b) =>
                a.returnDate.compareTo(b.returnDate),
          );
          return list;
        });
  }

  @override
  Stream<List<BookingModel>> watchAwaitingReturnBookings() {
    return _bookings
        .where('status', isEqualTo: BookingStatus.awaitingReturn.value)
        .snapshots()
        .map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) =>
              _sortedByCreatedAt(snapshot),
        );
  }

  @override
  Stream<List<BookingModel>> watchUnresolvedIssueBookings() {
    return _bookings.where('hasIssue', isEqualTo: true).snapshots().map((
      QuerySnapshot<Map<String, dynamic>> snapshot,
    ) {
      final List<BookingModel> list = snapshot.docs
          .map(BookingModel.fromFirestore)
          .where(
            (BookingModel booking) => BookingRules.hasUnresolvedIssue(booking),
          )
          .toList();
      list.sort(
        (BookingModel a, BookingModel b) =>
            (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
      );
      return list;
    });
  }

  @override
  Stream<BookingModel?> watchBooking(String id) {
    return _bookings
        .doc(id)
        .snapshots()
        .map(
          (DocumentSnapshot<Map<String, dynamic>> doc) =>
              doc.exists ? BookingModel.fromFirestore(doc) : null,
        );
  }

  @override
  Future<String> createBooking(BookingModel booking) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw const BookingException('Sesi berakhir. Silakan masuk kembali.');
    }

    final DocumentReference<Map<String, dynamic>> ref = _bookings.doc();
    await _firestore.runTransaction((Transaction transaction) async {
      final DocumentSnapshot<Map<String, dynamic>> userSnap = await transaction
          .get(_users.doc(user.uid));
      final Map<String, dynamic> userData =
          userSnap.data() ?? <String, dynamic>{};
      if (!(userData['active'] as bool? ?? true)) {
        throw const BookingException(
          'Akun tidak aktif sehingga tidak bisa membuat Booking.',
        );
      }

      final Map<String, ItemModel> itemsById = <String, ItemModel>{};
      for (final BookingItem line in booking.items) {
        final DocumentSnapshot<Map<String, dynamic>> itemSnap =
            await transaction.get(_items.doc(line.itemId));
        if (!itemSnap.exists) {
          throw BookingException('Barang "${line.name}" tidak ditemukan.');
        }
        itemsById[line.itemId] = ItemModel.fromFirestore(itemSnap);
      }

      final String? quantityError = BookingRules.quantityError(
        cart: booking.items,
        itemsById: itemsById,
      );
      if (quantityError != null) {
        throw BookingException(quantityError);
      }

      final DateTime now = DateTime.now();
      final String? borrowError = BookingRules.borrowDateError(
        booking.borrowDate,
        now: now,
      );
      if (borrowError != null) {
        throw BookingException(borrowError);
      }
      final String? returnError = BookingRules.returnDateError(
        borrowDate: BookingRules.dateOnly(booking.borrowDate),
        returnDate: booking.returnDate,
      );
      if (returnError != null) {
        throw BookingException(returnError);
      }
      final String? purposeError = BookingRules.purposeError(booking.purpose);
      if (purposeError != null) {
        throw BookingException(purposeError);
      }

      final Map<String, dynamic> data = booking.toCreateMap();
      data['userId'] = user.uid;
      data['userName'] = (userData['name'] as String?) ?? booking.userName;
      data['nim'] = (userData['nim'] as String?) ?? booking.nim;
      transaction.set(ref, data);

      transaction.set(_logs.doc(), <String, dynamic>{
        'actorId': user.uid,
        'actorName': data['userName'],
        'action': 'booking_created',
        'targetType': 'booking',
        'targetId': ref.id,
        'detail': booking.purpose.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    });

    return ref.id;
  }

  @override
  Future<void> cancelBooking(String id, {String? reason}) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw const BookingException('Sesi berakhir. Silakan masuk kembali.');
    }

    final DocumentReference<Map<String, dynamic>> ref = _bookings.doc(id);
    await _firestore.runTransaction((Transaction transaction) async {
      final DocumentSnapshot<Map<String, dynamic>> userSnap = await transaction
          .get(_users.doc(user.uid));
      final Map<String, dynamic> userData =
          userSnap.data() ?? <String, dynamic>{};
      final bool isAdmin = userData['role'] == 'admin';

      final DocumentSnapshot<Map<String, dynamic>> snap = await transaction.get(
        ref,
      );
      if (!snap.exists) {
        throw const BookingException('Booking tidak ditemukan.');
      }
      final BookingModel booking = BookingModel.fromFirestore(snap);

      if (booking.userId != user.uid && !isAdmin) {
        throw const BookingException(
          'Kamu hanya bisa membatalkan Booking milikmu.',
        );
      }

      if (booking.status == BookingStatus.pending) {
        transaction.update(ref, <String, dynamic>{
          'status': BookingStatus.cancelled.value,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else if (booking.status == BookingStatus.approved) {
        // BR-7: pembatalan setelah disetujui wajib beralasan.
        final String? reasonError = cancelReasonError(reason);
        if (reasonError != null) {
          throw BookingException(reasonError);
        }
        final String trimmedReason = reason!.trim();

        // BR-7: lepas stok yang tadinya dipesan.
        final Map<String, ItemModel> itemsById = await _readItems(
          transaction,
          booking,
        );
        final Map<String, int> qtyById = _qtyByItem(booking);
        for (final MapEntry<String, int> entry in qtyById.entries) {
          final ItemModel item = itemsById[entry.key]!;
          if (item.reservedQty < entry.value) {
            throw BookingException(
              'Stok pesanan "${item.name}" tidak konsisten. Hubungi pengurus.',
            );
          }
          transaction.update(_items.doc(entry.key), <String, dynamic>{
            'reservedQty': BookingRules.reservedOnCancelApproved(
              item.reservedQty,
              entry.value,
            ),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
        transaction.update(ref, <String, dynamic>{
          'status': BookingStatus.cancelled.value,
          'cancelReason': trimmedReason,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        throw const BookingException(
          'Booking ini tidak bisa dibatalkan pada status saat ini.',
        );
      }

      transaction.set(_logs.doc(), <String, dynamic>{
        'actorId': user.uid,
        'actorName': (userData['name'] as String?) ?? booking.userName,
        'action': 'booking_cancelled',
        'targetType': 'booking',
        'targetId': id,
        'detail': (reason?.trim().isNotEmpty ?? false)
            ? reason!.trim()
            : booking.purpose,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> approveBooking(String id) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw const BookingException('Sesi berakhir. Silakan masuk kembali.');
    }

    final DocumentReference<Map<String, dynamic>> ref = _bookings.doc(id);
    await _firestore.runTransaction((Transaction transaction) async {
      final Map<String, dynamic> admin = await _requireAdmin(transaction, user);

      final DocumentSnapshot<Map<String, dynamic>> snap = await transaction.get(
        ref,
      );
      if (!snap.exists) {
        throw const BookingException('Booking tidak ditemukan.');
      }
      final BookingModel booking = BookingModel.fromFirestore(snap);
      if (booking.status != BookingStatus.pending) {
        throw const BookingException(
          'Hanya Booking yang menunggu yang bisa disetujui.',
        );
      }

      final Map<String, ItemModel> itemsById = await _readItems(
        transaction,
        booking,
      );
      final Map<String, int> qtyById = _qtyByItem(booking);

      // BR-4: cek ulang ketersediaan saat menyetujui (Transaction).
      final List<BookingItem> aggregated = <BookingItem>[
        for (final MapEntry<String, int> entry in qtyById.entries)
          BookingItem(
            itemId: entry.key,
            name: itemsById[entry.key]!.name,
            qty: entry.value,
          ),
      ];
      final String? quantityError = BookingRules.quantityError(
        cart: aggregated,
        itemsById: itemsById,
      );
      if (quantityError != null) {
        throw BookingException(quantityError);
      }

      // BR-5: hanya menambah `reservedQty`; `borrowedQty` belum berubah.
      for (final MapEntry<String, int> entry in qtyById.entries) {
        final ItemModel item = itemsById[entry.key]!;
        transaction.update(_items.doc(entry.key), <String, dynamic>{
          'reservedQty': BookingRules.reservedOnApprove(
            item.reservedQty,
            entry.value,
          ),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      transaction.update(ref, <String, dynamic>{
        'status': BookingStatus.approved.value,
        'approvedBy': user.uid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.set(_logs.doc(), <String, dynamic>{
        'actorId': user.uid,
        'actorName': admin['name'],
        'action': 'booking_approved',
        'targetType': 'booking',
        'targetId': id,
        'detail': booking.purpose,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> rejectBooking(String id, String reason) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw const BookingException('Sesi berakhir. Silakan masuk kembali.');
    }

    final String? reasonError = rejectReasonError(reason);
    if (reasonError != null) {
      throw BookingException(reasonError);
    }
    final String trimmedReason = reason.trim();

    final DocumentReference<Map<String, dynamic>> ref = _bookings.doc(id);
    await _firestore.runTransaction((Transaction transaction) async {
      final Map<String, dynamic> admin = await _requireAdmin(transaction, user);

      final DocumentSnapshot<Map<String, dynamic>> snap = await transaction.get(
        ref,
      );
      if (!snap.exists) {
        throw const BookingException('Booking tidak ditemukan.');
      }
      final BookingModel booking = BookingModel.fromFirestore(snap);
      if (booking.status != BookingStatus.pending) {
        throw const BookingException(
          'Hanya Booking yang menunggu yang bisa ditolak.',
        );
      }

      transaction.update(ref, <String, dynamic>{
        'status': BookingStatus.rejected.value,
        'rejectReason': trimmedReason,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.set(_logs.doc(), <String, dynamic>{
        'actorId': user.uid,
        'actorName': admin['name'],
        'action': 'booking_rejected',
        'targetType': 'booking',
        'targetId': id,
        'detail': trimmedReason,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> markPickedUp(String id) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw const BookingException('Sesi berakhir. Silakan masuk kembali.');
    }

    final DocumentReference<Map<String, dynamic>> ref = _bookings.doc(id);
    await _firestore.runTransaction((Transaction transaction) async {
      final Map<String, dynamic> admin = await _requireAdmin(transaction, user);

      final DocumentSnapshot<Map<String, dynamic>> snap = await transaction.get(
        ref,
      );
      if (!snap.exists) {
        throw const BookingException('Booking tidak ditemukan.');
      }
      final BookingModel booking = BookingModel.fromFirestore(snap);
      if (booking.status != BookingStatus.approved) {
        throw const BookingException(
          'Hanya Booking yang disetujui yang bisa diambil.',
        );
      }

      final Map<String, ItemModel> itemsById = await _readItems(
        transaction,
        booking,
      );
      final Map<String, int> qtyById = _qtyByItem(booking);

      // BR-5: `reservedQty -= qty` dan `borrowedQty += qty`.
      for (final MapEntry<String, int> entry in qtyById.entries) {
        final ItemModel item = itemsById[entry.key]!;
        if (item.reservedQty < entry.value) {
          throw BookingException(
            'Stok pesanan "${item.name}" tidak konsisten. Hubungi pengurus.',
          );
        }
        final (
          int reservedQty,
          int borrowedQty,
        ) = BookingRules.reservedBorrowedOnPickUp(
          reservedQty: item.reservedQty,
          borrowedQty: item.borrowedQty,
          qty: entry.value,
        );
        transaction.update(_items.doc(entry.key), <String, dynamic>{
          'reservedQty': reservedQty,
          'borrowedQty': borrowedQty,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      transaction.update(ref, <String, dynamic>{
        'status': BookingStatus.inUse.value,
        'pickedUpAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.set(_logs.doc(), <String, dynamic>{
        'actorId': user.uid,
        'actorName': admin['name'],
        'action': 'booking_picked_up',
        'targetType': 'booking',
        'targetId': id,
        'detail': booking.purpose,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> requestReturn(String id) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw const BookingException('Sesi berakhir. Silakan masuk kembali.');
    }

    final DocumentReference<Map<String, dynamic>> ref = _bookings.doc(id);
    await _firestore.runTransaction((Transaction transaction) async {
      final DocumentSnapshot<Map<String, dynamic>> userSnap = await transaction
          .get(_users.doc(user.uid));
      final Map<String, dynamic> userData =
          userSnap.data() ?? <String, dynamic>{};
      if (!(userData['active'] as bool? ?? true)) {
        throw const BookingException(
          'Akun tidak aktif sehingga tidak bisa mengajukan pengembalian.',
        );
      }

      final DocumentSnapshot<Map<String, dynamic>> snap = await transaction.get(
        ref,
      );
      if (!snap.exists) {
        throw const BookingException('Booking tidak ditemukan.');
      }
      final BookingModel booking = BookingModel.fromFirestore(snap);
      if (booking.userId != user.uid) {
        throw const BookingException(
          'Kamu hanya bisa mengajukan pengembalian Booking milikmu.',
        );
      }
      if (booking.status != BookingStatus.inUse) {
        throw const BookingException(
          'Hanya Booking yang sedang dipakai yang bisa dikembalikan.',
        );
      }

      transaction.update(ref, <String, dynamic>{
        'status': BookingStatus.awaitingReturn.value,
        'returnedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.set(_logs.doc(), <String, dynamic>{
        'actorId': user.uid,
        'actorName': (userData['name'] as String?) ?? booking.userName,
        'action': 'booking_return_requested',
        'targetType': 'booking',
        'targetId': id,
        'detail': booking.purpose,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> verifyReturn(
    String id, {
    required bool withNotes,
    String? note,
    required Map<String, int> damagedByItem,
  }) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw const BookingException('Sesi berakhir. Silakan masuk kembali.');
    }

    final DocumentReference<Map<String, dynamic>> ref = _bookings.doc(id);
    await _firestore.runTransaction((Transaction transaction) async {
      final Map<String, dynamic> admin = await _requireAdmin(transaction, user);

      // Semua pembacaan dilakukan sebelum penulisan (aturan Transaction).
      final DocumentSnapshot<Map<String, dynamic>> snap = await transaction.get(
        ref,
      );
      if (!snap.exists) {
        throw const BookingException('Booking tidak ditemukan.');
      }
      final BookingModel booking = BookingModel.fromFirestore(snap);
      if (booking.status != BookingStatus.awaitingReturn) {
        throw const BookingException(
          'Hanya Booking yang menunggu verifikasi yang bisa diselesaikan.',
        );
      }
      if (booking.type != BookingType.items) {
        throw const BookingException(
          'Verifikasi Booking SC belum tersedia pada fase ini.',
        );
      }

      final Map<String, ItemModel> itemsById = await _readItems(
        transaction,
        booking,
      );
      final Map<String, int> qtyById = _qtyByItem(booking);

      int totalDamaged = 0;
      for (final MapEntry<String, int> entry in damagedByItem.entries) {
        final int? qty = qtyById[entry.key];
        if (qty == null) {
          throw const BookingException(
            'Barang rusak/hilang tidak termasuk dalam Booking ini.',
          );
        }
        if (entry.value < 0 || entry.value > qty) {
          final String name = itemsById[entry.key]!.name;
          throw BookingException(
            'Jumlah rusak/hilang "$name" harus antara 0 dan $qty.',
          );
        }
        totalDamaged += entry.value;
      }

      // F5: rusak/hilang memaksa "Selesai dengan Catatan".
      final bool hasIssue = withNotes || totalDamaged > 0;
      final String? noteError = verifierNoteError(note, withNotes: hasIssue);
      if (noteError != null) {
        throw BookingException(noteError);
      }
      final String? trimmedNote = hasIssue ? note!.trim() : null;

      final DateTime now = DateTime.now();
      final bool late = BookingRules.isOverdueAt(
        returnDate: booking.returnDate,
        now: now,
      );

      final DocumentReference<Map<String, dynamic>> memberRef = _users.doc(
        booking.userId,
      );
      final DocumentSnapshot<Map<String, dynamic>> memberSnap =
          await transaction.get(memberRef);

      // BR-6: kembalikan stok dan catat kerusakan/kehilangan.
      for (final MapEntry<String, int> entry in qtyById.entries) {
        final ItemModel item = itemsById[entry.key]!;
        if (item.borrowedQty < entry.value) {
          throw BookingException(
            'Stok dipinjam "${item.name}" tidak konsisten. Hubungi pengurus.',
          );
        }
        final (
          int borrowedQty,
          int brokenQty,
        ) = BookingRules.borrowedBrokenOnReturn(
          borrowedQty: item.borrowedQty,
          brokenQty: item.brokenQty,
          qty: entry.value,
          damagedQty: damagedByItem[entry.key] ?? 0,
        );
        final int damagedQty = damagedByItem[entry.key] ?? 0;
        final Map<String, dynamic> update = <String, dynamic>{
          'borrowedQty': borrowedQty,
          'brokenQty': brokenQty,
          'updatedAt': FieldValue.serverTimestamp(),
        };
        if (damagedQty > 0) {
          update['condition'] = BookingRules.conditionAfterDamage(
            current: item.condition,
            totalQty: item.totalQty,
            brokenQty: brokenQty,
            damagedQty: damagedQty,
          ).value;
        }
        transaction.update(_items.doc(entry.key), update);
      }

      // BR-12/BR-6: counter anggota bertambah bila terlambat / ada kerusakan.
      if (memberSnap.exists && (late || totalDamaged > 0)) {
        final Map<String, dynamic> member =
            memberSnap.data() ?? <String, dynamic>{};
        transaction.update(memberRef, <String, dynamic>{
          'lateCount': (member['lateCount'] as int? ?? 0) + (late ? 1 : 0),
          'damageCount':
              (member['damageCount'] as int? ?? 0) + (totalDamaged > 0 ? 1 : 0),
        });
      }

      final BookingStatus status = hasIssue
          ? BookingStatus.completedWithNotes
          : BookingStatus.completed;
      transaction.update(ref, <String, dynamic>{
        'status': status.value,
        'verifiedBy': user.uid,
        'verifierNote': trimmedNote,
        'hasIssue': hasIssue,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.set(_logs.doc(), <String, dynamic>{
        'actorId': user.uid,
        'actorName': admin['name'],
        'action': hasIssue
            ? 'booking_returned_with_notes'
            : 'booking_completed',
        'targetType': 'booking',
        'targetId': id,
        'detail': trimmedNote ?? booking.purpose,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> resolveIssue(String id) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw const BookingException('Sesi berakhir. Silakan masuk kembali.');
    }

    final DocumentReference<Map<String, dynamic>> ref = _bookings.doc(id);
    await _firestore.runTransaction((Transaction transaction) async {
      final Map<String, dynamic> admin = await _requireAdmin(transaction, user);
      final DocumentSnapshot<Map<String, dynamic>> snap = await transaction.get(
        ref,
      );
      if (!snap.exists) {
        throw const BookingException('Booking tidak ditemukan.');
      }
      final BookingModel booking = BookingModel.fromFirestore(snap);
      if (!BookingRules.hasUnresolvedIssue(booking)) {
        throw const BookingException(
          'Tanggung jawab kerusakan ini sudah selesai atau tidak perlu tindakan.',
        );
      }

      transaction.update(ref, <String, dynamic>{
        'issueResolved': true,
        'issueResolvedAt': FieldValue.serverTimestamp(),
        'issueResolvedBy': user.uid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.set(_logs.doc(), <String, dynamic>{
        'actorId': user.uid,
        'actorName': admin['name'],
        'action': 'booking_issue_resolved',
        'targetType': 'booking',
        'targetId': id,
        'detail': booking.verifierNote ?? booking.purpose,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }

  List<BookingModel> _sortedByCreatedAt(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    final List<BookingModel> list = snapshot.docs
        .map(BookingModel.fromFirestore)
        .toList();
    list.sort(
      (BookingModel a, BookingModel b) =>
          (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
    );
    return list;
  }

  /// Membaca semua `items` yang dirujuk Booking dengan satu kali baca per id.
  Future<Map<String, ItemModel>> _readItems(
    Transaction transaction,
    BookingModel booking,
  ) async {
    final Map<String, ItemModel> result = <String, ItemModel>{};
    for (final String itemId in _qtyByItem(booking).keys) {
      final DocumentSnapshot<Map<String, dynamic>> snap = await transaction.get(
        _items.doc(itemId),
      );
      if (!snap.exists) {
        final String name = booking.items
            .firstWhere((BookingItem line) => line.itemId == itemId)
            .name;
        throw BookingException('Barang "$name" tidak ditemukan.');
      }
      result[itemId] = ItemModel.fromFirestore(snap);
    }
    return result;
  }

  Map<String, int> _qtyByItem(BookingModel booking) {
    final Map<String, int> result = <String, int>{};
    for (final BookingItem line in booking.items) {
      result[line.itemId] = (result[line.itemId] ?? 0) + line.qty;
    }
    return result;
  }

  /// Memastikan pengguna aktif berperan `admin` (pengurus).
  Future<Map<String, dynamic>> _requireAdmin(
    Transaction transaction,
    User user,
  ) async {
    final DocumentSnapshot<Map<String, dynamic>> snap = await transaction.get(
      _users.doc(user.uid),
    );
    final Map<String, dynamic> data = snap.data() ?? <String, dynamic>{};
    if (data['role'] != 'admin') {
      throw const BookingException(
        'Hanya pengurus yang bisa melakukan aksi ini.',
      );
    }
    if (!(data['active'] as bool? ?? true)) {
      throw const BookingException(
        'Akun tidak aktif sehingga tidak bisa melakukan aksi ini.',
      );
    }
    return data;
  }
}
