import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/constants.dart';
import '../../core/failures.dart';
import '../../core/result.dart';
import '../models/employee.dart';

class AuthService {
  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Stream<User?> authStateChanges() => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  String _nikToEmail(String nik) => '$nik@${AppConstants.emailDomain}';

  Future<Result<Employee>> signInWithNik({
    required String nik,
    required String password,
  }) async {
    try {
      final email = _nikToEmail(nik);
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final uid = cred.user?.uid;
      if (uid == null) {
        return const Err(AuthFailure('Login failed.'));
      }
      final emp = await loadEmployee(uid);
      return emp;
    } on FirebaseAuthException catch (e) {
      return Err(AuthFailure(_mapAuthError(e.code)));
    } catch (e) {
      return Err(UnknownFailure(e.toString()));
    }
  }

  Future<Result<Employee>> loadEmployee(String uid) async {
    try {
      final snap = await _firestore.collection('employees').doc(uid).get();
      if (!snap.exists) {
        return const Err(AuthFailure('Employee record not found.'));
      }
      final raw = snap.data()!;
      final ts = raw['createdAt'];
      return Ok(Employee.fromMap(snap.id, {
        ...raw,
        'createdAt': ts is Timestamp ? ts.toDate() : null,
      }));
    } catch (e) {
      return Err(NetworkFailure(e.toString()));
    }
  }

  Future<void> signOut() => _auth.signOut();

  String _mapAuthError(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Invalid NIK or password.';
      case 'network-request-failed':
        return 'No internet connection.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      default:
        return 'Login failed ($code).';
    }
  }
}
