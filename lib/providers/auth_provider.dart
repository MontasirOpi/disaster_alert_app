import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  // Clear error message
  void _clearError() {
    _error = null;
    notifyListeners();
  }

  // Set error message
  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  // Sign in with email and password
  Future<bool> signInWithEmailAndPassword(String email, String password) async {
    try {
      _isLoading = true;
      _clearError();
      notifyListeners();

      final UserCredential userCredential =
          await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Save user login state if needed
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userId', userCredential.user!.uid);

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;

      switch (e.code) {
        case 'user-not-found':
          _setError('No user found with this email address.');
          break;
        case 'wrong-password':
          _setError('Incorrect password. Please try again.');
          break;
        case 'invalid-email':
          _setError('The email address is not valid.');
          break;
        case 'user-disabled':
          _setError('This account has been disabled.');
          break;
        case 'too-many-requests':
          _setError('Too many attempts. Please try again later.');
          break;
        default:
          _setError('An error occurred during sign in. Please try again.');
      }
      return false;
    } catch (e) {
      _isLoading = false;
      _setError('An unexpected error occurred. Please try again.');
      return false;
    }
  }

  // Sign up with email and password
  Future<bool> signUpWithEmailAndPassword(
      String email, String password, String name) async {
    try {
      _isLoading = true;
      _clearError();
      notifyListeners();

      // Create user with email and password
      final UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Save user data to Firestore
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'uid': userCredential.user!.uid,
        'email': email,
        'name': name,
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      });

      // Save user login state
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userId', userCredential.user!.uid);

      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;

      switch (e.code) {
        case 'email-already-in-use':
          _setError('This email address is already in use.');
          break;
        case 'invalid-email':
          _setError('The email address is not valid.');
          break;
        case 'operation-not-allowed':
          _setError('Email/password accounts are not enabled.');
          break;
        case 'weak-password':
          _setError('The password is too weak.');
          break;
        default:
          _setError('An error occurred during sign up. Please try again.');
      }
      return false;
    } catch (e) {
      _isLoading = false;
      _setError('An unexpected error occurred. Please try again.');
      return false;
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      _clearError();
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          _setError('No user found with this email address.');
          break;
        case 'invalid-email':
          _setError('The email address is not valid.');
          break;
        default:
          _setError('An error occurred while sending password reset email.');
      }
    } catch (e) {
      _setError('An unexpected error occurred.');
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();

      // Clear shared preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('isLoggedIn');
      await prefs.remove('userId');

      _clearError();
    } catch (e) {
      _setError('Error signing out. Please try again.');
    }
  }

  // Get current user
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }

  // Get user data from Firestore
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      _setError('Error fetching user data.');
      return null;
    }
  }

  // Update user profile
  Future<bool> updateUserProfile(
      String uid, Map<String, dynamic> updates) async {
    try {
      updates['updatedAt'] = Timestamp.now();
      await _firestore.collection('users').doc(uid).update(updates);
      return true;
    } catch (e) {
      _setError('Error updating profile.');
      return false;
    }
  }
}
