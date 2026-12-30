# Plot Twist

<img src="app/assets/titlescreen.gif" alt="Plot Twist title screen" width="340">

A party game for 3 to 8 people. Everyone gets the same secret genre except one impostor, who gets a different one. You each have a minute to write a line of the story, then a minute to talk about who does not fit, and then you vote.

If the group votes out the impostor, the group wins. If only the impostor and one other player are left, the impostor wins.

We made this at SparkHacks 2026 for the Narrative Storytelling track. The team was Fernando Lopez, Althea Grace Amal, Connie Kim, Joseph Abhilash and Fawaz Bello.

## Where it stands

The game cannot be played from start to finish yet. The app opens and you can look at the lobby, the tutorial, the loading screen, the genre screens and the voting screen. A tied vote opens a reaction game, and the slowest player is voted out unless that is a tie too. The writing and waiting screens are built too, but nothing opens them yet.

The Firebase code for lobbies, roles, votes and rounds is written, and so is the Gemini code, but the screens still show sample names instead of real players.

## Finding your way around

The app is Flutter and lives in `app/lib`. Screens are in `screens`, Firebase and Gemini are in `services`, and the rules for picking an impostor, counting votes and ending the game are in `game_rules.dart`.

## Running it

You need [Flutter](https://docs.flutter.dev/get-started/install) and a [Gemini API key](https://aistudio.google.com/apikey).

Put the key in `app/.env`:

```
GEMINI_API_KEY=your-key-here
```

Then:

```bash
cd app
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

`flutter test` runs the tests.
