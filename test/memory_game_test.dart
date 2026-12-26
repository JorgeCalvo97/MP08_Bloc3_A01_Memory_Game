import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memory_game/game/game_logic.dart';
import 'package:memory_game/shared/score_storage.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

// GameLogic obtiene la dificultad y la temática de ModalRoute.
// Creamos una ruta de prueba real, sin iniciar el temporizador ni el audio.
Future<void> initializeGame(
  WidgetTester tester,
  GameLogic game,
  String level,
  String theme,
) async {
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.pushNamed(
              context,
              'game',
              arguments: {'level': level, 'theme': theme},
            ),
            child: const Text('Iniciar'),
          ),
        ),
      ),
      routes: {
        'game': (context) {
          game.initGame(context);
          return const Scaffold(body: Text('Partida de prueba'));
        },
      },
    ),
  );
  await tester.tap(find.text('Iniciar'));
  await tester.pumpAndSettle();
  expect(find.text('Partida de prueba'), findsOneWidget);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const themes = ['videogames', 'animals', 'space'];
  const cardCounts = {'easy': 16, 'medium': 24, 'hard': 30};
  const columns = {'easy': 4, 'medium': 6, 'hard': 6};

  group('Generación del tablero', () {
    for (final theme in themes) {
      for (final entry in cardCounts.entries) {
        final level = entry.key;
        final count = entry.value;

        testWidgets('$theme / $level: tablero y parejas válidos', (
          tester,
        ) async {
          final game = GameLogic();
          await initializeGame(tester, game, level, theme);

          final path = 'assets/images/$theme';
          expect(game.cardCount, count);
          expect(game.axiCount, columns[level]);
          expect(game.cardList, hasLength(count));
          expect(game.cardsImg, hasLength(count));
          expect(game.hiddenCard, '$path/back.png');
          expect(game.cardsImg, everyElement(game.hiddenCard));
          expect(game.matchCheck, isEmpty);

          final validCards = List.generate(
            8,
            (i) => '$path/card_${i + 1}.png',
          );
          final frequencies = <String, int>{};
          for (final card in game.cardList) {
            expect(validCards, contains(card));
            frequencies.update(card, (n) => n + 1, ifAbsent: () => 1);
          }

          expect(frequencies, hasLength(8));
          expect(frequencies.values.every((n) => n > 0 && n.isEven), isTrue);
          expect(frequencies.values.fold<int>(0, (a, n) => a + n ~/ 2),
              count ~/ 2);
        });
      }
    }

    testWidgets('Reiniciar limpia las cartas y selecciones anteriores', (
      tester,
    ) async {
      final game = GameLogic();
      await initializeGame(tester, game, 'hard', 'animals');
      game.cardsImg![0] = game.cardList[0];
      game.matchCheck.add({0: game.cardList[0]});

      await initializeGame(tester, game, 'easy', 'space');
      expect(game.cardCount, 16);
      expect(game.cardList, hasLength(16));
      expect(game.hiddenCard, 'assets/images/space/back.png');
      expect(game.cardsImg, hasLength(16));
      expect(game.cardsImg, everyElement(game.hiddenCard));
      expect(game.cardList, everyElement(startsWith('assets/images/space/')));
      expect(game.matchCheck, isEmpty);
    });
  });

  test('Los 27 PNG y el sonido están disponibles como assets', () async {
    for (final theme in themes) {
      final path = 'assets/images/$theme';
      final names = [
        'back.png',
        ...List.generate(8, (i) => 'card_${i + 1}.png')
      ];
      for (final name in names) {
        final data = await rootBundle.load('$path/$name');
        expect(data.lengthInBytes, greaterThan(0));
      }
    }
    final audio = await rootBundle.load('assets/sounds/match.wav');
    expect(audio.lengthInBytes, greaterThan(0));
  });

  group('Almacenamiento del récord', () {
    SharedPreferencesAsyncPlatform? originalPlatform;

    setUp(() {
      originalPlatform = SharedPreferencesAsyncPlatform.instance;
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
    });

    tearDown(() {
      SharedPreferencesAsyncPlatform.instance = originalPlatform;
    });

    test('Cada dificultad empieza con cero', () async {
      expect(await ScoreStorage().getAllHighScores(),
          {'easy': 0, 'medium': 0, 'hard': 0});
    });

    test('Persiste los récords entre instancias', () async {
      expect(await ScoreStorage().saveIfRecord('easy', 800), isTrue);
      expect(await ScoreStorage().getHighScore('easy'), 800);
    });

    test('Un récord de otra dificultad es independiente', () async {
      final storage = ScoreStorage();
      await storage.saveIfRecord('hard', 1500);
      expect(await storage.saveIfRecord('easy', 800), isTrue);
      expect(await storage.saveIfRecord('medium', 1200), isTrue);
      expect(await storage.getAllHighScores(),
          {'easy': 800, 'medium': 1200, 'hard': 1500});
    });

    test('Igualar o bajar un récord no lo sustituye', () async {
      final storage = ScoreStorage();
      expect(await storage.saveIfRecord('medium', 600), isTrue);
      expect(await storage.saveIfRecord('medium', 600), isFalse);
      expect(await storage.saveIfRecord('medium', 500), isFalse);
      expect(await storage.getHighScore('medium'), 600);
      expect(await storage.saveIfRecord('medium', 700), isTrue);
      expect(await storage.getHighScore('medium'), 700);
    });

    test('Una puntuación cero no constituye un récord', () async {
      expect(await ScoreStorage().saveIfRecord('easy', 0), isFalse);
    });

    test('Una dificultad inválida no crea claves', () async {
      await expectLater(
          ScoreStorage().getHighScore('unknown'), throwsArgumentError);
    });
  });
}
