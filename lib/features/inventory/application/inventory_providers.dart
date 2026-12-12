import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/category_model.dart';
import '../../../core/models/item_model.dart';
import '../data/firebase_inventory_repository.dart';
import '../data/inventory_repository.dart';

final Provider<InventoryRepository> inventoryRepositoryProvider =
    Provider<InventoryRepository>((Ref ref) {
      return FirebaseInventoryRepository(
        FirebaseAuth.instance,
        FirebaseFirestore.instance,
      );
    });

final StreamProvider<List<ItemModel>> itemsProvider =
    StreamProvider<List<ItemModel>>((Ref ref) {
      return ref.watch(inventoryRepositoryProvider).watchItems();
    });

final StreamProvider<List<CategoryModel>> categoriesProvider =
    StreamProvider<List<CategoryModel>>((Ref ref) {
      return ref.watch(inventoryRepositoryProvider).watchCategories();
    });

final itemProvider = StreamProvider.family<ItemModel?, String>((
  Ref ref,
  String id,
) {
  return ref.watch(inventoryRepositoryProvider).watchItem(id);
});
