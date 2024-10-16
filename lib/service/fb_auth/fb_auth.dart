import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

class FacebookAuthService {
  // Method to login with Facebook
  final FirebaseAuth auth = FirebaseAuth.instance;

  Future<AccessToken?> login() async {
    try {
      
      final LoginResult result = await FacebookAuth.instance.login();

      if (result.status == LoginStatus.success) {
        // If the login was successful, return the access token
        final AccessToken accessToken = result.accessToken!;

        final OAuthCredential authCredential =
            FacebookAuthProvider.credential(accessToken.tokenString);

        final UserCredential userCredential =
            await auth.signInWithCredential(authCredential);

        final User? user = userCredential.user;
        return result.accessToken;
      } else {
        // Handle login error or cancellation
        if (kDebugMode) {
          print('Facebook login failed: ${result.status}');
        }
        return null;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error during Facebook login: $e');
      }
      return null;
    }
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
