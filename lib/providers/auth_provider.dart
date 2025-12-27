import 'package:flutter/material.dart';
import '../data/local/database_helper.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  bool _isLoading = false;
  User? _currentUser;

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  User? get currentUser => _currentUser;

  final DatabaseHelper _db = DatabaseHelper.instance;

  // ===== Register =====
  Future<bool> register(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final db = await _db.database;

      // Vérifier si email existe déjà
      final existing = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
      );

      if (existing.isNotEmpty) {
        return false;
      }

      final id = await db.insert('users', {
        'email': email,
        'password': password,
      });

      if (id > 0) {
        _currentUser = User(id: id, email: email, password: password);
        _isAuthenticated = true;
        return true;
      }

      return false;
    } catch (e) {
      debugPrint('Register error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ===== Login =====
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final db = await _db.database;
      final result = await db.query(
        'users',
        where: 'email = ? AND password = ?',
        whereArgs: [email, password],
      );

      if (result.isNotEmpty) {
        _currentUser = User.fromMap(result.first);
        _isAuthenticated = true;
        return true;
      }

      _isAuthenticated = false;
      _currentUser = null;
      return false;
    } catch (e) {
      debugPrint('Login error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ===== Logout =====
  void logout() {
    _isAuthenticated = false;
    _currentUser = null;
    notifyListeners();
  }

  // Changer mdp
  Future<bool> updatePassword(String currentPassword, String newPassword) async {
    if (_currentUser == null) return false;

    // Vérifier si l'ancien mot de passe est correct
    if (_currentUser!.password != currentPassword) {
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final db = await _db.database;
      int count = await db.update(
        'users',
        {'password': newPassword},
        where: 'id = ?',
        whereArgs: [_currentUser!.id],
      );

      if (count > 0) {
        // Mettre à jour l'utilisateur en mémoire
        _currentUser = User(
          id: _currentUser!.id,
          email: _currentUser!.email,
          password: newPassword,
        );
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Update password error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
