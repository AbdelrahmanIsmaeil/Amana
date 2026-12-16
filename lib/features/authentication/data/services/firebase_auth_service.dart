import "package:firebase_auth/firebase_auth.dart";
import "package:google_sign_in/google_sign_in.dart";

class FirebaseAuthService {
  final FirebaseAuth auth = FirebaseAuth.instance;
  static Future<void>? _googleSignInInitialization;

  Future<UserCredential> register(String email, String password) async {
    return await auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> login(String email, String password) async {
    return await auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential> signInWithGoogle() async {
    _googleSignInInitialization ??= GoogleSignIn.instance.initialize();
    await _googleSignInInitialization;
    final googleUser = await GoogleSignIn.instance.authenticate();
    final credential = GoogleAuthProvider.credential(
      idToken: googleUser.authentication.idToken,
    );
    return auth.signInWithCredential(credential);
  }
  
  Future<void> sendEmailVerification() async {
  await auth.currentUser!.sendEmailVerification();
  }

  Future<void> logout() async {
    await auth.signOut();
  }
}