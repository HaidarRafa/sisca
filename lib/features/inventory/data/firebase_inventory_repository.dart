import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../../core/constants/firestore_paths.dart';
import '../../../core/models/category_model.dart';
import '../../../core/models/item_model.dart';
import 'inventory_exception.dart';
import 'inventory_repository.dart';

/// Implementasi [InventoryRepository] memakai Cloud Firestore.
///
/// Semua aksi tulis dilakukan pengurus (dijaga Security Rules) dan dicatat
/// ke `activityLogs` (PRD §6).
class FirebaseInventoryRepository implements InventoryRepository {
  FirebaseInventoryRepository(this._auth, this._firestore);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _items =>
      _firestore.collection(FirestorePaths.items);

  CollectionReference<Map<String, dynamic>> get _categories =>
      _firestore.collection(FirestorePaths.categories);

  @override
  Stream<List<ItemModel>> watchItems() {
    return _items.orderBy('name').snapshots().map(
      (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
          .map(ItemModel.fromFirestore)
          .toList(growable: false),
    );
  }

  @override
  Stream<ItemModel?> watchItem(String id) {
    return _items.doc(id).snapshots().map(
      (DocumentSnapshot<Map<String, dynamic>> doc) =>
          doc.exists ? ItemModel.fromFirestore(doc) : null,
    );
  }

  @override
  Stream<List<CategoryModel>> watchCategories() {
    return _categories.orderBy('name').snapshots().map(
      (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
          .map(CategoryModel.fromFirestore)
          .toList(growable: false),
    );
  }

  @override
  Future<void> createItem(ItemModel item) async {
    await _ensureCodeUnique(item.code);
    final DocumentReference<Map<String, dynamic>> ref = _items.doc();
    await ref.set(item.toCreateMap());
    await _log(
      action: 'item_created',
      targetType: 'item',
      targetId: ref.id,
      detail: '${item.name} (${item.code})',
    );
  }

  @override
  Future<void> updateItem(ItemModel item) async {
    await _ensureCodeUnique(item.code, exceptId: item.id);
    await _items.doc(item.id).update(item.toUpdateMap());
    await _log(
      action: 'item_updated',
      targetType: 'item',
      targetId: item.id,
      detail: '${item.name} (${item.code})',
    );
  }

  @override
  Future<void> deleteItem(String id) async {
    final DocumentReference<Map<String, dynamic>> ref = _items.doc(id);
    late ItemModel item;
    await _firestore.runTransaction((Transaction transaction) async {
      final DocumentSnapshot<Map<String, dynamic>> snapshot = await transaction
          .get(ref);
      if (!snapshot.exists) {
        throw const InventoryException('Barang tidak ditemukan.');
      }
      item = ItemModel.fromFirestore(snapshot);
      if (!canDeleteItem(item)) {
        throw const InventoryException(
          'Barang masih dipinjam atau dipesan sehingga tidak bisa dihapus.',
        );
      }
      transaction.delete(ref);
    });
    await _log(
      action: 'item_deleted',
      targetType: 'item',
      targetId: id,
      detail: '${item.name} (${item.code})',
    );
  }

  @override
  Future<void> createCategory(String name) async {
    final String trimmed = name.trim();
    final DocumentReference<Map<String, dynamic>> ref = _categories.doc();
    await ref.set(CategoryModel(id: ref.id, name: trimmed).toMap());
    await _log(
      action: 'category_created',
      targetType: 'category',
      targetId: ref.id,
      detail: trimmed,
    );
  }

  @override
  Future<void> renameCategory(String id, String name) async {
    final String trimmed = name.trim();
    await _categories.doc(id).update(<String, dynamic>{'name': trimmed});
    await _log(
      action: 'category_updated',
      targetType: 'category',
      targetId: id,
      detail: trimmed,
    );
  }

  @override
  Future<void> deleteCategory(String id) async {
    final QuerySnapshot<Map<String, dynamic>> used = await _items
        .where('categoryId', isEqualTo: id)
        .limit(1)
        .get();
    if (used.docs.isNotEmpty) {
      throw const InventoryException(
        'Kategori masih dipakai barang sehingga tidak bisa dihapus.',
      );
    }
    final DocumentSnapshot<Map<String, dynamic>> doc = await _categories
        .doc(id)
        .get();
    final String name = (doc.data()?['name'] as String?) ?? '';
    await _categories.doc(id).delete();
    await _log(
      action: 'category_deleted',
      targetType: 'category',
      targetId: id,
      detail: name,
    );
  }

  Future<void> _ensureCodeUnique(String code, {String? exceptId}) async {
    final QuerySnapshot<Map<String, dynamic>> result = await _items
        .where('code', isEqualTo: code.trim())
        .get();
    final bool conflict = result.docs.any(
      (QueryDocumentSnapshot<Map<String, dynamic>> doc) => doc.id != exceptId,
    );
    if (conflict) {
      throw InventoryException('Kode barang "$code" sudah dipakai.');
    }
  }

  /// Menulis ke `activityLogs` (PRD §5/§6).
  Future<void> _log({
    required String action,
    required String targetType,
    required String targetId,
    required String detail,
  }) async {
    try {
      final User? user = _auth.currentUser;
      String actorName = 'Pengurus';
      if (user != null) {
        final DocumentSnapshot<Map<String, dynamic>> profile = await _firestore
            .collection(FirestorePaths.users)
            .doc(user.uid)
            .get();
        actorName = (profile.data()?['name'] as String?) ?? actorName;
      }
      await _firestore.collection(FirestorePaths.activityLogs).add(
        <String, dynamic>{
          'actorId': user?.uid ?? '',
          'actorName': actorName,
          'action': action,
          'targetType': targetType,
          'targetId': targetId,
          'detail': detail,
          'createdAt': FieldValue.serverTimestamp(),
        },
      );
    } catch (error) {
      debugPrint('Gagal menulis activityLogs: $error');
    }
  }
}
