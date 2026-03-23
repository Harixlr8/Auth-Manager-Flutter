import 'package:auth_manager/service/firebase/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'features/login/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyDD_dahjoXnv2txFFy56FEqVXCB1BRaFiY',
      appId: '1:21848647841:android:2ae901f83e90ca2dd5e8e0',
      messagingSenderId: '21848647841',
      projectId: 'auth-manager-cb09b',
      storageBucket: 'auth-manager-cb09b.appspot.com',
    ),
  );

  await FirebaseAuthService().initNotifications();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}
