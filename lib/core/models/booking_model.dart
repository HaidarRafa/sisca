import 'package:cloud_firestore/cloud_firestore.dart';

/// Jenis Booking (PRD §5). Nilai `value` adalah kontrak Firestore.
enum BookingType {
  items('items'),
  sc('sc'),
  both('both');

  const BookingType(this.value);

  final String value;

  static BookingType fromValue(String? value) {
    return BookingType.values.firstWhere(
      (BookingType type) => type.value == value,
      orElse: () => BookingType.items,
    );
  }
}

/// Status Booking (PRD §7). Nilai `value` adalah kontrak Firestore.
enum BookingStatus {
  pending('pending'),
  approved('approved'),
  inUse('in_use'),
  awaitingReturn('awaiting_return'),
  completed('completed'),
  completedWithNotes('completed_with_notes'),
  rejected('rejected'),
  cancelled('cancelled');

  const BookingStatus(this.value);

  final String value;

  static BookingStatus fromValue(String? value) {
    return BookingStatus.values.firstWhere(
      (BookingStatus status) => status.value == value,
      orElse: () => BookingStatus.pending,
    );
  }
}

/// Satu baris barang di dalam Booking (PRD §5).
class BookingItem {
  const BookingItem({
    required this.itemId,
    required this.name,
    required this.qty,
  });

  final String itemId;
  final String name;
  final int qty;

  factory BookingItem.fromMap(Map<String, dynamic> data) {
    return BookingItem(
      itemId: (data['itemId'] as String?) ?? '',
      name: (data['name'] as String?) ?? '',
      qty: (data['qty'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'itemId': itemId, 'name': name, 'qty': qty};
  }

  BookingItem copyWith({String? itemId, String? name, int? qty}) {
    return BookingItem(
      itemId: itemId ?? this.itemId,
      name: name ?? this.name,
      qty: qty ?? this.qty,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BookingItem &&
        other.itemId == itemId &&
        other.name == name &&
        other.qty == qty;
  }

  @override
  int get hashCode => Object.hash(itemId, name, qty);
}

/// Model dokumen `bookings/{id}` (PRD §5).
class BookingModel {
  const BookingModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.nim,
    required this.type,
    required this.items,
    this.scStart,
    this.scEnd,
    required this.borrowDate,
    required this.returnDate,
    required this.purpose,
    required this.status,
    this.rejectReason,
    this.cancelReason,
    this.approvedBy,
    this.pickedUpAt,
    this.returnedAt,
    this.verifiedBy,
    this.verifierNote,
    this.hasIssue = false,
    this.issueResolved = false,
    this.issueResolvedAt,
    this.issueResolvedBy,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String userId;
  final String userName;
  final String nim;
  final BookingType type;
  final List<BookingItem> items;
  final DateTime? scStart;
  final DateTime? scEnd;
  final DateTime borrowDate;
  final DateTime returnDate;
  final String purpose;
  final BookingStatus status;
  final String? rejectReason;
  final String? cancelReason;
  final String? approvedBy;
  final DateTime? pickedUpAt;
  final DateTime? returnedAt;
  final String? verifiedBy;
  final String? verifierNote;
  final bool hasIssue;
  final bool issueResolved;
  final DateTime? issueResolvedAt;
  final String? issueResolvedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  int get totalQty =>
      items.fold(0, (int sum, BookingItem line) => sum + line.qty);

  /// BR-12: terlambat adalah tampilan turunan (`in_use` dan tanggal kembali
  /// sudah lewat), bukan status tersimpan.
  bool isLateAt(DateTime now) {
    if (status != BookingStatus.inUse) {
      return false;
    }
    final DateTime due = _dateOnly(returnDate);
    return _dateOnly(now).isAfter(due);
  }

  factory BookingModel.fromMap({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return BookingModel(
      id: id,
      userId: (data['userId'] as String?) ?? '',
      userName: (data['userName'] as String?) ?? '',
      nim: (data['nim'] as String?) ?? '',
      type: BookingType.fromValue(data['type'] as String?),
      items: _itemsFrom(data['items']),
      scStart: _toDate(data['scStart']),
      scEnd: _toDate(data['scEnd']),
      borrowDate: _toDate(data['borrowDate']) ?? DateTime(1970),
      returnDate: _toDate(data['returnDate']) ?? DateTime(1970),
      purpose: (data['purpose'] as String?) ?? '',
      status: BookingStatus.fromValue(data['status'] as String?),
      rejectReason: data['rejectReason'] as String?,
      cancelReason: data['cancelReason'] as String?,
      approvedBy: data['approvedBy'] as String?,
      pickedUpAt: _toDate(data['pickedUpAt']),
      returnedAt: _toDate(data['returnedAt']),
      verifiedBy: data['verifiedBy'] as String?,
      verifierNote: data['verifierNote'] as String?,
      hasIssue: (data['hasIssue'] as bool?) ?? false,
      issueResolved: (data['issueResolved'] as bool?) ?? false,
      issueResolvedAt: _toDate(data['issueResolvedAt']),
      issueResolvedBy: data['issueResolvedBy'] as String?,
      createdAt: _toDate(data['createdAt']),
      updatedAt: _toDate(data['updatedAt']),
    );
  }

  factory BookingModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return BookingModel.fromMap(
      id: doc.id,
      data: doc.data() ?? <String, dynamic>{},
    );
  }

  /// Field untuk membuat dokumen baru; status selalu `pending` dan stok tidak
  /// diubah (BR-5). Timestamp diisi server.
  Map<String, dynamic> toCreateMap() {
    return <String, dynamic>{
      'userId': userId,
      'userName': userName,
      'nim': nim,
      'type': type.value,
      'items': items.map((BookingItem line) => line.toMap()).toList(),
      'scStart': scStart == null ? null : Timestamp.fromDate(scStart!),
      'scEnd': scEnd == null ? null : Timestamp.fromDate(scEnd!),
      'borrowDate': Timestamp.fromDate(borrowDate),
      'returnDate': Timestamp.fromDate(returnDate),
      'purpose': purpose.trim(),
      'status': BookingStatus.pending.value,
      'rejectReason': null,
      'cancelReason': null,
      'approvedBy': null,
      'pickedUpAt': null,
      'returnedAt': null,
      'verifiedBy': null,
      'verifierNote': null,
      'hasIssue': false,
      'issueResolved': false,
      'issueResolvedAt': null,
      'issueResolvedBy': null,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}

DateTime? _toDate(Object? value) {
  return value is Timestamp ? value.toDate() : null;
}

List<BookingItem> _itemsFrom(Object? raw) {
  if (raw is! List) {
    return const <BookingItem>[];
  }
  final List<BookingItem> result = <BookingItem>[];
  for (final Object? entry in raw) {
    if (entry is Map) {
      result.add(BookingItem.fromMap(Map<String, dynamic>.from(entry)));
    }
  }
  return List<BookingItem>.unmodifiable(result);
}

DateTime _dateOnly(DateTime value) {
  final DateTime local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}
