import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_wordle/data/storage.dart';
import 'package:flutter_wordle/data/word_repository.dart';
import 'package:flutter_wordle/game/game_controller.dart';
import 'package:flutter_wordle/game/game_logic.dart';

void enter(GameController game, String word) {
  for (final c in word.split('')) {
    game.type(c);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('every length accepts a full set of common guesses', () async {
    final words = WordRepository.instance;
    // These were rejected before the guess lists were filled out
    const samples = {
      4: ['game', 'word', 'yarn', 'quiz'],
      5: ['crane', 'slate', 'pizza', 'jumpy'],
      6: ['planet', 'garden', 'bridge', 'jungle', 'yellow', 'zipper'],
    };
    for (final entry in samples.entries) {
      final dictionary = await words.dictionary(entry.key);
      expect(dictionary.length, greaterThan(5000));
      for (final w in entry.value) {
        expect(dictionary, contains(w), reason: w);
      }
      // Every possible answer must be a valid guess
      expect(dictionary.containsAll(await words.answers(entry.key)), isTrue);
    }
  });

  test('a daily finished but never scored is scored when reopened', () async {
    final day = DateTime(2026, 10, 22);
    final target = dailyWord(
      await WordRepository.instance.dailySchedule(),
      day,
    );
    // The app closed while the winning row was flipping
    await Storage.instance.saveDailyGuesses(dateKey(day), [target]);

    final game = GameController(dailyDate: day);
    GameResult? result;
    game.onFinished = (r) => result = r;
    await game.start();

    expect(game.status, GameStatus.won);
    expect(result?.restored, isFalse);
    expect(result?.pointsEarned, greaterThan(0));
    expect(await Storage.instance.dailyResult(dateKey(day)), 1);
    expect((await Storage.instance.stats(target.length)).wins, 1);
  });

  test('closing the game while a row flips does not throw', () async {
    final game = GameController(dailyDate: DateTime(2026, 10, 23));
    await game.start();
    var finished = false;
    game.onFinished = (_) => finished = true;
    enter(game, game.target);
    final pending = game.submit();
    game.dispose();
    await pending;

    // The win still counts, but the closed screen is not called back
    expect(game.status, GameStatus.won);
    expect(finished, isFalse);
    expect(
      await Storage.instance.dailyResult(dateKey(DateTime(2026, 10, 23))),
      1,
    );
  });

  test('high contrast shares orange and blue squares', () {
    final text = shareText(
      guesses: ['cigar', 'crane'],
      target: 'crane',
      wordLength: 5,
      maxAttempts: 6,
      won: true,
      hardMode: false,
      highContrast: true,
    );
    expect(text, contains('🟧⬛⬛🟦🟦'));
    expect(text, contains('🟧🟧🟧🟧🟧'));
    expect(text, isNot(contains('🟩')));
  });
}
