import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  // Register
  Future<String?> register({
    required String shopName,
    required String ownerName,
    required String email,
    required String password,
    String phone = '',
    String location = '',
    int tableCount = 0,
  }) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = result.user!.uid;

      // Save restaurant profile
      await _db.collection('restaurants').doc(uid).set({
        'shopName': shopName,
        'ownerName': ownerName,
        'email': email,
        'phone': phone,
        'location': location,
        'tableCount': tableCount,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Save FCM token so server can send push notifications
      await _saveFcmToken(uid);

      return null; // null = success
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        return 'This email is already registered.';
      }
      if (e.code == 'weak-password') {
        return 'Password must be at least 6 characters.';
      }
      return e.message ?? 'Registration failed.';
    }
  }

  // Login
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      // Refresh FCM token on each login
      await _saveFcmToken(result.user!.uid);
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') return 'No account found for this email.';
      if (e.code == 'wrong-password') return 'Incorrect password.';
      return e.message ?? 'Login failed.';
    }
  }

  // Logout
  Future<void> logout() async => _auth.signOut();

  // Get restaurant data
  Future<Map<String, dynamic>?> getRestaurantData() async {
    if (currentUser == null) return null;
    final doc = await _db.collection('restaurants').doc(currentUser!.uid).get();
    return doc.data();
  }

  //  Update restaurant data
  Future<void> updateRestaurantData(Map<String, dynamic> data) async {
    if (currentUser == null) return;
    await _db.collection('restaurants').doc(currentUser!.uid).update(data);
  }

  // Save FCM token to Firestore
  Future<void> _saveFcmToken(String uid) async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await _db.collection('restaurants').doc(uid).update({
          'fcmToken': token,
        });
      }
    } catch (_) { }
  }
}
