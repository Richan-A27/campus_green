import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  Future<User?> signInWithGoogle(GoogleSignInAccount account) async {
    final GoogleSignInAuthentication googleAuth = await account.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    final result = await _auth.signInWithCredential(credential);
    // Restrict to campus emails (e.g., @campus.edu)
    if (!result.user?.email?.endsWith('@campus.edu') ?? true) {
      await _auth.signOut();
      throw Exception('Campus email required');
    }
    return result.user;
  }

  Stream<User?> get authStateChanges => _auth.authStateChanges();
}