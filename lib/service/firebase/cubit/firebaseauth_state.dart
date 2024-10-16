part of 'firebaseauth_cubit.dart';

@immutable
sealed class FirebaseauthState {}

final class FirebaseauthInitial extends FirebaseauthState {}

final class FirebaseAuthLoading extends FirebaseauthState {}

final class FirebaseAuthenticated extends FirebaseauthState {
  final User user;

  FirebaseAuthenticated({required this.user});
}

final class FirebaseAuthError extends FirebaseauthState {
  final String message;

  FirebaseAuthError({required this.message});
}
