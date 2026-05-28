import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// 🔵 GOOGLE SIGN-IN
  Future<User?> signInWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return null;

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await _auth.signInWithCredential(credential);

      final user = userCredential.user;
      if (user == null) return null;

      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'name': user.displayName ?? 'Player',
        'email': user.email,
        'isGuest': false,
        'lastLogin': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return user;
    } catch (e) {
      print('Google login error: $e');
      return null;
    }
  }

  /// 🕶️ GUEST LOGIN — ONLY VALID WAY
  Future<User?> signInAsGuest(String name) async {
    try {
      // ✅ THIS IS THE ONLY ALLOWED METHOD
      final userCredential = await _auth.signInAnonymously();
      final user = userCredential.user;

      if (user == null) return null;

      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'name': name,
        'isGuest': true,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return user;
    } catch (e) {
      print('Guest login error: $e');
      return null;
    }
  }

  /// 🚪 LOGOUT
  Future<void> signOut() async {
    await _auth.signOut();
    await GoogleSignIn().signOut();
  }
}
