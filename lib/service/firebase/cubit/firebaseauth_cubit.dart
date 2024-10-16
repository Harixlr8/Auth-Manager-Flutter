import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:meta/meta.dart';

part 'firebaseauth_state.dart';

class FirebaseauthCubit extends Cubit<FirebaseauthState> {
  FirebaseauthCubit() : super(FirebaseauthInitial());
}
