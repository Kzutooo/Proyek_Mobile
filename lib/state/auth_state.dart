import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AppUser {
  final String uid;
  final String email;
  final String displayName;
  final bool isDemo;

  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    this.isDemo = false,
  });
}

class AuthState extends ChangeNotifier {
  final FirebaseAuth? _firebaseAuth;
  StreamSubscription<User?>? _authSub;

  AppUser? _user;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;

  AuthState({
    FirebaseAuth? firebaseAuth,
    bool firebaseEnabled = true,
    AppUser? initialUser,
  }) : _firebaseAuth =
           firebaseEnabled ? (firebaseAuth ?? FirebaseAuth.instance) : null {
    if (initialUser != null) {
      _user = initialUser;
      _isInitialized = true;
      return;
    }

    if (_firebaseAuth != null) {
      _authSub = _firebaseAuth.authStateChanges().listen((firebaseUser) {
        if (firebaseUser == null) {
          _user = null;
        } else {
          _user = AppUser(
            uid: firebaseUser.uid,
            email: firebaseUser.email ?? '-',
            displayName: firebaseUser.displayName ??
                (firebaseUser.email?.split('@').first ?? 'Mahasiswa'),
          );
        }
        _isInitialized = true;
        notifyListeners();
      });
    } else {
      _isInitialized = true;
    }
  }

  AppUser? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isFirebaseMode => _firebaseAuth != null;
  String? get errorMessage => _errorMessage;

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final cleanEmail = email.trim();
      if (_firebaseAuth != null) {
        await _firebaseAuth.signInWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
      } else {
        // Mode demo lokal ketika Firebase belum dikonfigurasi.
        await Future<void>.delayed(const Duration(milliseconds: 250));
        _user = AppUser(
          uid: 'demo_${cleanEmail.hashCode.abs()}',
          email: cleanEmail,
          displayName: cleanEmail.split('@').first,
          isDemo: true,
        );
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Gagal masuk: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String name,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final cleanEmail = email.trim();
      final cleanName = name.trim();
      if (_firebaseAuth != null) {
        final cred = await _firebaseAuth.createUserWithEmailAndPassword(
          email: cleanEmail,
          password: password,
        );
        if (cleanName.isNotEmpty) {
          await cred.user?.updateDisplayName(cleanName);
        }
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 250));
        _user = AppUser(
          uid: 'demo_${cleanEmail.hashCode.abs()}',
          email: cleanEmail,
          displayName:
              cleanName.isNotEmpty ? cleanName : cleanEmail.split('@').first,
          isDemo: true,
        );
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e.code);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Gagal mendaftar: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    if (_firebaseAuth != null) {
      await _firebaseAuth.signOut();
    }
    _user = null;
    notifyListeners();
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'Email atau kata sandi tidak sesuai.';
      case 'wrong-password':
        return 'Kata sandi salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan masuk.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      default:
        return 'Autentikasi gagal ($code).';
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
