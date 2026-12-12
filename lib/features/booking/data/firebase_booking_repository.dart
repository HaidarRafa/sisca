import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/firestore_paths.dart';
import '../../../core/models/booking_model.dart';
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
    return _bookings.where('userId', isEqualTo: userId).snapshots().map((
      QuerySnapshot<Map<String, dynamic>> snapshot,
    ) {
      final List<BookingModel> list = snapshot.docs
          .map(BookingModel.fromFirestore)
          .toList();
      list.sort(
        (BookingModel a, BookingModel b) => (b.createdAt ?? DateTime(0))
            .compareTo(a.createdAt ?? DateTime(0)),
      );
      return list;
    });
  }

  @override
  Stream<BookingModel?> watchBooking(String id) {
    return _bookings.doc(id).snapshots().map(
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
  Future<void> cancelBooking(String id) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw const BookingException('Sesi berakhir. Silakan masuk kembali.');
    }

    final DocumentReference<Map<String, dynamic>> ref = _bookings.doc(id);
    late BookingModel booking;
    await _firestore.runTransaction((Transaction transaction) async {
      final DocumentSnapshot<Map<String, dynamic>> snap = await transaction
          .get(ref);
      if (!snap.exists) {
        throw const BookingException('Booking tidak ditemukan.');
      }
      booking = BookingModel.fromFirestore(snap);
      if (booking.userId != user.uid) {
        throw const BookingException(
          'Kamu hanya bisa membatalkan Booking milikmu.',
        );
      }
      if (booking.status != BookingStatus.pending) {
        throw const BookingException(
          'Booking hanya bisa dibatalkan saat masih menunggu.',
        );
      }

      transaction.update(ref, <String, dynamic>{
        'status': BookingStatus.cancelled.value,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      transaction.set(_logs.doc(), <String, dynamic>{
        'actorId': user.uid,
        'actorName': booking.userName,
        'action': 'booking_cancelled',
        'targetType': 'booking',
        'targetId': id,
        'detail': booking.purpose,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
