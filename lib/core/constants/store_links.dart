import 'dart:io' show Platform;

/// Where the game lives: the public page that every share links to and the
/// store pages used by the Rate row.
class StoreLinks {
  StoreLinks._();

  static const String appleId = '6760539827';
  static const String androidPackage = 'dev.hrvojebencik.mine_crawler';

  /// The game's page on the website; it sends visitors to the right store.
  static const String shareUrl = 'https://hrvojebencik.github.io/mine-crawler/';

  /// The shared list of the developer's games (cross-promotion).
  static const String gamesUrl = 'https://hrvojebencik.github.io/games.json';

  /// The id of this game in [gamesUrl]; it is never shown to itself.
  static const String gameId = 'mine-crawler';

  static const String appStoreUrl = 'https://apps.apple.com/app/id$appleId';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=$androidPackage';

  static bool get _isIos => Platform.isIOS || Platform.isMacOS;

  /// The store page with the review form open where the store supports it.
  static String get reviewUrl =>
      _isIos ? '$appStoreUrl?action=write-review' : playStoreUrl;

  /// [text] followed by the link to the game.
  static String withLink(String text) => '${text.trimRight()}\n$shareUrl';

  static const String appShareText =
      'Mine Crawler: minesweeper that never ends. Dig deeper, dodge mines, '
      'collect loot. Free on iPhone and Android.';
}
