import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/username_local_datasource.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  final UsernameLocalDataSource _usernameSource;
  final FirebaseAuth _firebaseAuth;

  AuthRepositoryImpl(this._usernameSource)
      : _firebaseAuth = FirebaseAuth.instance;

  @override
  Future<AppUser> signInAnonymously() async {
    User? user = _firebaseAuth.currentUser;

    if (user == null) {
      final credential = await _firebaseAuth.signInAnonymously();
      user = credential.user!;
    }

    var username = _usernameSource.getUsername();
    if (username == null) {
      username = _usernameSource.generateRandomUsername();
      await _usernameSource.saveUsername(username);
    }

    return AppUser(uid: user.uid, username: username);
  }

  @override
  AppUser? getCurrentUser() {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser == null) return null;

    final username = _usernameSource.getUsername() ??
        'Crawler_${firebaseUser.uid.hashCode.abs() % 10000}';

    return AppUser(uid: firebaseUser.uid, username: username);
  }

  @override
  Future<void> updateUsername(String username) async {
    await _usernameSource.saveUsername(username);
  }

  @override
  Stream<AppUser?> authStateChanges() {
    return _firebaseAuth.authStateChanges().map((firebaseUser) {
      if (firebaseUser == null) return null;
      final username = _usernameSource.getUsername() ??
          'Crawler_${firebaseUser.uid.hashCode.abs() % 10000}';
      return AppUser(uid: firebaseUser.uid, username: username);
    });
  }
}
