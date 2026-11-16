import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../constants/app_constants.dart';
import '../constants/store_links.dart';

/// One of the developer's other games, as listed on the website.
@immutable
class PromoGame {
  const PromoGame({
    required this.id,
    required this.name,
    required this.tagline,
    required this.url,
    required this.icon,
  });

  final String id;
  final String name;
  final String tagline;

  /// The store page for the current platform.
  final String url;

  /// Address of a PNG icon, or empty.
  final String icon;
}

/// Reads the list of the developer's other games from the website and caches
/// it, so a newly launched game shows up without an app update. Nothing is
/// shown until the list has another game in it.
class MoreGamesService extends ChangeNotifier {
  MoreGamesService._();
  static final instance = MoreGamesService._();

  static const _cacheKey = 'more_games_json';
  static const _maxBytes = 64 * 1024;
  static const maxGames = 6;
  static const _iconHost = 'https://hrvojebencik.github.io/';

  List<PromoGame> _games = const [];
  List<PromoGame> get games => _games;

  /// Loads the cached list, then refreshes it from the website. Never throws.
  Future<void> init() async {
    final ios = Platform.isIOS || Platform.isMacOS;
    try {
      final box = Hive.box(AppConstants.hiveSettingsBox);
      final cached = box.get(_cacheKey) as String?;
      if (cached != null) _set(parse(cached, ios: ios));
      final text = await _fetch();
      if (text == null || !isValidList(text)) return;
      await box.put(_cacheKey, text);
      _set(parse(text, ios: ios));
    } catch (e) {
      debugPrint('More games unavailable: $e');
    }
  }

  void _set(List<PromoGame> games) {
    _games = games;
    notifyListeners();
  }

  Future<String?> _fetch() async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final request = await client.getUrl(Uri.parse(StoreLinks.gamesUrl));
      final response = await request.close().timeout(
        const Duration(seconds: 10),
      );
      if (response.statusCode != 200) return null;
      final bytes = <int>[];
      await for (final chunk in response) {
        bytes.addAll(chunk);
        if (bytes.length > _maxBytes) return null;
      }
      return utf8.decode(bytes);
    } finally {
      client.close(force: true);
    }
  }

  /// Whether [text] is a games file at all; an empty list is valid.
  @visibleForTesting
  static bool isValidList(String text) {
    try {
      final data = jsonDecode(text);
      return data is Map && data['games'] is List;
    } catch (_) {
      return false;
    }
  }

  /// The games in [text] that can be shown on this platform. Anything that is
  /// not a plain store link is dropped, because the file comes from the network.
  @visibleForTesting
  static List<PromoGame> parse(String text, {required bool ios}) {
    final Object? data;
    try {
      data = jsonDecode(text);
    } catch (_) {
      return const [];
    }
    if (data is! Map || data['games'] is! List) return const [];
    final result = <PromoGame>[];
    for (final entry in data['games'] as List) {
      if (entry is! Map) continue;
      final id = entry['id'];
      final name = entry['name'];
      final url = entry[ios ? 'ios' : 'android'];
      if (id is! String || name is! String || url is! String) continue;
      if (id == StoreLinks.gameId || !RegExp(r'^[a-z0-9-]{1,40}$').hasMatch(id)) {
        continue;
      }
      final prefix = ios
          ? 'https://apps.apple.com/'
          : 'https://play.google.com/store/apps/';
      if (!url.startsWith(prefix) || name.trim().isEmpty) continue;
      final tagline = entry['tagline'];
      final icon = entry['icon'];
      result.add(
        PromoGame(
          id: id,
          name: _cut(name.trim(), 24),
          tagline: tagline is String ? _cut(tagline.trim(), 40) : '',
          url: url,
          icon: icon is String &&
                  icon.startsWith(_iconHost) &&
                  icon.endsWith('.png')
              ? icon
              : '',
        ),
      );
      if (result.length == maxGames) break;
    }
    return result;
  }

  static String _cut(String text, int max) =>
      text.length <= max ? text : text.substring(0, max);
}
