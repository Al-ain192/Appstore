import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class UserProvider with ChangeNotifier {
  UserModel? _currentUser;
  List<UserModel> _allUsers = [];
  bool _isLoading = false;

  UserModel? get currentUser => _currentUser;
  List<UserModel> get allUsers => _allUsers;
  bool get isLoading => _isLoading;
  bool get isAdmin => _currentUser?.role == 'admin';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Crear nuevo usuario con datos personales
  Future<bool> createUserWithDetails({
    required String email,
    required String password,
    required String fullName,
    required int age,
    required String dni,
    required List<String> preferences,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      // Crear usuario en Firebase Auth
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCredential.user!.uid;

      // Crear documento en Firestore con datos personales
      final newUser = UserModel(
        uid: uid,
        email: email,
        fullName: fullName,
        age: age,
        dni: dni,
        preferences: preferences,
        role: 'user', // Por defecto, nuevo usuario es 'user'
        createdAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(uid).set(newUser.toMap());

      _currentUser = newUser;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      print('❌ Error al crear usuario: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Cargar datos del usuario actual
  Future<void> loadCurrentUser() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        _currentUser = UserModel.fromMap(doc.data() as Map<String, dynamic>, user.uid);
        notifyListeners();
      }
    } catch (e) {
      print('❌ Error al cargar usuario actual: $e');
    }
  }

  /// Cargar todos los usuarios (solo para admin)
  Future<void> loadAllUsers() async {
    try {
      if (!isAdmin) {
        print('⚠️ Solo administradores pueden ver todos los usuarios');
        return;
      }

      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore.collection('users').get();
      _allUsers = snapshot.docs.map((doc) {
        return UserModel.fromMap(doc.data(), doc.id);
      }).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('❌ Error al cargar usuarios: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Actualizar preferencias del usuario
  Future<void> updatePreferences(List<String> preferences) async {
    try {
      if (_currentUser == null) return;

      await _firestore.collection('users').doc(_currentUser!.uid).update({
        'preferences': preferences,
      });

      _currentUser = UserModel(
        uid: _currentUser!.uid,
        email: _currentUser!.email,
        fullName: _currentUser!.fullName,
        age: _currentUser!.age,
        dni: _currentUser!.dni,
        preferences: preferences,
        role: _currentUser!.role,
        createdAt: _currentUser!.createdAt,
      );

      notifyListeners();
    } catch (e) {
      print('❌ Error al actualizar preferencias: $e');
    }
  }

  /// Cambiar rol de usuario (solo admin)
  Future<void> changeUserRole(String userId, String newRole) async {
    try {
      if (!isAdmin) {
        print('⚠️ Solo administradores pueden cambiar roles');
        return;
      }

      await _firestore.collection('users').doc(userId).update({
        'role': newRole,
      });

      // Actualizar en la lista local
      final index = _allUsers.indexWhere((u) => u.uid == userId);
      if (index != -1) {
        _allUsers[index] = UserModel(
          uid: _allUsers[index].uid,
          email: _allUsers[index].email,
          fullName: _allUsers[index].fullName,
          age: _allUsers[index].age,
          dni: _allUsers[index].dni,
          preferences: _allUsers[index].preferences,
          role: newRole,
          createdAt: _allUsers[index].createdAt,
        );
      }

      notifyListeners();
      print('✅ Rol actualizado para usuario: $userId');
    } catch (e) {
      print('❌ Error al cambiar rol: $e');
    }
  }

  /// Eliminar usuario (solo admin)
  Future<void> deleteUser(String userId) async {
    try {
      if (!isAdmin) {
        print('⚠️ Solo administradores pueden eliminar usuarios');
        return;
      }

      await _firestore.collection('users').doc(userId).delete();
      _allUsers.removeWhere((u) => u.uid == userId);
      notifyListeners();
      print('✅ Usuario eliminado: $userId');
    } catch (e) {
      print('❌ Error al eliminar usuario: $e');
    }
  }

  /// Logout
  Future<void> logout() async {
    try {
      await _auth.signOut();
      _currentUser = null;
      _allUsers = [];
      notifyListeners();
    } catch (e) {
      print('❌ Error al cerrar sesión: $e');
    }
  }
}
