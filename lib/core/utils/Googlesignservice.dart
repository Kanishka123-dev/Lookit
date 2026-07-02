import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LoginService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn gSignIn = GoogleSignIn.instance;

  Future<GoogleSignInAuthentication?> signInWithGooglewithtoken() async {
    try {
      await gSignIn.initialize(
        serverClientId:
            "418591956683-ukqdh24ds4c5upngrnphjj88a3bg26s6.apps.googleusercontent.com",
      );
      final GoogleSignInAccount? googleuser =
          await GoogleSignIn.instance.authenticate();
      if (googleuser == null) {
        throw Exception('Google sign-in aborted');
      }

      final GoogleSignInAuthentication googgleauth =
          await googleuser.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: googgleauth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      // return userCredential.user;
      return googgleauth;
    } on FirebaseAuthException catch (error) {
      throw Exception(error.message);
    }
  }

  Future<GoogleSignInAuthentication?> signInWithGooglecrendial() async {
    try {
      await gSignIn.initialize(
        serverClientId:
            "418591956683-ukqdh24ds4c5upngrnphjj88a3bg26s6.apps.googleusercontent.com",
      );
      final GoogleSignInAccount? googleuser =
          await GoogleSignIn.instance.authenticate();
      if (googleuser == null) {
        throw Exception('Google sign-in aborted');
      }

      final GoogleSignInAuthentication googgleauth =
          await googleuser.authentication;
      print(" newtoken  ${googgleauth.idToken}");
      final credential = GoogleAuthProvider.credential(
        idToken: googgleauth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      return googgleauth;
    } on FirebaseAuthException catch (error) {
      throw Exception(error.message);
    }
  }
}
