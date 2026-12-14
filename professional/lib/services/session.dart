import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/constants.dart';
import 'otp_service.dart';

class SessionService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  Stream<User?> authChanges() => _auth.authStateChanges();
  User? get user => _auth.currentUser;

  Future<void> sendOtp(String phone) => OtpService.send(phone: phone, role: AppConfig.role);

  Future<Map<String, dynamic>> verifyOtp(String phone, String otp) async {
    final res = await OtpService.verify(phone: phone, otp: otp, role: AppConfig.role);
    final token = res['customToken']?.toString();
    if (token == null || token.isEmpty) throw Exception('OTP verified but sign-in token missing.');
    final cred = await _auth.signInWithCustomToken(token);
    await _ensureProfile(cred.user!, phone);
    return res;
  }

  Future<void> _ensureProfile(User user, String phone) async {
    final ref = _db.collection('professionals').doc(user.uid);
    final snap = await ref.get();
    if (snap.exists) return;
    await ref.set({
      'id': user.uid,
      'phone': phone,
      'status': 'PENDING',
      'role': 'professional',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'profileComplete': false,
      'avgRating': 0,
      'totalRatings': 0,
    }, SetOptions(merge: true));
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> profile() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('Not signed in');
    return _db.collection('professionals').doc(uid).get();
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> profileStream() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    return _db.collection('professionals').doc(uid).snapshots();
  }

  Future<void> saveProfile(Map<String, dynamic> data) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('Not signed in');
    await _db.collection('professionals').doc(uid).set({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
      'profileComplete': true,
    }, SetOptions(merge: true));
  }

  Future<void> signOut() => _auth.signOut();
}
