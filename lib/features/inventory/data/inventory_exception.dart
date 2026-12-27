/// Kesalahan domain inventaris dengan pesan siap tampil (Bahasa Indonesia).
class InventoryException implements Exception {
  const InventoryException(this.message);

  final String message;

  @override
  String toString() => message;
}
