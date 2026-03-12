import 'package:freezed_annotation/freezed_annotation.dart';

part 'power_up.freezed.dart';

enum PowerUpType { scanner, shield, medkit, magnet, doubleScore }

@freezed
abstract class PowerUp with _$PowerUp {
  const factory PowerUp({
    required PowerUpType type,
    @Default(1) int uses,
    @Default(false) bool isActive,
  }) = _PowerUp;
}
