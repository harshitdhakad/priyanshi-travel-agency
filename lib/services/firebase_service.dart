import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/user_model.dart';
import '../models/vehicle_model.dart';
import '../models/booking_model.dart';
import '../models/logbook_model.dart';

class FirebaseService with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  FirebaseFirestore get firestore => _firestore;

  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => _auth.currentUser != null;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Initialize Firebase
  static Future<FirebaseService> initialize() async {
    final service = FirebaseService();
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: dotenv.env['FIREBASE_API_KEY']!,
        authDomain: dotenv.env['FIREBASE_AUTH_DOMAIN']!,
        projectId: dotenv.env['FIREBASE_PROJECT_ID']!,
        storageBucket: dotenv.env['FIREBASE_STORAGE_BUCKET']!,
        messagingSenderId: dotenv.env['FIREBASE_MESSAGING_SENDER_ID']!,
        appId: dotenv.env['FIREBASE_APP_ID']!,
        measurementId: dotenv.env['FIREBASE_MEASUREMENT_ID'],
      ),
    );
    return service;
  }

  // ── AUTHENTICATION ──

  Future<UserCredential?> signIn(
    String email,
    String password,
    UserRole role,
  ) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        final userDoc = await _firestore.collection('profiles').doc(userCredential.user!.uid).get();
        final data = userDoc.data();
        if (data != null) {
          final userRole = UserRole.values.firstWhere(
            (r) => r.name == data['role'],
            orElse: () => UserRole.driver,
          );
          if (userRole != role) {
            await _auth.signOut();
            throw Exception('User does not have the selected role. Contact administrator.');
          }
        }
      }
      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  Future<UserCredential?> register({
    required String email,
    required String password,
    required UserRole role,
    String? name,
    String? phone,
    String? address,
    String? username,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        await _firestore.collection('profiles').doc(userCredential.user!.uid).set({
          'id': userCredential.user!.uid,
          'username': username ?? email.split('@').first,
          'email': email,
          'role': role.name,
          'name': name ?? '',
          'phone': phone,
          'address': address,
          'licenseNumber': null,
          'vehicleAssigned': null,
          'salary': null,
          'joiningDate': DateTime.now().toIso8601String().split('T')[0],
          'createdAt': FieldValue.serverTimestamp(),
          'isActive': true,
          // SECURITY FIX: Password is handled by Firebase Auth, DO NOT store locally
          // Firebase automatically hashes and secures passwords
        });
      }
      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<UserModel?> login(String username, String password, String role) async {
    try {
      final profiles = await _firestore
          .collection('profiles')
          .where('username', isEqualTo: username)
          .where('role', isEqualTo: role)
          .limit(1)
          .get();

      if (profiles.docs.isEmpty) return null;

      final profileData = profiles.docs.first.data();
      final email = profileData['email'];

      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        return UserModel.fromMap(profileData);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ── PROFILES ──

  Future<UserModel> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('No user logged in');

    final doc = await _firestore.collection('profiles').doc(user.uid).get();
    return UserModel.fromMap(doc.data()!);
  }

  Future<List<UserModel>> getUsersByRole(UserRole role) async {
    final query = _firestore
        .collection('profiles')
        .where('role', isEqualTo: role.name)
        .where('isActive', isEqualTo: true);

    final snapshot = await query.get();
    return snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList();
  }

  Future<void> createUser(UserModel user, String password) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: user.email ?? '',
        password: password,
      );

      await _firestore.collection('profiles').doc(userCredential.user!.uid).set({
        'id': userCredential.user!.uid,
        'username': user.username,
        'role': user.role.name,
        'name': user.name,
        'phone': user.phone,
        'email': user.email,
        'address': user.address,
        'licenseNumber': user.licenseNumber,
        'vehicleAssigned': user.vehicleAssigned,
        'salary': user.salary,
        'joiningDate': DateTime.now().toIso8601String().split('T')[0],
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
        // SECURITY FIX: Password is handled by Firebase Auth, DO NOT store locally
        // Firebase automatically hashes and secures passwords
      });
    } catch (e) {
      rethrow;
    }
  }

  // SECURITY FIX: No password hashing needed - Firebase Auth handles this
  // Passwords are NEVER stored in Firestore

  Future<List<Map<String, dynamic>>> getProfiles(String role) async {
    final query = _firestore
        .collection('profiles')
        .where('role', isEqualTo: role)
        .where('isActive', isEqualTo: true);

    final snapshot = await query.get();
    return snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList();
  }

  Stream<List<Map<String, dynamic>>> profilesStream(String role) {
    return _firestore
        .collection('profiles')
        .where('role', isEqualTo: role)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList());
  }

  Future<void> updateProfile(String id, Map<String, dynamic> updates) async {
    await _firestore.collection('profiles').doc(id).update(updates);
  }

  Future<void> addDriver(Map<String, dynamic> data) async {
    if (data['password'] == null || data['password'].isEmpty) {
      throw ArgumentError('Password is required for driver creation');
    }
    final userCredential = await _auth.createUserWithEmailAndPassword(
      email: data['email'] ?? '',
      password: data['password'],
    );

    await _firestore.collection('profiles').doc(userCredential.user!.uid).set({
      'id': userCredential.user!.uid,
      'username': data['username'] ?? data['email']?.split('@').first,
      'role': 'driver',
      'name': data['name'] ?? '',
      'phone': data['phone'],
      'email': data['email'],
      'address': data['address'],
      'licenseNumber': data['licenseNumber'],
      'vehicleAssigned': data['vehicleAssigned'],
      'salary': data['salary'] ?? 0,
      'joiningDate': data['joiningDate'] ?? DateTime.now().toIso8601String().split('T')[0],
      'createdAt': FieldValue.serverTimestamp(),
      'isActive': true,
    });
  }

  Future<void> addStaff(Map<String, dynamic> data) async {
    if (data['password'] == null || data['password'].isEmpty) {
      throw ArgumentError('Password is required for staff creation');
    }
    final userCredential = await _auth.createUserWithEmailAndPassword(
      email: data['email'] ?? '',
      password: data['password'],
    );

    await _firestore.collection('profiles').doc(userCredential.user!.uid).set({
      'id': userCredential.user!.uid,
      'username': data['username'] ?? data['email']?.split('@').first,
      'role': 'staff',
      'name': data['name'] ?? '',
      'phone': data['phone'],
      'email': data['email'],
      'address': data['address'],
      'salary': data['salary'] ?? 0,
      'joiningDate': data['joiningDate'] ?? DateTime.now().toIso8601String().split('T')[0],
      'createdAt': FieldValue.serverTimestamp(),
      'isActive': true,
    });
  }

  Future<void> deleteProfile(String id) async {
    await _firestore.collection('profiles').doc(id).update({'isActive': false});
  }

  // ── VEHICLES ──

  Future<List<VehicleModel>> getVehicles({String? driverId, String? status}) async {
    Query query = _firestore.collection('vehicles');
    if (driverId != null) query = query.where('assignedDriverId', isEqualTo: driverId);
    if (status != null) query = query.where('status', isEqualTo: status);

    final snapshot = await query.orderBy('createdAt', descending: true).get();
    return snapshot.docs.map((doc) => VehicleModel.fromMap(doc.data() as Map<String, dynamic>)).toList();
  }

  Future<List<Map<String, dynamic>>> getVehiclesRaw({String? driverId, String? status}) async {
    Query query = _firestore.collection('vehicles');
    if (driverId != null) query = query.where('assignedDriverId', isEqualTo: driverId);
    if (status != null) query = query.where('status', isEqualTo: status);

    final snapshot = await query.orderBy('createdAt', descending: true).get();
    return snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList();
  }

  Future<void> addVehicle(Map<String, dynamic> data) async {
    await _firestore.collection('vehicles').add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateVehicle(String id, Map<String, dynamic> updates) async {
    await _firestore.collection('vehicles').doc(id).update(updates);
  }

  Future<void> deleteVehicle(String id) async {
    await _firestore.collection('vehicles').doc(id).delete();
  }

  // ── BOOKINGS (Customer bookings) ──

  Future<List<BookingModel>> getBookings({String? status}) async {
    Query query = _firestore.collection('bookings');
    if (status != null) query = query.where('status', isEqualTo: status);

    final snapshot = await query.orderBy('createdAt', descending: true).get();
    return snapshot.docs.map((doc) => BookingModel.fromMap(doc.data() as Map<String, dynamic>)).toList();
  }

  Future<BookingModel?> createBooking({
    required String customerName,
    String? customerPhone,
    String? pickupLocation,
    String? dropLocation,
    String? vehicleId,
    String? driverId,
    double? amount,
  }) async {
    final doc = await _firestore.collection('bookings').add({
      'customerName': customerName,
      'customerPhone': customerPhone,
      'pickupLocation': pickupLocation,
      'dropLocation': dropLocation,
      'vehicleId': vehicleId,
      'driverId': driverId,
      'amount': amount ?? 0,
      'status': 'confirmed',
      'bookingDate': DateTime.now().toIso8601String().split('T')[0],
      'createdAt': FieldValue.serverTimestamp(),
    });
    final data = (await doc.get()).data();
    return data != null ? BookingModel.fromMap({'id': doc.id, ...data}) : null;
  }

  // ── LOGBOOKS ──

  Future<List<Map<String, dynamic>>> getLogbooks({String? driverId}) async {
    Query query = _firestore.collection('fleet_logbooks');
    if (driverId != null) query = query.where('driverId', isEqualTo: driverId);
    final snapshot = await query.orderBy('logDate', descending: true).get();
    return snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList();
  }

  Future<void> addLogbook(Map<String, dynamic> data) async {
    await _firestore.collection('fleet_logbooks').add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateLogbook(String id, Map<String, dynamic> updates) async {
    await _firestore.collection('fleet_logbooks').doc(id).update(updates);
  }

  Future<void> deleteLogbook(String id) async {
    await _firestore.collection('fleet_logbooks').doc(id).delete();
  }

  Stream<List<Map<String, dynamic>>> logbooksStream() {
    return _firestore
        .collection('fleet_logbooks')
        .orderBy('logDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList());
  }

  // ── SALARIES ──

  Future<void> recordSalary({
    required String driverId,
    required String month,
    required double baseSalary,
    double bonus = 0,
    double deduction = 0,
    double? total,
  }) async {
    await _firestore.collection('salary_records').add({
      'driverId': driverId,
      'month': month,
      'baseSalary': baseSalary,
      'bonus': bonus,
      'deduction': deduction,
      'total': total ?? (baseSalary + bonus - deduction),
      'isPaid': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> markSalaryPaid(String id) async {
    await _firestore.collection('salary_records').doc(id).update({'isPaid': true});
  }

  Stream<List<Map<String, dynamic>>> salariesStream({required String month}) {
    return _firestore
        .collection('salary_records')
        .where('month', isEqualTo: month)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList());
  }

  Stream<List<Map<String, dynamic>>> salaryAdvancesStream() {
    return _firestore
        .collection('salary_advances')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList());
  }

  Future<void> addSalaryAdvance(Map<String, dynamic> data) async {
    await _firestore.collection('salary_advances').add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteSalaryAdvance(String id) async {
    await _firestore.collection('salary_advances').doc(id).delete();
  }

  // ── GOVERNMENT OFFICES ──

  Future<List<Map<String, dynamic>>> getGovtOffices() async {
    final snapshot = await _firestore.collection('govt_offices').orderBy('createdAt', descending: true).get();
    return snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList();
  }

  Stream<List<Map<String, dynamic>>> govtOfficesStream() {
    return _firestore.collection('govt_offices').orderBy('createdAt', descending: true).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList(),
    );
  }

  Future<void> addGovtOffice(Map<String, dynamic> data) async {
    await _firestore.collection('govt_offices').add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateGovtOffice(String id, Map<String, dynamic> updates) async {
    await _firestore.collection('govt_offices').doc(id).update(updates);
  }

  Future<void> deleteGovtOffice(String id) async {
    await _firestore.collection('govt_offices').doc(id).delete();
  }

  // ── OFFICE VEHICLE ASSIGNMENTS ──

  Future<List<Map<String, dynamic>>> getOfficeVehicleAssignments() async {
    final snapshot = await _firestore
        .collection('office_vehicle_assignments')
        .where('is_active', isEqualTo: true)
        .get();
    return snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList();
  }

  Stream<List<Map<String, dynamic>>> officeVehicleAssignmentsStream() {
    return _firestore.collection('office_vehicle_assignments').where('is_active', isEqualTo: true).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList(),
    );
  }

  Future<void> addOfficeVehicleAssignment({
    required String officeId,
    required String vehicleId,
    String? driverId,
  }) async {
    await _firestore.collection('office_vehicle_assignments').add({
      'office_id': officeId,
      'vehicle_id': vehicleId,
      'driver_id': driverId,
      'is_active': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteOfficeVehicleAssignment(String id) async {
    await _firestore.collection('office_vehicle_assignments').doc(id).update({'is_active': false});
  }

  // ── OFFICE PAYMENTS ──

  Stream<List<Map<String, dynamic>>> officePaymentsStream() {
    return _firestore.collection('office_payments').snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList(),
    );
  }

  Future<void> markOfficePayment({
    required String officeId,
    required String month,
    required bool isPaid,
    required double amount,
  }) async {
    final query = await _firestore
        .collection('office_payments')
        .where('office_id', isEqualTo: officeId)
        .where('month', isEqualTo: month)
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      await query.docs.first.reference.update({
        'is_paid': isPaid,
        'amount': amount,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await _firestore.collection('office_payments').add({
        'office_id': officeId,
        'month': month,
        'is_paid': isPaid,
        'amount': amount,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // ── BOOKING TRIPS (Director bookings) ──

  Stream<List<Map<String, dynamic>>> bookingTripsStream() {
    return _firestore.collection('booking_trips').orderBy('createdAt', descending: true).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList(),
    );
  }

  Future<void> addBookingTrip(Map<String, dynamic> data) async {
    await _firestore.collection('booking_trips').add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateBookingTrip(String id, Map<String, dynamic> updates) async {
    await _firestore.collection('booking_trips').doc(id).update(updates);
  }

  Future<void> deleteBookingTrip(String id) async {
    await _firestore.collection('booking_trips').doc(id).delete();
  }

  // ── SERVICING RECORDS ──

  Stream<List<Map<String, dynamic>>> servicingStream() {
    return _firestore.collection('servicing_records').orderBy('servicing_date', descending: true).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList(),
    );
  }

  Future<void> addServicing({
    required String vehicleId,
    required String vehicleNumber,
    required String date,
    required List<String> partsServiced,
    required double cost,
    required String description,
  }) async {
    await _firestore.collection('servicing_records').add({
      'vehicle_id': vehicleId,
      'vehicle_number': vehicleNumber,
      'servicing_date': date,
      'parts_serviced': partsServiced,
      'cost': cost,
      'description': description,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ── EVENTS ──

  Stream<List<Map<String, dynamic>>> eventsStream() {
    return _firestore.collection('events').orderBy('event_date', descending: true).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList(),
    );
  }

  Future<void> addEvent(Map<String, dynamic> data) async {
    await _firestore.collection('events').add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateEvent(String id, Map<String, dynamic> updates) async {
    await _firestore.collection('events').doc(id).update(updates);
  }

  Future<void> deleteEvent(String id) async {
    await _firestore.collection('events').doc(id).delete();
  }

  // ── DIESEL PURCHASES ──

  Stream<List<Map<String, dynamic>>> dieselPurchasesStream({String? driverId}) {
    Query query = _firestore.collection('diesel_purchases');
    if (driverId != null) query = query.where('driver_id', isEqualTo: driverId);
    return query.orderBy('date', descending: true).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList(),
    );
  }

  Future<void> addDieselPurchase(Map<String, dynamic> data) async {
    await _firestore.collection('diesel_purchases').add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ── ATTENDANCE ──

  Future<List<Map<String, dynamic>>> getAttendance({String? driverId}) async {
    Query query = _firestore.collection('attendance');
    if (driverId != null) query = query.where('driver_id', isEqualTo: driverId);
    final snapshot = await query.orderBy('date', descending: true).get();
    return snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList();
  }

  Stream<List<Map<String, dynamic>>> attendanceStream({String? driverId}) {
    Query query = _firestore.collection('attendance');
    if (driverId != null) query = query.where('driver_id', isEqualTo: driverId);
    return query.orderBy('date', descending: true).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList(),
    );
  }

  Future<void> addAttendance(Map<String, dynamic> data) async {
    await _firestore.collection('attendance').add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateAttendance(String id, Map<String, dynamic> updates) async {
    await _firestore.collection('attendance').doc(id).update(updates);
  }

  Future<void> deleteAttendance(String id) async {
    await _firestore.collection('attendance').doc(id).delete();
  }

  // ── REAL-TIME STREAMS ──

  Stream<List<VehicleModel>> vehicleStream({String? driverId}) {
    Query query = _firestore.collection('vehicles');
    if (driverId != null) query = query.where('assignedDriverId', isEqualTo: driverId);
    return query.snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => VehicleModel.fromMap(doc.data() as Map<String, dynamic>)).toList(),
    );
  }

  Stream<List<BookingModel>> bookingStream() {
    return _firestore.collection('bookings').snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => BookingModel.fromMap(doc.data())).toList(),
    );
  }

  Stream<List<Map<String, dynamic>>> bookingsStream() {
    return _firestore.collection('bookings').orderBy('createdAt', descending: true).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList(),
    );
  }

  Stream<List<LogbookModel>> logbookStream({String? driverId}) {
    Query query = _firestore.collection('fleet_logbooks');
    if (driverId != null) query = query.where('driverId', isEqualTo: driverId);
    return query.snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => LogbookModel.fromMap(doc.data() as Map<String, dynamic>)).toList(),
    );
  }

  Stream<List<Map<String, dynamic>>> logbooksStreamRaw({String? driverId}) {
    Query query = _firestore.collection('fleet_logbooks');
    if (driverId != null) query = query.where('driverId', isEqualTo: driverId);
    return query.orderBy('logDate', descending: true).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList(),
    );
  }

  // ── APPOINTED VEHICLES ──

  Future<void> checkExpiredAppointments() async {
    final now = DateTime.now();
    final snapshot = await _firestore
        .collection('appointed_vehicles')
        .where('is_active', isEqualTo: true)
        .where('end_date', isLessThan: now.toIso8601String().split('T')[0])
        .get();

    for (final doc in snapshot.docs) {
      await doc.reference.update({'is_active': false});
    }
  }

  Stream<List<Map<String, dynamic>>> appointedVehiclesStream() {
    return _firestore
        .collection('appointed_vehicles')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList());
  }

  Future<void> appointVehicleTemp({
    required String driverId,
    required String vehicleId,
    required int durationDays,
  }) async {
    await _firestore.collection('appointed_vehicles').add({
      'driver_id': driverId,
      'vehicle_id': vehicleId,
      'duration_days': durationDays,
      'is_active': true,
      'is_temporary': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> appointVehicle({
    required String driverId,
    required String vehicleId,
  }) async {
    await _firestore.collection('appointed_vehicles').add({
      'driver_id': driverId,
      'vehicle_id': vehicleId,
      'is_active': true,
      'is_temporary': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeAppointment(String id) async {
    await _firestore.collection('appointed_vehicles').doc(id).update({'is_active': false});
  }

  // ── CAR ROUTES ──

  Stream<List<Map<String, dynamic>>> carRoutesStream() {
    return _firestore
        .collection('car_routes')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList());
  }

  // ── DRIVER SPECIFIC STREAMS ──

  Stream<List<Map<String, dynamic>>> driverBookingsStream(String driverId) {
    return _firestore
        .collection('booking_trips')
        .where('driver_id', isEqualTo: driverId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList());
  }

  Stream<List<Map<String, dynamic>>> driverAssignmentsStream(String driverId) {
    return _firestore
        .collection('appointed_vehicles')
        .where('driver_id', isEqualTo: driverId)
        .where('is_active', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList());
  }

  Stream<List<Map<String, dynamic>>> driverSalariesStream({String? driverId}) {
    Query query = _firestore.collection('salary_records');
    if (driverId != null) query = query.where('driverId', isEqualTo: driverId);
    return query.snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList(),
    );
  }

  // ── BACKUP / EXPORT ──

  Future<Map<String, dynamic>> exportAllData() async {
    final collections = [
      'profiles', 'vehicles', 'bookings', 'fleet_logbooks', 'salary_records',
      'diesel_purchases', 'diesel_records', 'vehicle_events', 'servicing_records',
      'govt_offices', 'booking_trips', 'events', 'attendance',
      'office_vehicle_assignments', 'office_payments', 'appointed_vehicles', 'car_routes',
    ];

    final result = <String, dynamic>{};
    for (final collection in collections) {
      final snapshot = await _firestore.collection(collection).get();
      result[collection] = snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList();
    }

    result['_meta'] = {
      'exported_at': DateTime.now().toIso8601String(),
      'app': 'Priyanshi Travel Agency',
      'version': '2.0.0',
    };
    return result;
  }

  Future<List<Map<String, dynamic>>> getCollection(String collection) async {
    final snapshot = await _firestore.collection(collection).get();
    return snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList();
  }

  Future<List<Map<String, dynamic>>> getProfilesRaw(String role) async {
    final query = _firestore
        .collection('profiles')
        .where('role', isEqualTo: role)
        .where('isActive', isEqualTo: true);

    final snapshot = await query.get();
    return snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList();
  }

  Stream<List<Map<String, dynamic>>> profileStream(String role) {
    return _firestore
        .collection('profiles')
        .where('role', isEqualTo: role)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList());
  }

  Stream<List<Map<String, dynamic>>> vehiclesStream() {
    return _firestore
        .collection('vehicles')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => {'id': doc.id, ...Map<String, dynamic>.from(doc.data() as Map)}).toList());
  }
}