import 'dart:math';

const minPlayers = 3;
const maxPlayers = 8;

/// Picks one player to be the impostor.
String pickImpostor(List<String> playerIds, {Random? random}) {
  if (playerIds.length < minPlayers) {
    throw ArgumentError('The game needs at least $minPlayers players');
  }
  return playerIds[(random ?? Random()).nextInt(playerIds.length)];
}

/// The player with the most votes, or null if nobody voted or the top is tied.
String? mostVoted(Iterable<String> votes) {
  final counts = <String, int>{};
  for (final player in votes) {
    counts[player] = (counts[player] ?? 0) + 1;
  }
  if (counts.isEmpty) return null;

  final highest = counts.values.reduce(max);
  final top = counts.keys.where((player) => counts[player] == highest);
  return top.length == 1 ? top.single : null;
}

/// 'crewmate', 'impostor', or null while the game is still going.
String? winner({required int crewmatesAlive, required bool impostorAlive}) {
  if (!impostorAlive) return 'crewmate';
  if (crewmatesAlive <= 1) return 'impostor';
  return null;
}
