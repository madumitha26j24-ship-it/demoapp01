class AuthUser {
  final String name;
  final String email;
  final String password;

  const AuthUser({
    required this.name,
    required this.email,
    required this.password,
  });
}

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final Map<String, AuthUser> _users = {
    'demo@tripfee.com': const AuthUser(
      name: 'Demo User',
      email: 'demo@tripfee.com',
      password: 'password123',
    ),
  };

  AuthUser? _currentUser;

  AuthUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  /// Returns an error message on failure, or null on success.
  String? signUp({
    required String name,
    required String email,
    required String password,
  }) {
    final key = email.trim().toLowerCase();
    if (_users.containsKey(key)) {
      return 'An account with this email already exists.';
    }

    final user = AuthUser(
      name: name.trim(),
      email: key,
      password: password,
    );
    _users[key] = user;
    _currentUser = user;
    return null;
  }

  /// Returns an error message on failure, or null on success.
  String? login({
    required String email,
    required String password,
  }) {
    final key = email.trim().toLowerCase();
    final user = _users[key];
    if (user == null || user.password != password) {
      return 'Invalid email or password.';
    }

    _currentUser = user;
    return null;
  }

  void logout() {
    _currentUser = null;
  }
}
