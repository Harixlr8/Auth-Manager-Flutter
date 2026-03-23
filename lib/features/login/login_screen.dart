import 'package:auth_manager/features/feed/feed_screen.dart';
import 'package:auth_manager/features/login/signup_screen.dart';
import 'package:auth_manager/service/fb_auth/fb_auth.dart';
import 'package:auth_manager/service/firebase/firebase_auth.dart';
import 'package:auth_manager/service/google_auth/google_auth.dart';
import 'package:auth_manager/service/auth_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  FirebaseAuthService authService = FirebaseAuthService();

  String message = "";

  final AuthService googleAuthService = GoogleAUthService();
  final FacebookAuthService facebookAuthService = FacebookAuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const Text('Login'),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Not a user?'),
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SignupScreen(),
                    ),
                  );
                },
                icon: const Text('Sign Up'),
              )
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState?.validate() ?? false) {
                      final user = await authService.signIn(
                          _emailController.text, _passwordController.text);
                      try {
                        if (user != null) 
                        {
                          Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (context) => FeedScreen(
                                  user: user.email ?? "",
                                ),
                              ),
                              (Route<dynamic> route) => false);
                          Fluttertoast.showToast(
                            msg: "Login Successful",
                            toastLength: Toast.LENGTH_LONG,
                            gravity: ToastGravity.SNACKBAR,
                            backgroundColor: Colors.black54,
                            textColor: Colors.white,
                            fontSize: 14.0,
                          );
                        } else {
                          // Error handling is already done in the signIn method, so no need to do anything here
                        }
                      } catch (e) {
                        if (kDebugMode) {
                          print(e);
                        }
                      }
                    }
                  },
                  child: const Text('Login'),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Sign in with google'),
                  IconButton(
                    onPressed: () async {
                      try {
                        final user = await googleAuthService.signIn();
                        if (user == null) {
                          Fluttertoast.showToast(
                            msg: "Signin failed",
                            toastLength: Toast.LENGTH_LONG,
                            gravity: ToastGravity.SNACKBAR,
                            backgroundColor: Colors.black54,
                            textColor: Colors.white,
                            fontSize: 14.0,
                          );
                          // print('Signin failed');
                        } else {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FeedScreen(
                                user: user.email,
                                profileImage: user.photoUrl,
                              ),
                            ),
                          );

                          // print("Signed in for user ${user.name}");
                        }
                      } catch (e) {
                        if (kDebugMode) {
                          print(e);
                        }
                      }
                    },
                    icon: const Icon(Icons.login_outlined),
                  )
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Sign in with facebook'),
                  IconButton(
                    onPressed: () async {
                      try {
                        final token = await facebookAuthService.login();
                        if (token == null) {
                          Fluttertoast.showToast(
                            msg: "Signin Failed",
                            toastLength: Toast.LENGTH_LONG,
                            gravity: ToastGravity.SNACKBAR,
                            backgroundColor: Colors.black54,
                            textColor: Colors.white,
                            fontSize: 14.0,
                          );
                        } else {
                          final userData =
                              await facebookAuthService.getUserData();
                          String name = userData?['name'];
                          String profileImageUrl =
                              userData?['picture']['data']['url'];
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FeedScreen(
                                user: name,
                                profileImage: profileImageUrl,
                              ),
                            ),
                          );
                        }
                        // }
                      } catch (e) {
                        if (kDebugMode) {
                          print(e);
                        }
                      }
                    },
                    icon: const Icon(Icons.login_outlined),
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
