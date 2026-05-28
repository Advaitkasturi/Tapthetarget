import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProgressService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static DocumentReference<Map<String, dynamic>> _userRef() {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not logged in');
    }
    return _firestore.collection('users').doc(user.uid);
  }

  /// ✅ Mark level as completed (ONLY ONCE)
  /// Returns true ONLY if this is the first completion
  static Future<bool> completeLevel(int level) async {
    final ref = _userRef();

    return _firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data() ?? {};

      final completed =
          Map<String, dynamic>.from(data['completedLevels'] ?? {});

      // ❌ Already completed → no rewards
      if (completed[level.toString()] == true) {
        return false;
      }

      completed[level.toString()] = true;

      final currentHighest = (data['highestLevel'] ?? 1) as int;
      final newHighest =
          level > currentHighest ? level : currentHighest;

      tx.set(
        ref,
        {
          'completedLevels': completed,
          'highestLevel': newHighest,
        },
        SetOptions(merge: true),
      );

      return true;
    });
  }

  /// 🎁 Bonus every 15 levels (ONCE)
  static Future<bool> giveBonusIfEligible(int level) async {
    if (level % 15 != 0) return false;

    final ref = _userRef();

    return _firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data() ?? {};

      final bonuses =
          Map<String, dynamic>.from(data['bonusGiven'] ?? {});

      // ❌ Bonus already claimed
      if (bonuses[level.toString()] == true) {
        return false;
      }

      bonuses[level.toString()] = true;

      tx.set(
        ref,
        {
          'bonusGiven': bonuses,
          'diamonds': FieldValue.increment(30),
        },
        SetOptions(merge: true),
      );

      return true;
    });
  }
}
