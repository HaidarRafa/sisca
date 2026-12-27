import '../../../core/models/category_model.dart';
import '../../../core/models/item_model.dart';

/// Antarmuka inventaris (PRD §10 F2). Akses Firebase hanya di implementasi.
abstract class InventoryRepository {
  Stream<List<ItemModel>> watchItems();

  Stream<ItemModel?> watchItem(String id);

  Stream<List<CategoryModel>> watchCategories();

  Future<void> createItem(ItemModel item);

  Future<void> updateItem(ItemModel item);

  /// BR-14 ditegakkan di sini (Firestore Transaction).
  Future<void> deleteItem(String id);

  Future<void> createCategory(String name);

  Future<void> renameCategory(String id, String name);

  /// Ditolak bila kategori masih dipakai barang.
  Future<void> deleteCategory(String id);
}
