import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../booking/data/booking_exception.dart';
import '../../booking/application/booking_providers.dart';

class ApprovalActionState {
  const ApprovalActionState({this.isLoading = false, this.errorMessage});

  final bool isLoading;
  final String? errorMessage;
}

final NotifierProvider<ApprovalController, ApprovalActionState>
approvalControllerProvider =
    NotifierProvider<ApprovalController, ApprovalActionState>(
      ApprovalController.new,
    );

/// Aksi pengurus atas Booking (PRD §10 F4): setujui, tolak, Sudah diambil.
class ApprovalController extends Notifier<ApprovalActionState> {
  @override
  ApprovalActionState build() => const ApprovalActionState();

  Future<bool> approve(String id) async {
    state = const ApprovalActionState(isLoading: true);
    try {
      await ref.read(bookingRepositoryProvider).approveBooking(id);
      state = const ApprovalActionState();
      return true;
    } on BookingException catch (error) {
      state = ApprovalActionState(errorMessage: error.message);
      return false;
    } on FirebaseException catch (error) {
      state = ApprovalActionState(errorMessage: _mapFirebase(error));
      return false;
    } catch (_) {
      state = const ApprovalActionState(
        errorMessage: 'Gagal menyetujui Booking. Coba lagi.',
      );
      return false;
    }
  }

  Future<bool> reject(String id, String reason) async {
    state = const ApprovalActionState(isLoading: true);
    try {
      await ref.read(bookingRepositoryProvider).rejectBooking(id, reason);
      state = const ApprovalActionState();
      return true;
    } on BookingException catch (error) {
      state = ApprovalActionState(errorMessage: error.message);
      return false;
    } on FirebaseException catch (error) {
      state = ApprovalActionState(errorMessage: _mapFirebase(error));
      return false;
    } catch (_) {
      state = const ApprovalActionState(
        errorMessage: 'Gagal menolak Booking. Coba lagi.',
      );
      return false;
    }
  }

  Future<bool> markPickedUp(String id) async {
    state = const ApprovalActionState(isLoading: true);
    try {
      await ref.read(bookingRepositoryProvider).markPickedUp(id);
      state = const ApprovalActionState();
      return true;
    } on BookingException catch (error) {
      state = ApprovalActionState(errorMessage: error.message);
      return false;
    } on FirebaseException catch (error) {
      state = ApprovalActionState(errorMessage: _mapFirebase(error));
      return false;
    } catch (_) {
      state = const ApprovalActionState(
        errorMessage: 'Gagal menandai barang sudah diambil. Coba lagi.',
      );
      return false;
    }
  }

  Future<bool> verifyReturn(
    String id, {
    required bool withNotes,
    String? note,
    required Map<String, int> damagedByItem,
  }) async {
    state = const ApprovalActionState(isLoading: true);
    try {
      await ref
          .read(bookingRepositoryProvider)
          .verifyReturn(
            id,
            withNotes: withNotes,
            note: note,
            damagedByItem: damagedByItem,
          );
      state = const ApprovalActionState();
      return true;
    } on BookingException catch (error) {
      state = ApprovalActionState(errorMessage: error.message);
      return false;
    } on FirebaseException catch (error) {
      state = ApprovalActionState(errorMessage: _mapFirebase(error));
      return false;
    } catch (_) {
      state = const ApprovalActionState(
        errorMessage: 'Gagal menyelesaikan pengembalian. Coba lagi.',
      );
      return false;
    }
  }

  Future<bool> resolveIssue(String id) async {
    state = const ApprovalActionState(isLoading: true);
    try {
      await ref.read(bookingRepositoryProvider).resolveIssue(id);
      state = const ApprovalActionState();
      return true;
    } on BookingException catch (error) {
      state = ApprovalActionState(errorMessage: error.message);
      return false;
    } on FirebaseException catch (error) {
      state = ApprovalActionState(errorMessage: _mapFirebase(error));
      return false;
    } catch (_) {
      state = const ApprovalActionState(
        errorMessage: 'Gagal menandai tanggung jawab selesai. Coba lagi.',
      );
      return false;
    }
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = const ApprovalActionState();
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
