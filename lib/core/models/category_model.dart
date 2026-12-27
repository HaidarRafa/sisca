import 'package:cloud_firestore/cloud_firestore.dart';

/// Model dokumen `categories/{id}` (PRD §5).
class CategoryModel {
  const CategoryModel({required this.id, required this.name});

  final String id;
  final String name;

  factory CategoryModel.fromMap({
    required String id,
    required Map<String, dynamic> data,
  }) {
    return CategoryModel(id: id, name: (data['name'] as String?) ?? '');
  }

  factory CategoryModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return CategoryModel.fromMap(
      id: doc.id,
      data: doc.data() ?? <String, dynamic>{},
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'name': name};
  }
}
