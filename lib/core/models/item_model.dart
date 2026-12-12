import 'package:cloud_firestore/cloud_firestore.dart';

/// Kondisi barang (PRD §5). Nilai `value` adalah kontrak Firestore.
enum ItemCondition {
  good('good'),
  needsRepair('needs_repair'),
  broken('broken');

  const ItemCondition(this.value);

  final String value;

  static ItemCondition fromValue(String? value) {
    return ItemCondition.values.firstWhere(
      (ItemCondition condition) => condition.value == value,
      orElse: () => ItemCondition.good,
    );
  }
}

/// Model dokumen `items/{id}` (PRD §5).
///
/// Stok dihitung, tidak disimpan (PRD §5):
/// - `availableNow = totalQty - borrowedQty - brokenQty`
/// - `availableToBook = availableNow - reservedQty`
class ItemModel {
  const ItemModel({
    required this.id,
    required this.name,
    required this.code,
    this.categoryId,
    this.photoUrl,
    this.location = '',
    required this.totalQty,
    this.borrowedQty = 0,
    this.reservedQty = 0,
    this.brokenQty = 0,
    this.condition = ItemCondition.good,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final String code;
  final String? categoryId;
  final String? photoUrl;
  final String location;
  final int totalQty;
  final int borrowedQty;
  final int reservedQty;
  final int brokenQty;
  final ItemCondition condition;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Fisik ada di SC.
  int get availableNow => totalQty - borrowedQty - brokenQty;

  /// Masih bisa dipesan.
  int get availableToBook => availableNow - reservedQty;

  factory ItemModel.fromMap({
    required String id,
    required Map<String, dynamic> data,
  }) {
    final Object? createdAt = data['createdAt'];
    final Object? updatedAt = data['updatedAt'];
    return ItemModel(
      id: id,
      name: (data['name'] as String?) ?? '',
      code: (data['code'] as String?) ?? '',
      categoryId: data['categoryId'] as String?,
      photoUrl: data['photoUrl'] as String?,
      location: (data['location'] as String?) ?? '',
      totalQty: (data['totalQty'] as num?)?.toInt() ?? 0,
      borrowedQty: (data['borrowedQty'] as num?)?.toInt() ?? 0,
      reservedQty: (data['reservedQty'] as num?)?.toInt() ?? 0,
      brokenQty: (data['brokenQty'] as num?)?.toInt() ?? 0,
      condition: ItemCondition.fromValue(data['condition'] as String?),
      createdAt: createdAt is Timestamp ? createdAt.toDate() : null,
      updatedAt: updatedAt is Timestamp ? updatedAt.toDate() : null,
    );
  }

  factory ItemModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return ItemModel.fromMap(
      id: doc.id,
      data: doc.data() ?? <String, dynamic>{},
    );
  }

  /// Field untuk membuat dokumen baru (createdAt & updatedAt server timestamp).
  Map<String, dynamic> toCreateMap() {
    return <String, dynamic>{
      'name': name,
      'code': code,
      'categoryId': categoryId,
      'photoUrl': photoUrl,
      'location': location,
      'totalQty': totalQty,
      'borrowedQty': borrowedQty,
      'reservedQty': reservedQty,
      'brokenQty': brokenQty,
      'condition': condition.value,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Field yang boleh diubah pengurus; `createdAt` tidak ditimpa.
  Map<String, dynamic> toUpdateMap() {
    return <String, dynamic>{
      'name': name,
      'code': code,
      'categoryId': categoryId,
      'photoUrl': photoUrl,
      'location': location,
      'totalQty': totalQty,
      'borrowedQty': borrowedQty,
      'reservedQty': reservedQty,
      'brokenQty': brokenQty,
      'condition': condition.value,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}

/// BR-14: barang yang masih dipinjam/dipesan tidak boleh dihapus.
bool canDeleteItem(ItemModel item) {
  return item.borrowedQty == 0 && item.reservedQty == 0;
}

/// Validasi kuantitas barang (cegah stok fisik negatif).
///
/// Total harus menutup barang yang sedang dipinjam dan yang rusak.
bool isValidItemQuantity({
  required int total,
  required int borrowed,
  required int broken,
}) {
  if (total < 0 || borrowed < 0 || broken < 0) {
    return false;
  }
  return total >= borrowed + broken;
}
