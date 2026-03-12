import 'dart:math';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_constants.dart';

@lazySingleton
class UsernameLocalDataSource {
  Box get _box => Hive.box(AppConstants.hiveUserBox);

  static const String _usernameKey = 'username';

  String? getUsername() => _box.get(_usernameKey) as String?;

  Future<void> saveUsername(String username) async {
    await _box.put(_usernameKey, username);
  }

  /// Generates a random username like "Crawler_8472".
  String generateRandomUsername() {
    final rng = Random();
    final number = 1000 + rng.nextInt(9000);
    return 'Crawler_$number';
  }
}
