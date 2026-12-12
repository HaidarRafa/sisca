import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/item_model.dart';
import '../data/inventory_exception.dart';
import 'inventory_providers.dart';

/// State aksi inventaris: sedang memproses dan/atau pesan error.
class InventoryActionState {
  const InventoryActionState({this.isLoading = false, this.errorMessage});

  final bool isLoading;
  final String? errorMessage;
}

final NotifierProvider<InventoryController, InventoryActionState>
inventoryControllerProvider =
    NotifierProvider<InventoryController, InventoryActionState>(
      InventoryController.new,
    );

class InventoryController extends Notifier<InventoryActionState> {
  @override
  InventoryActionState build() => const InventoryActionState();

  Future<bool> saveItem(ItemModel item, {required bool isNew}) {
    return _run(
      () => isNew
          ? ref.read(inventoryRepositoryProvider).createItem(item)
          : ref.read(inventoryRepositoryProvider).updateItem(item),
      fallback: 'Gagal menyimpan barang. Coba lagi.',
    );
  }

  Future<bool> deleteItem(String id) {
    return _run(
      () => ref.read(inventoryRepositoryProvider).deleteItem(id),
      fallback: 'Gagal menghapus barang. Coba lagi.',
    );
  }

  Future<bool> createCategory(String name) {
    return _run(
      () => ref.read(inventoryRepositoryProvider).createCategory(name),
      fallback: 'Gagal menambah kategori. Coba lagi.',
    );
  }

  Future<bool> renameCategory(String id, String name) {
    return _run(
      () => ref.read(inventoryRepositoryProvider).renameCategory(id, name),
      fallback: 'Gagal mengubah kategori. Coba lagi.',
    );
  }

  Future<bool> deleteCategory(String id) {
    return _run(
      () => ref.read(inventoryRepositoryProvider).deleteCategory(id),
      fallback: 'Gagal menghapus kategori. Coba lagi.',
    );
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = const InventoryActionState();
    }
  }

  Future<bool> _run(
    Future<void> Function() action, {
    required String fallback,
  }) async {
    state = const InventoryActionState(isLoading: true);
    try {
      await action();
      state = const InventoryActionState();
      return true;
    } on InventoryException catch (error) {
      state = InventoryActionState(errorMessage: error.message);
      return false;
    } on FirebaseException catch (error) {
      state = InventoryActionState(errorMessage: _mapFirebase(error, fallback));
      return false;
    } catch (_) {
      state = InventoryActionState(errorMessage: fallback);
      return false;
    }
  }

  String _mapFirebase(FirebaseException error, String fallback) {
    if (error.code == 'permission-denied') {
      return 'Akses ditolak. Pastikan Security Rules sudah dipublikasikan '
          'dan akun Anda pengurus.';
    }
    return fallback;
  }
}
