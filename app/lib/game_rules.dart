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

/// Everyone tied for the most votes. Empty when nobody voted.
/// One name means a clear result; more than one means a tie to break.
List<String> topVoted(Iterable<String> votes) {
  final counts = <String, int>{};
  for (final player in votes) {
    counts[player] = (counts[player] ?? 0) + 1;
  }
  if (counts.isEmpty) return const [];

  final highest = counts.values.reduce(max);
  return counts.keys.where((player) => counts[player] == highest).toList();
}

/// Breaks a tie with a reaction round. [reactionMs] maps each tied player to
/// their reaction time in milliseconds; the slowest to tap is voted out.
/// Returns null when the slowest time is shared, so nobody goes out.
String? slowestReaction(Map<String, int> reactionMs) {
  if (reactionMs.isEmpty) return null;

  final slowest = reactionMs.values.reduce(max);
  final out = reactionMs.keys.where((player) => reactionMs[player] == slowest);
  return out.length == 1 ? out.single : null;
}
