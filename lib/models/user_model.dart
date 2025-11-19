import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String fullName;
  final int age;
  final String dni;
  final List<String> preferences; // Categorías de interés: 'Casual', 'Deportiva', 'Formal', etc.
  final String role; // 'user' o 'admin'
  final DateTime createdAt;

  UserModel({
    required this.uid,
    required this.email,
    required this.fullName,
    required this.age,
    required this.dni,
    required this.preferences,
    required this.role,
    required this.createdAt,
  });

  // Convertir a Map para Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'fullName': fullName,
      'age': age,
      'dni': dni,
      'preferences': preferences,
      'role': role,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Crear desde documento Firestore
  factory UserModel.fromMap(Map<String, dynamic> data, String uid) {
    return UserModel(
      uid: uid,
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? '',
      age: data['age'] ?? 0,
      dni: data['dni'] ?? '',
      preferences: List<String>.from(data['preferences'] ?? []),
      role: data['role'] ?? 'user',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
