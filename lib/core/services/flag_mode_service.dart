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
  static const _longPressMsKey = 'long_press_ms';

  static const int fastHoldMs = 200;
  static const int normalHoldMs = 260;
  static const int slowHoldMs = 420;

  InteractionMode get mode {
    final value = _box.get(_modeKey, defaultValue: 'reveal') as String;
    return value == 'flag' ? InteractionMode.flag : InteractionMode.reveal;
  }

  Future<void> setMode(InteractionMode mode) async {
    await _box.put(_modeKey, mode.name);
  }

  int get longPressMs {
    final value =
        _box.get(_longPressMsKey, defaultValue: normalHoldMs) as int;
    return value.clamp(150, 600);
  }

  Future<void> setLongPressMs(int ms) async {
    await _box.put(_longPressMsKey, ms.clamp(150, 600));
  }

  String get longPressLabel => switch (longPressMs) {
    <= 210 => 'Fast (${longPressMs}ms)',
    >= 380 => 'Slow (${longPressMs}ms)',
    _ => 'Normal (${longPressMs}ms)',
  };

  bool get isRevealMode => mode == InteractionMode.reveal;
  bool get isFlagMode => mode == InteractionMode.flag;
}
