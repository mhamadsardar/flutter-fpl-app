# FCBazian FPL — Flutter app

A big Fantasy Premier League app made with **Flutter and Dart** for kaka.
Deep-green "Matchday" look with volt lime, easy to read on iPhone.

## Pages
- **Team** — deadline countdown, enter your FPL team ID (no password, ever),
  your pitch lineup when picks can be loaded, otherwise Best XI.
- **Live** — matches, scores, Bonus & DefCon explained, top points.
- **Tips** — top picks, captain picks, budget picks, avoid/fitness list.
- **Best XI** — recommended XI + bench, captain/vice, reasons. Tries
  3-4-3, 3-5-2, 4-4-2, 4-3-3, 5-4-1; max 3 players from one club.
- **Players** — search + GKP/DEF/MID/FWD filter; tap a player for details.
- **More** — price rises/falls, most transferred in, fixtures with
  difficulty, English / Kurdish Sorani (RTL) toggle, about.

## Run it (on a computer with Flutter)
```bash
flutter pub get
flutter run -d chrome
```

## Build for web
```bash
flutter build web --release --web-resources-cdn
```
Output is in `build/web`. CanvasKit loads from Google's CDN, so the local
`canvaskit/` folder can be removed for hosting (see `build/web-hostable`
in the delivered build).

## Project structure
```
lib/
  main.dart          app, theme, bottom navigation, refresh logic
  models.dart        Player, Club, Gameweek, Fixture, FplData + scoring
  data_service.dart  live API try + snapshot fallback
  pages.dart         Team, Live, Tips, Best XI, Players, More
  widgets.dart       player row, pitch, player detail sheet
  l10n.dart          English / Kurdish Sorani labels
assets/
  snapshot.json      real FPL data saved at build time (see below)
web/                 web entry files
```

## Data — honest note
Data comes from the public FPL API:
`https://fantasy.premierleague.com/api/` (bootstrap-static, fixtures,
entry picks). That API sends **no CORS headers**, so browsers usually
block direct live fetch. The app therefore:
1. shows `assets/snapshot.json` immediately (real players, prices,
   fixtures and deadline saved when this build was made),
2. tries the live API in the background and swaps to live data if the
   browser allows it,
3. always labels the data date/time on the Team page.

On Android/iOS builds there is no CORS block, so live fetch works there.
To refresh the snapshot, re-download bootstrap-static + fixtures, trim to
the fields in `models.dart`, and replace `assets/snapshot.json`.

Picks for a gameweek are public only after its deadline. Money fields are
in tenths: `159` means £15.9m. Never enter an FPL password in this app.
