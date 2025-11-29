import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _fire = FirebaseFirestore.instance;

  // Register with email & password - default role customer
  Future<UserCredential> registerWithEmail(String email, String password, {String displayName = ''}) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    // Create a user doc with role = customer
    await _fire.collection('users').doc(cred.user!.uid).set({
      'email': email,
      'displayName': displayName,
      'role': 'customer',
      'createdAt': FieldValue.serverTimestamp(),
    });
    return cred;
  }

  // Login with email & password
  Future<UserCredential> signInWithEmail(String email, String password) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  // Sign in with Google
  Future<UserCredential> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) {
      throw Exception('Google sign-in aborted');
    }
    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    final userCred = await _auth.signInWithCredential(credential);

    // Ensure Firestore user doc exists; if new, create as customer
    final doc = _fire.collection('users').doc(userCred.user!.uid);
    final snap = await doc.get();
    if (!snap.exists) {
      await doc.set({
        'email': userCred.user!.email,
        'displayName': userCred.user!.displayName ?? '',
        'role': 'customer',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    return userCred;
  }

  Future<void> signOut() => _auth.signOut();

  Future<String?> getUserRole(String uid) async {
    final doc = await _fire.collection('users').doc(uid).get();
    if (!doc.exists) return 'customer';
    return doc.data()?['role'] as String?;
  }
}
