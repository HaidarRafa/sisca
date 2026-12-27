/// Nama rute aplikasi (PRD Â§9).
///
/// Konstanta disiapkan sejak awal; rute yang belum dibangun akan ditambahkan
/// pada fase fiturnya masing-masing.
class AppRoutes {
  const AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';

  static const String home = '/home';
  static const String dashboard = '/dashboard';

  static const String inventory = '/inventory';
  static const String inventoryManage = '/inventory/manage';
  static const String inventoryDetail = '/inventory/:id';

  /// Path detail untuk id tertentu (rute `inventoryDetail`).
  static String inventoryDetailPath(String id) => '/inventory/$id';

  /// Path kelola barang: tanpa `id` untuk tambah, dengan `id` untuk ubah.
  static String inventoryManagePath({String? id}) =>
      id == null ? inventoryManage : '$inventoryManage?id=$id';

  static const String bookingNew = '/booking/new';
  static const String bookings = '/bookings';
  static const String bookingDetail = '/bookings/:id';
  static const String bookingVerify = '/bookings/:id/verify';
  static const String approvals = '/approvals';

  static String approvalsTab(String tab) => '$approvals?tab=$tab';

  /// Path detail Booking untuk id tertentu (rute `bookingDetail`).
  static String bookingDetailPath(String id) => '/bookings/$id';

  /// Path verifikasi pengembalian untuk id tertentu (rute `bookingVerify`).
  static String bookingVerifyPath(String id) => '/bookings/$id/verify';

  static const String history = '/history';
  static const String profile = '/profile';
}
