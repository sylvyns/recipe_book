import 'package:firebase_auth/firebase_auth.dart';

/// Ошибка авторизации с понятным текстом на русском.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Вся работа с Firebase Authentication собрана в одном классе.
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Поток событий «вошёл / вышел». На нём построен AuthGate.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Как authStateChanges, но ещё и при смене имени/почты.
  Stream<User?> get userChanges => _auth.userChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e.code));
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user?.updateDisplayName(name.trim());
      await credential.user?.reload();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e.code));
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e.code));
    }
  }

  Future<void> signOut() => _auth.signOut();

  /// Переводим коды ошибок Firebase на русский (switch-выражение из Dart 3).
  static String _messageFor(String code) => switch (code) {
        'invalid-email' => 'Некорректный email',
        'user-disabled' => 'Этот аккаунт заблокирован',
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' =>
          'Неверный email или пароль',
        'email-already-in-use' => 'Этот email уже зарегистрирован',
        'weak-password' => 'Слишком простой пароль',
        'too-many-requests' => 'Слишком много попыток. Попробуйте позже',
        'network-request-failed' => 'Нет подключения к интернету',
        'operation-not-allowed' =>
          'Вход по email не включён в консоли Firebase',
        _ => 'Ошибка авторизации ($code)',
      };
}

/// uid текущего пользователя (пустая строка, если никто не вошёл).
String get currentUid => AuthService.instance.currentUser?.uid ?? '';
