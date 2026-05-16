import '../api/firebase_auth_api.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class UserAuthProvider with ChangeNotifier {
  late FirebaseAuthApi _authService;
  late Stream<User?> _userStream;

  UserAuthProvider() {
    _authService = FirebaseAuthApi();
    fetchCurrentUser();
  }

  Stream<User?> get userStream => _userStream;
  User? get currentUser => FirebaseAuth.instance.currentUser;

  fetchCurrentUser() {
    _userStream = _authService.getUser();
    notifyListeners();
  }

  Future<String?> signIn(String email, String password) async {
    String? error = await _authService.signIn(email, password);
    notifyListeners();
    return error;
  }

  Future<String?> signUp(
    String email,
    String password,
    String firstName,
    String lastName,
    String username,
  ) async {
    String? error = await _authService.signUp(
      email,
      password,
      firstName,
      lastName,
      username,
    );
    notifyListeners();
    return error;
  }

  Future<String?> signOut() async {
    String? error = await _authService.signOut();
    notifyListeners();
    return error;
  }

  Future<void> updateUserProfile(Map<String, dynamic> updatedData) async {
    if (currentUser != null) {
      await _authService.updateUserProfile(currentUser!.uid, updatedData);
      notifyListeners();
    }
  }
  
}
