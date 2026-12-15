import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/booking_model.dart';
import '../../../core/models/item_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/utils/booking_rules.dart';
import '../../inventory/application/inventory_providers.dart';
import '../data/booking_exception.dart';
import 'booking_providers.dart';

class BookingActionState {
  const BookingActionState({this.isLoading = false, this.errorMessage});

  final bool isLoading;
  final String? errorMessage;
}

final NotifierProvider<BookingController, BookingActionState>
bookingControllerProvider =
    NotifierProvider<BookingController, BookingActionState>(
      BookingController.new,
    );

class BookingController extends Notifier<BookingActionState> {
  @override
  BookingActionState build() => const BookingActionState();

  Future<String?> createBooking({
    required UserModel user,
    required List<BookingItem> items,
    required DateTime borrowDate,
    required DateTime returnDate,
    required String purpose,
  }) async {
    state = const BookingActionState(isLoading: true);

    final DateTime borrow = BookingRules.dateOnly(borrowDate);
    final DateTime due = BookingRules.dateOnly(returnDate);

    final List<ItemModel>? knownItems = ref.read(itemsProvider).value;
    if (knownItems != null) {
      final String? quantityError = BookingRules.quantityError(
        cart: items,
        itemsById: <String, ItemModel>{
          for (final ItemModel item in knownItems) item.id: item,
        },
      );
      if (quantityError != null) {
        state = BookingActionState(errorMessage: quantityError);
        return null;
      }
    }

    final String? borrowError = BookingRules.borrowDateError(
      borrow,
      now: DateTime.now(),
    );
    if (borrowError != null) {
      state = BookingActionState(errorMessage: borrowError);
      return null;
    }
    final String? returnError = BookingRules.returnDateError(
      borrowDate: borrow,
      returnDate: due,
    );
    if (returnError != null) {
      state = BookingActionState(errorMessage: returnError);
      return null;
    }
    final String? purposeError = BookingRules.purposeError(purpose);
    if (purposeError != null) {
      state = BookingActionState(errorMessage: purposeError);
      return null;
    }

    final BookingModel booking = BookingModel(
      id: '',
      userId: user.uid,
      userName: user.name,
      nim: user.nim,
      type: BookingType.items,
      items: items,
      borrowDate: borrow,
      returnDate: due,
      purpose: purpose.trim(),
      status: BookingStatus.pending,
    );

    try {
      final String id = await ref
          .read(bookingRepositoryProvider)
          .createBooking(booking);
      try {
        await ref
            .read(bookingPreferencesProvider)
            .saveLastPurpose(purpose.trim());
      } catch (error) {
        debugPrint('Gagal menyimpan tujuan terakhir: $error');
      }
      state = const BookingActionState();
      return id;
    } on BookingException catch (error) {
      state = BookingActionState(errorMessage: error.message);
      return null;
    } on FirebaseException catch (error) {
      state = BookingActionState(errorMessage: _mapFirebase(error));
      return null;
    } catch (_) {
      state = const BookingActionState(
        errorMessage: 'Gagal membuat Booking. Coba lagi.',
      );
      return null;
    }
  }

  Future<bool> cancelBooking(String id, {String? reason}) async {
    state = const BookingActionState(isLoading: true);
    try {
      await ref
          .read(bookingRepositoryProvider)
          .cancelBooking(id, reason: reason);
      state = const BookingActionState();
      return true;
    } on BookingException catch (error) {
      state = BookingActionState(errorMessage: error.message);
      return false;
    } on FirebaseException catch (error) {
      state = BookingActionState(errorMessage: _mapFirebase(error));
      return false;
    } catch (_) {
      state = const BookingActionState(
        errorMessage: 'Gagal membatalkan Booking. Coba lagi.',
      );
      return false;
    }
  }

  Future<bool> requestReturn(String id) async {
    state = const BookingActionState(isLoading: true);
    try {
      await ref.read(bookingRepositoryProvider).requestReturn(id);
      state = const BookingActionState();
      return true;
    } on BookingException catch (error) {
      state = BookingActionState(errorMessage: error.message);
      return false;
    } on FirebaseException catch (error) {
      state = BookingActionState(errorMessage: _mapFirebase(error));
      return false;
    } catch (_) {
      state = const BookingActionState(
        errorMessage: 'Gagal mengajukan pengembalian. Coba lagi.',
      );
      return false;
    }
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = const BookingActionState();
    }
  }

  String _mapFirebase(FirebaseException error) {
    if (error.code == 'permission-denied') {
      return 'Akses ditolak. Pastikan Security Rules sudah dipublikasikan '
          'dan akun Anda aktif.';
    }
    return 'Terjadi kesalahan. Coba lagi.';
  }
}
