import 'package:cloud_firestore/cloud_firestore.dart';

/// Workshop-only account access; passwords are stored in plaintext.
class LoginService {
  LoginService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Checks Firestore for a matching dummy email and password.
  Future<bool> signIn(String email, String password) async {
    final result = await _firestore
        .collection('students')
        .where('email', isEqualTo: email)
        .where('password', isEqualTo: password)
        .limit(1)
        .get(const GetOptions(source: Source.server));
    return result.docs.isNotEmpty;
  }

  /// Creates a dummy account unless the exact email already exists.
  Future<bool> signUp(String email, String password) async {
    final students = _firestore.collection('students');
    final existing = await students
        .where('email', isEqualTo: email)
        .limit(1)
        .get(const GetOptions(source: Source.server));
    if (existing.docs.isNotEmpty) return false;

    final student = students.doc(email);
    return _firestore.runTransaction((transaction) async {
      if ((await transaction.get(student)).exists) return false;
      transaction.set(student, {'email': email, 'password': password});
      return true;
    });
  }
}
