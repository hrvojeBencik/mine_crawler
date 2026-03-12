import 'package:hive_flutter/hive_flutter.dart';
import '../constants/app_constants.dart';

/// Controls how flags are placed on the board.
enum FlagMode {
  /// Tap to reveal, long-press to flag (default).
  longPress,

  /// Tap a cell to choose: reveal or place a flag.
  tapToChoose,
}

class FlagModeService {
  FlagModeService._();
  static final instance = FlagModeService._();

  Box get _box => Hive.box(AppConstants.hiveSettingsBox);
  static const _flagModeKey = 'flag_mode';

  FlagMode get mode {
    final value = _box.get(_flagModeKey, defaultValue: 'longPress') as String;
    return value == 'tapToChoose' ? FlagMode.tapToChoose : FlagMode.longPress;
  }

  Future<void> setMode(FlagMode mode) async {
    await _box.put(_flagModeKey, mode.name);
  }

  bool get isLongPress => mode == FlagMode.longPress;
  bool get isTapToChoose => mode == FlagMode.tapToChoose;
}
