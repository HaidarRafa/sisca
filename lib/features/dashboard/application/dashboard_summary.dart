import '../../../core/models/booking_model.dart';
import '../../../core/models/item_model.dart';

/// Ringkasan murni untuk Dashboard pengurus (F7-lite).
class DashboardSummary {
  const DashboardSummary._();

  static int pendingCount(List<BookingModel> bookings) => bookings.length;

  static int awaitingReturnCount(List<BookingModel> bookings) =>
      bookings.length;

  static int unresolvedIssueCount(List<BookingModel> bookings) =>
      bookings.length;

  static List<BookingModel> lateBookings(
    List<BookingModel> inUse, {
    required DateTime now,
  }) {
    return inUse
        .where((BookingModel booking) => booking.isLateAt(now))
        .toList(growable: false);
  }

  static int lateCount(List<BookingModel> inUse, {required DateTime now}) {
    return lateBookings(inUse, now: now).length;
  }

  static int needsActionCount({
    required int pending,
    required int awaitingReturn,
    required int late,
    required int unresolvedIssues,
  }) {
    return pending + awaitingReturn + late + unresolvedIssues;
  }

  static int totalUnits(List<ItemModel> items) {
    return items.fold(0, (int sum, ItemModel item) => sum + item.totalQty);
  }

  static int availableUnits(List<ItemModel> items) {
    return items.fold(0, (int sum, ItemModel item) => sum + item.availableNow);
  }

  static int borrowedUnits(List<ItemModel> items) {
    return items.fold(0, (int sum, ItemModel item) => sum + item.borrowedQty);
  }

  static int brokenUnits(List<ItemModel> items) {
    return items.fold(0, (int sum, ItemModel item) => sum + item.brokenQty);
  }
}
