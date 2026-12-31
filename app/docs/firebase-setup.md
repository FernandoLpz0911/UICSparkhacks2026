# Firebase setup

Plot Twist talks to the Firebase project `uicsparkhacks2026` (see
`lib/firebase_options.dart`). The game logic and the database calls in
`lib/services/firebase_firestore.dart` are written; what is left is turning on
the Firebase pieces they expect and connecting the last two screens to them.

## What to turn on in the Firebase console

1. **Firestore Database.** Create it in Native mode and pick a region. The app
   uses one top collection and four subcollections under each lobby:
   - `ServerLobby/{lobbyCode}` — one document per game (genre, phase, round,
     host, timer).
   - `ServerLobby/{lobbyCode}/Players/{userId}` — name, role, alive, ready.
   - `ServerLobby/{lobbyCode}/Texts/{userId}` — each player's written story.
   - `ServerLobby/{lobbyCode}/Votes/{voterId}` — one vote per player.
2. **Authentication.** Turn on the Email/Password provider. `AuthService` in
   `lib/services/authentication.dart` signs players in and creates accounts with
   email and password.
3. **Security rules.** The code reads and writes the collections above while
   signed in. A simple starting rule is to allow a signed-in user to read and
   write under `ServerLobby`; tighten later so a player can only write their own
   `Players`, `Texts` and `Votes` document.
4. **No composite index is needed** for the current queries. `listenToPlayers`
   streams one lobby's `Players` subcollection, which Firestore serves without a
   custom index. Add an index only if you add a query that sorts or filters on
   more than one field.

## The Gemini key (not Firebase)

The story prompts come from Google's Gemini through `google_generative_ai`
(`lib/services/gemini.dart`), read from a `.env` file with `envied`. Create a
key in Google AI Studio, put it in `app/.env`, and run
`dart run build_runner build` to generate `lib/env/env.g.dart` before the app
builds. This is a Google AI key, separate from the Firebase project.

## The two screens still to connect

The database calls exist but these screens do not call them yet:

- **Saving a story.** `lib/screens/writing.dart` has two `TODO` notes where the
  submit should call `FirestoreService().submitText(lobbyCode, userId, text)`.
  Wire the submit button to it so writing is saved.
- **Showing and tallying votes.** `lib/screens/voting.dart` draws a placeholder
  avatar and needs to list the real players from `listenToPlayers`, record a
  choice with `vote(...)`, and after voting read the results with the
  `game_rules.dart` helpers (`mostVoted`, `topVoted`) to eliminate a player with
  `eliminatePlayer(...)`.

One thing to decide first: players are keyed by an integer `userId` in the lobby
code, not by the Firebase Auth uid. Pick one id for a player and use it
everywhere (the Auth uid is the natural choice once sign-in is on), so a player's
`Players`, `Texts` and `Votes` documents line up.
