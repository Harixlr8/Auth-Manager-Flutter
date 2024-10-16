abstract class AuthService {
  Future<Users?> signIn();
  Future<void> signOut();
  Users? getUser();
  Future<bool> isAuthenticated();
}


class Users {
  final String id;
  final String name;
  final String email;
  final String photoUrl;

  Users({required this.id, required this.name, required this.email, required this.photoUrl});
}