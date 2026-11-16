import 'package:flutter_test/flutter_test.dart';
import 'package:mine_crawler/core/constants/store_links.dart';
import 'package:mine_crawler/core/services/more_games_service.dart';

String _file(List<String> games) => '{"version":1,"games":[${games.join(',')}]}';

const _prism =
    '{"id":"prism-loop","name":"Prism Loop","tagline":"One tap. Sort the light.",'
    '"icon":"https://hrvojebencik.github.io/prism-loop/icon-256.png",'
    '"ios":"https://apps.apple.com/app/id6825379464",'
    '"android":"https://play.google.com/store/apps/details?id=dev.hrvojebencik.prismloop"}';

void main() {
  group('MoreGamesService.parse', () {
    test('reads a game with the link for the platform', () {
      final ios = MoreGamesService.parse(_file([_prism]), ios: true);
      final android = MoreGamesService.parse(_file([_prism]), ios: false);
      expect(ios.single.name, 'Prism Loop');
      expect(ios.single.url, startsWith('https://apps.apple.com/'));
      expect(android.single.url, startsWith('https://play.google.com/'));
      expect(ios.single.icon, endsWith('icon-256.png'));
    });

    test('never lists this game', () {
      final self =
          '{"id":"${StoreLinks.gameId}","name":"Mine Crawler",'
          '"ios":"${StoreLinks.appStoreUrl}","android":"${StoreLinks.playStoreUrl}"}';
      expect(MoreGamesService.parse(_file([self]), ios: true), isEmpty);
      expect(MoreGamesService.parse(_file([self, _prism]), ios: false).single.id,
          'prism-loop');
    });

    test('drops links that are not store pages and games missing a platform', () {
      const bad =
          '{"id":"bad","name":"Bad","ios":"https://example.com/x","android":"http://play.google.com/store/apps/details?id=x"}';
      const iosOnly = '{"id":"ios-only","name":"Only","ios":"https://apps.apple.com/app/id1"}';
      expect(MoreGamesService.parse(_file([bad]), ios: true), isEmpty);
      expect(MoreGamesService.parse(_file([bad]), ios: false), isEmpty);
      expect(MoreGamesService.parse(_file([iosOnly]), ios: true), hasLength(1));
      expect(MoreGamesService.parse(_file([iosOnly]), ios: false), isEmpty);
    });

    test('drops foreign icons, trims long text and caps the list', () {
      final long =
          '{"id":"long","name":"${'N' * 60}","tagline":"${'t' * 90}",'
          '"icon":"https://evil.example/i.png","ios":"https://apps.apple.com/app/id2"}';
      final game = MoreGamesService.parse(_file([long]), ios: true).single;
      expect(game.name.length, 24);
      expect(game.tagline.length, 40);
      expect(game.icon, isEmpty);
      final many = [
        for (var i = 0; i < 10; i++)
          '{"id":"g$i","name":"G$i","ios":"https://apps.apple.com/app/id$i"}',
      ];
      expect(MoreGamesService.parse(_file(many), ios: true),
          hasLength(MoreGamesService.maxGames));
    });

    test('survives garbage', () {
      for (final text in ['', 'nope', '[]', '{"games":3}', '{"games":[1,"a",null,{}]}']) {
        expect(MoreGamesService.parse(text, ios: true), isEmpty);
      }
      expect(MoreGamesService.isValidList('{"games":[]}'), isTrue);
      expect(MoreGamesService.isValidList('<html>'), isFalse);
    });
  });

  test('shares end with the link to the game', () {
    expect(StoreLinks.withLink('Hello\n'), 'Hello\n${StoreLinks.shareUrl}');
    expect(StoreLinks.shareUrl, startsWith('https://'));
  });
}
