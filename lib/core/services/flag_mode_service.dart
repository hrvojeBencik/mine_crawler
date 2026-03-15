import 'package:hive_flutter/hive_flutter.dart';

import '../constants/app_constants.dart';

/// Controls what a tap does on the board.
enum InteractionMode {
  /// Tap to reveal cells (default). Long-press to flag.
  reveal,

  /// Tap to place/remove flags. Long-press also flags.
  flag,
}

class FlagModeService {
  FlagModeService._();
  static final instance = FlagModeService._();

  Box get _box => Hive.box(AppConstants.hiveSettingsBox);
  static const _modeKey = 'interaction_mode';

  InteractionMode get mode {
    final value = _box.get(_modeKey, defaultValue: 'reveal') as String;
    return value == 'flag' ? InteractionMode.flag : InteractionMode.reveal;
  }

  Future<void> setMode(InteractionMode mode) async {
    await _box.put(_modeKey, mode.name);
  }

  bool get isRevealMode => mode == InteractionMode.reveal;
  bool get isFlagMode => mode == InteractionMode.flag;
}
