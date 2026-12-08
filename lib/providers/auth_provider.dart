import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service = AuthService();

  bool _loading = false;
  String? _error;
  UserModel? _userData;

  bool get loading => _loading;
  String? get error => _error;
  UserModel? get userData => _userData;
  Stream<User?> get authState => _service.authState;

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    try {
      await _service.login(email, password);
      await loadUserData();
      _error = null;
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _pesanError(e.code);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register(String nama, String email, String password) async {
    _setLoading(true);
    try {
      await _service.register(nama, email, password);
      await loadUserData();
      _error = null;
      return true;
    } on FirebaseAuthException catch (e) {
      _error = _pesanError(e.code);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadUserData() async {
    final user = _service.currentUser;
    if (user != null) {
      _userData = await _service.getUserData(user.uid);
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _service.logout();
    _userData = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }

  String _pesanError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Email sudah terdaftar.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Password minimal 6 karakter.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      default:
        return 'Terjadi kesalahan. Coba lagi.';
    }
  }
}