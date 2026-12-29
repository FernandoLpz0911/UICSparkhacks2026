import 'dart:math';

import 'package:app/game_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('pickImpostor', () {
    test('everyone can be picked', () {
      final random = Random(1);
      final picked = {
        for (var i = 0; i < 100; i++) pickImpostor(['a', 'b', 'c'], random: random),
      };
      expect(picked, {'a', 'b', 'c'});
    });

    test('needs three players', () {
      expect(() => pickImpostor(['a', 'b']), throwsArgumentError);
    });
  });

  group('mostVoted', () {
    test('returns the player with the most votes', () {
      expect(mostVoted(['a', 'b', 'b', 'c']), 'b');
    });

    test('nobody goes out on a tie or with no votes', () {
      expect(mostVoted(['a', 'b', 'b', 'a', 'c']), isNull);
      expect(mostVoted([]), isNull);
    });
  });

  group('winner', () {
    test('crewmates win once the impostor is out', () {
      expect(winner(crewmatesAlive: 2, impostorAlive: false), 'crewmate');
    });

    test('the impostor wins with one crewmate left', () {
      expect(winner(crewmatesAlive: 1, impostorAlive: true), 'impostor');
    });

    test('the game goes on otherwise', () {
      expect(winner(crewmatesAlive: 2, impostorAlive: true), isNull);
    });
  });
}
