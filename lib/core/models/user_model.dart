import 'package:cloud_firestore/cloud_firestore.dart';

/// Peran pengguna sesuai PRD §5/§8. Nilai `value` adalah kontrak Firestore.
enum UserRole {
  admin('admin'),
  member('member');

  const UserRole(this.value);

  final String value;

  static UserRole fromValue(String value) {
    return UserRole.values.firstWhere(
      (UserRole role) => role.value == value,
      orElse: () => UserRole.member,
    );
  }
}

/// Model dokumen `users/{uid}` (PRD §5).
class UserModel {
  const UserModel({
    required this.uid,
    required this.nim,
    required this.name,
    required this.role,
    required this.active,
    this.lateCount = 0,
    this.damageCount = 0,
    this.createdAt,
  });

  final String uid;
  final String nim;
  final String name;
  final UserRole role;
  final bool active;
  final int lateCount;
  final int damageCount;
  final DateTime? createdAt;

  bool get isAdmin => role == UserRole.admin;

  factory UserModel.fromMap({
    required String uid,
    required Map<String, dynamic> data,
  }) {
    final Object? createdAt = data['createdAt'];
    return UserModel(
      uid: uid,
      nim: (data['nim'] as String?) ?? '',
      name: (data['name'] as String?) ?? '',
      role: UserRole.fromValue((data['role'] as String?) ?? 'member'),
      active: (data['active'] as bool?) ?? true,
      lateCount: (data['lateCount'] as int?) ?? 0,
      damageCount: (data['damageCount'] as int?) ?? 0,
      createdAt: createdAt is Timestamp ? createdAt.toDate() : null,
    );
  }

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    return UserModel.fromMap(
      uid: doc.id,
      data: doc.data() ?? <String, dynamic>{},
    );
  }

  /// Field untuk membuat dokumen baru. `createdAt` diisi server timestamp.
  Map<String, dynamic> toCreateMap() {
    return <String, dynamic>{
      'nim': nim,
      'name': name,
      'role': role.value,
      'active': active,
      'lateCount': lateCount,
      'damageCount': damageCount,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
