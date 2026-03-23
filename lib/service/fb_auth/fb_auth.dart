import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FacebookAuthService {
  // Method to login with Facebook
  final FirebaseAuth auth = FirebaseAuth.instance;

  Future<AccessToken?> login() async {
    try {
      final LoginResult result = await FacebookAuth.instance.login();

      if (result.status == LoginStatus.success) {
        final AccessToken accessToken = result.accessToken!;

        final OAuthCredential facebookCredential =
            FacebookAuthProvider.credential(accessToken.tokenString);
        try {
          final UserCredential userCredential =
              await auth.signInWithCredential(facebookCredential);
          return result.accessToken;
        } 
        on FirebaseAuthException catch (e) {
          if (e.code == 'account-exists-with-different-credential') {
            final email = e.email;
            final signInMethods = await auth.fetchSignInMethodsForEmail(email!);

            if (signInMethods.contains('google.com')) {
              print("Account exists with Google. Signing in with Google...");
              final googleUserCredential = await signInWithGoogle();
              await googleUserCredential.user
                  ?.linkWithCredential(facebookCredential);

              return result.accessToken;
            } else {
              print(
                  'Account exists with a different provider: ${signInMethods.join(', ')}');
              return null;
            }
          } else {
            print('Error during Facebook login: ${e.message}');
          }
        }
      } else {
        print('Facebook login failed: ${result.status}');
        return null;
      }
    } catch (e) {
      print('Error during Facebook login: $e');
      return null;
    }
  }

  // Placeholder method for Google sign-in
  Future<UserCredential> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
    final GoogleSignInAuthentication googleAuth =
        await googleUser!.authentication;
    final googleCredential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    return await auth.signInWithCredential(googleCredential);
  }

  // Method to log out from Facebook
  Future<void> logout() async {
    try {
      await FacebookAuth.instance.logOut();
      if (kDebugMode) {
        print('Logged out from Facebook');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error during Facebook logout: $e');
      }
    }
  }

  // Method to check if the user is logged in
  Future<bool> isLoggedIn() async {
    final accessToken = await FacebookAuth.instance.accessToken;
    return accessToken != null;
  }

  // Method to get the currently logged-in user's profile
  Future<Map<String, dynamic>?> getUserData() async {
    try {
      final userData = await FacebookAuth.instance.getUserData();
      return userData;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting Facebook user data: $e');
      }
      return null;
    }
  }

  // Method to get the current access token
  Future<AccessToken?> getAccessToken() async {
    try {
      final accessToken = await FacebookAuth.instance.accessToken;
      return accessToken;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting Facebook access token: $e');
      }
      return null;
    }
  }
}
