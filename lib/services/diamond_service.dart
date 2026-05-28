import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DiamondService {
  static final _auth = FirebaseAuth.instance;
  static final _firestore = FirebaseFirestore.instance;

  static DocumentReference get _userRef {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not logged in');
    return _firestore.collection('users').doc(user.uid);
  }

  /// 🔹 Ensure diamonds field exists (called at login)
  static Future<void> initDiamonds() async {
    await _userRef.set({
      'diamonds': 0,
    }, SetOptions(merge: true));
  }

  /// 💎 Add diamonds (SAFE increment)
  static Future<void> addDiamonds(int amount) async {
    if (amount <= 0) return;

    await _userRef.update({
      'diamonds': FieldValue.increment(amount),
    });
  }
}
