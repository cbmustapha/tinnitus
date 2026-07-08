import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TestService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  Future<void> saveTest({
    required String type,
    required Map<String, dynamic> result,
  }) async {
    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('tests')
        .add({
      'type': type,
      'result': result,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getUserTests() {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('tests')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
}
