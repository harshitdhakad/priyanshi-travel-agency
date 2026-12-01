import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';

class AuthService extends ChangeNotifier {
  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  FirebaseService? _firebaseService;

  void setFirebaseService(FirebaseService firebaseService) {
    _firebaseService = firebaseService;
  }

  // Save session to SharedPreferences (NO password - security fix)
  Future<void> _saveSession() async {
    if (_currentUser == null) return;
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'id': _currentUser!.id,
      'username': _currentUser!.username,
      // SECURITY FIX: Password NEVER stored locally
      'role': _currentUser!.role.name,
      'name': _currentUser!.name,
      'phone': _currentUser!.phone,
      'email': _currentUser!.email,
      'address': _currentUser!.address,
      'licenseNumber': _currentUser!.licenseNumber,
      'vehicleAssigned': _currentUser!.vehicleAssigned,
      'salary': _currentUser!.salary,
    };
    await prefs.setString('saved_session', jsonEncode(data));
  }

  // Clear saved session
  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('saved_session');
  }

  // Restore session from SharedPreferences (NO password - security fix)
  Future<bool> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('saved_session');
    if (raw == null) return false;
    try {
      final data = Map<String, dynamic>.from(jsonDecode(raw));
      _currentUser = AppUser(
        id: data['id'] ?? '',
        username: data['username'] ?? '',
        role: UserRole.values.firstWhere((r) => r.name == data['role']),
        name: data['name'] ?? '',
        phone: data['phone'],
        email: data['email'],
        address: data['address'],
        licenseNumber: data['licenseNumber'],
        vehicleAssigned: data['vehicleAssigned'],
        salary: data['salary'] != null
            ? (data['salary'] as num).toDouble()
            : null,
        joiningDate: data['joiningDate'] != null
            ? DateTime.parse(data['joiningDate'] as String)
            : null,
      );
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  // Login with Firebase Auth
  Future<String?> login(String email, String password, UserRole selectedRole) async {
    if (_firebaseService == null) {
      return 'Firebase service not initialized';
    }
    try {
      final userCredential = await _firebaseService!.signIn(email, password, selectedRole);

      if (userCredential?.user != null) {
        // Get user profile from Firestore
        final userDoc = await _firebaseService!.firestore
            .collection('profiles')
            .doc(userCredential!.user!.uid)
            .get();

        final profile = userDoc.data();
        if (profile != null) {
          _currentUser = AppUser(
            id: userCredential.user!.uid,
            username: profile['username'] ?? email.split('@').first,
            role: UserRole.values.firstWhere(
              (r) => r.name == profile['role'],
              orElse: () => UserRole.driver,
            ),
            name: profile['name'] ?? '',
            phone: profile['phone'],
            email: profile['email'],
            address: profile['address'],
            licenseNumber: profile['licenseNumber'],
            vehicleAssigned: profile['vehicleAssigned'],
            salary: profile['salary'] != null
                ? (profile['salary'] as num).toDouble()
                : null,
            joiningDate: profile['joiningDate'] != null
                ? DateTime.parse((profile['joiningDate'] as dynamic).toDate().toIso8601String().split('T')[0])
                : null,
          );
        }
      }

      _saveSession();
      notifyListeners();
      return null; // no error
    } catch (e) {
      return e.toString();
    }
  }

  // Login from Firebase profile data
  void loginFromProfile(UserModel profile, UserRole role) {
    _currentUser = AppUser(
      id: profile.id,
      username: profile.username,
      role: role,
      name: profile.name,
      phone: profile.phone,
      email: profile.email,
      address: profile.address,
      licenseNumber: profile.licenseNumber,
      vehicleAssigned: profile.vehicleAssigned,
      salary: profile.salary,
      joiningDate: profile.joiningDate,
    );
    _saveSession();
    notifyListeners();
  }

  // Register new user with Firebase
  Future<String?> register({
    required String email,
    required String password,
    required UserRole role,
    required String name,
    String? phone,
    String? address,
    String? licenseNumber,
    String? vehicleAssigned,
    double? salary,
  }) async {
    if (_firebaseService == null) {
      return 'Firebase service not initialized';
    }
    try {
      final userCredential = await _firebaseService!.register(email, password, role, {
        'name': name,
        'phone': phone,
        'address': address,
        'licenseNumber': licenseNumber,
        'vehicleAssigned': vehicleAssigned,
        'salary': salary,
      });

      if (userCredential?.user != null) {
        _currentUser = AppUser(
          id: userCredential!.user!.uid,
          username: email.split('@').first,
          role: role,
          name: name,
          phone: phone,
          email: email,
          address: address,
          licenseNumber: licenseNumber,
          vehicleAssigned: vehicleAssigned,
          salary: salary,
          joiningDate: DateTime.now(),
        );
        _saveSession();
        notifyListeners();
      }
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // Add driver via Firebase
  Future<String?> addDriver({
    required String email,
    required String password,
    required String name,
    String? phone,
    String? address,
    String? licenseNumber,
    double? salary,
  }) async {
    return register(
      email: email,
      password: password,
      role: UserRole.driver,
      name: name,
      phone: phone,
      address: address,
      licenseNumber: licenseNumber,
      salary: salary,
    );
  }

  // Add staff via Firebase
  Future<String?> addStaff({
    required String email,
    required String password,
    required String name,
    String? phone,
    String? address,
    double? salary,
  }) async {
    return register(
      email: email,
      password: password,
      role: UserRole.staff,
      name: name,
      phone: phone,
      address: address,
      salary: salary,
    );
  }

  void logout() {
    _currentUser = null;
    clearSession();
    _firebaseService?.signOut();
    notifyListeners();
  }
}