import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/constants.dart';
import 'otp_service.dart';

class SessionService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;
  Stream<User?> authChanges() => _auth.authStateChanges();
  User? get user => _auth.currentUser;

  Future<Map<String, dynamic>> sendOtp(String phone) => OtpService.send(phone: phone, role: AppConfig.role);
  Future<Map<String, dynamic>> verifyOtp(String phone, String otp) async {
    final res = await OtpService.verify(phone: phone, otp: otp, role: AppConfig.role);
    final token = res['customToken']?.toString();
    if (token == null || token.isEmpty) throw Exception('OTP verified but sign-in token missing.');
    final cred = await _auth.signInWithCustomToken(token);
    await _ensureProfile(cred.user!, phone: phone);
    return res;
  }
  Future<UserCredential> emailSignUp(String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    await _ensureProfile(cred.user!, email: email.trim());
    return cred;
  }
  Future<UserCredential> emailSignIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    await _ensureProfile(cred.user!, email: email.trim());
    return cred;
  }
  Future<void> sendPasswordReset(String email) => _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> _ensureProfile(User user, {String? phone, String? email}) async {
    final ref = _db.collection('professionals').doc(user.uid);
    final snap = await ref.get();
    final base = {
      'id': user.uid,
      'phone': phone ?? user.phoneNumber ?? snap.data()?['phone'],
      'email': email ?? user.email ?? snap.data()?['email'],
      'role': 'professional',
      'status': snap.data()?['status'] ?? 'PENDING',
      'updatedAt': FieldValue.serverTimestamp(),
      'profileComplete': snap.data()?['profileComplete'] ?? false,
      'acceptingBookings': snap.data()?['acceptingBookings'] ?? false,
    };
    if (!snap.exists) {
      await ref.set({...base, 'createdAt': FieldValue.serverTimestamp()});
    } else {
      await ref.set(base, SetOptions(merge: true));
    }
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
