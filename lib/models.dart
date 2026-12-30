// Simple data models for the FPL app.
// Money from the FPL API is in tenths: 159 means £15.9m.

double _d(dynamic v) => double.tryParse('${v ?? 0}') ?? 0;
int _i(dynamic v) => (v is num) ? v.toInt() : int.tryParse('${v ?? 0}') ?? 0;

class Player {
  final int id, team, type, cost, totalPoints, eventPoints, minutes, starts;
  final int goals, assists, cleanSheets, bonus, defCon, costChange;
  final int transfersIn, transfersOut;
  final String name, firstName, secondName, status, news, photo;
  final double form, epNext, epThis, owned, pointsPerGame;
  final int? chanceNext, chanceThis;

  Player.fromJson(Map<String, dynamic> j)
    : id = _i(j['id']),
      team = _i(j['team']),
      type = _i(j['element_type']),
      cost = _i(j['now_cost']),
      totalPoints = _i(j['total_points']),
      eventPoints = _i(j['event_points']),
      minutes = _i(j['minutes']),
      starts = _i(j['starts']),
      goals = _i(j['goals_scored']),
      assists = _i(j['assists']),
      cleanSheets = _i(j['clean_sheets']),
      bonus = _i(j['bonus']),
      defCon = _i(j['defensive_contribution']),
      costChange = _i(j['cost_change_event']),
      transfersIn = _i(j['transfers_in_event']),
      transfersOut = _i(j['transfers_out_event']),
      name = '${j['web_name'] ?? ''}',
      firstName = '${j['first_name'] ?? ''}',
      secondName = '${j['second_name'] ?? ''}',
      status = '${j['status'] ?? 'a'}',
      news = '${j['news'] ?? ''}',
      photo = '${j['photo'] ?? ''}',
      form = _d(j['form']),
      epNext = _d(j['ep_next']),
      epThis = _d(j['ep_this']),
      owned = _d(j['selected_by_percent']),
      pointsPerGame = _d(j['points_per_game']),
      chanceNext = j['chance_of_playing_next_round'] == null
          ? null
          : _i(j['chance_of_playing_next_round']),
      chanceThis = j['chance_of_playing_this_round'] == null
          ? null
          : _i(j['chance_of_playing_this_round']);

  String get price => '£${(cost / 10).toStringAsFixed(1)}m';
  String get position => ['?', 'GKP', 'DEF', 'MID', 'FWD'][type.clamp(0, 4)];
  bool get available => status == 'a';
  String get statusText => switch (status) {
    'a' => 'Fit',
    'd' => 'Doubtful ${chanceNext ?? chanceThis ?? ''}%',
    'i' => 'Injured',
    's' => 'Suspended',
    'u' => 'Unavailable',
    _ => status,
  };
  String get photoUrl {
    final code = photo.replaceAll('.jpg', '').replaceAll('.png', '');
    return code.isEmpty
        ? ''
        : 'https://resources.premierleague.com/premierleague/photos/players/110x140/p$code.png';
  }
}

class Club {
  final int id, code, strength;
  final String name, shortName;
  Club.fromJson(Map<String, dynamic> j)
    : id = _i(j['id']),
      code = _i(j['code']),
      strength = _i(j['strength']),
      name = '${j['name'] ?? ''}',
      shortName = '${j['short_name'] ?? ''}';
  String get badgeUrl =>
      'https://resources.premierleague.com/premierleague/badges/70/t$code.png';
}

class Gameweek {
  final int id, averageScore, highestScore;
  final String name;
  final DateTime deadline;
  final bool finished, isCurrent, isNext;
  Gameweek.fromJson(Map<String, dynamic> j)
    : id = _i(j['id']),
      averageScore = _i(j['average_entry_score']),
      highestScore = _i(j['highest_score']),
      name = '${j['name'] ?? ''}',
      deadline = DateTime.tryParse('${j['deadline_time']}') ?? DateTime.now(),
      finished = j['finished'] == true,
      isCurrent = j['is_current'] == true,
      isNext = j['is_next'] == true;
}

class Fixture {
  final int id, event, home, away, homeDiff, awayDiff, minutes;
  final DateTime? kickoff;
  final bool finished, started;
  final int? homeScore, awayScore;
  Fixture.fromJson(Map<String, dynamic> j)
    : id = _i(j['id']),
      event = _i(j['event']),
      home = _i(j['team_h']),
      away = _i(j['team_a']),
      homeDiff = _i(j['team_h_difficulty']),
      awayDiff = _i(j['team_a_difficulty']),
      minutes = _i(j['minutes']),
      kickoff = DateTime.tryParse('${j['kickoff_time']}'),
      finished = j['finished'] == true,
      started = j['started'] == true,
      homeScore = j['team_h_score'] == null ? null : _i(j['team_h_score']),
      awayScore = j['team_a_score'] == null ? null : _i(j['team_a_score']);
}

/// All data the app needs, from live API or from the saved snapshot.
class FplData {
  final List<Player> players;
  final List<Club> clubs;
  final List<Gameweek> gameweeks;
  final List<Fixture> fixtures;
  final DateTime fetchedAt;
  final bool isLive;

  FplData({
    required this.players,
    required this.clubs,
    required this.gameweeks,
    required this.fixtures,
    required this.fetchedAt,
    required this.isLive,
  });

  factory FplData.fromSnapshot(Map<String, dynamic> j) => FplData(
    players: [
      for (final p in j['players'] as List)
        Player.fromJson(Map<String, dynamic>.from(p as Map)),
    ],
    clubs: [
      for (final c in j['teams'] as List)
        Club.fromJson(Map<String, dynamic>.from(c as Map)),
    ],
    gameweeks: [
      for (final e in j['events'] as List)
        Gameweek.fromJson(Map<String, dynamic>.from(e as Map)),
    ],
    fixtures: [
      for (final f in j['fixtures'] as List)
        Fixture.fromJson(Map<String, dynamic>.from(f as Map)),
    ],
    fetchedAt: DateTime.tryParse('${j['fetched_at']}') ?? DateTime.now(),
    isLive: false,
  );

  factory FplData.fromLive(Map<String, dynamic> boot, List<dynamic> fixtures) =>
      FplData(
        players: [
          for (final p in boot['elements'] as List)
            Player.fromJson(Map<String, dynamic>.from(p as Map)),
        ],
        clubs: [
          for (final c in boot['teams'] as List)
            Club.fromJson(Map<String, dynamic>.from(c as Map)),
        ],
        gameweeks: [
          for (final e in boot['events'] as List)
            Gameweek.fromJson(Map<String, dynamic>.from(e as Map)),
        ],
        fixtures: [
          for (final f in fixtures)
            Fixture.fromJson(Map<String, dynamic>.from(f as Map)),
        ],
        fetchedAt: DateTime.now(),
        isLive: true,
      );

  Club club(int id) => clubs.firstWhere(
    (c) => c.id == id,
    orElse: () => Club.fromJson({'id': id, 'name': '?', 'short_name': '?'}),
  );
  Player? player(int id) {
    for (final p in players) {
      if (p.id == id) return p;
    }
    return null;
  }

  Gameweek get nextGw => gameweeks.firstWhere(
    (g) => g.isNext,
    orElse: () =>
        gameweeks.firstWhere((g) => !g.finished, orElse: () => gameweeks.last),
  );
  Gameweek get currentGw =>
      gameweeks.firstWhere((g) => g.isCurrent, orElse: () => nextGw);

  List<Fixture> fixturesFor(int gw) =>
      fixtures.where((f) => f.event == gw).toList()..sort(
        (a, b) => (a.kickoff ?? DateTime(2100)).compareTo(
          b.kickoff ?? DateTime(2100),
        ),
      );

  /// Next fixture difficulty (1 easy - 5 hard) and label like "COV (A)".
  (int, String) nextFixture(int clubId, {int fromGw = 0}) {
    final start = fromGw == 0 ? nextGw.id : fromGw;
    for (final f in fixturesFor(start)) {
      if (f.home == clubId)
        return (f.homeDiff, '${club(f.away).shortName} (H)');
      if (f.away == clubId)
        return (f.awayDiff, '${club(f.home).shortName} (A)');
    }
    return (3, '—');
  }

  /// Simple score for Tips / Best XI: expected points + form, easier
  /// fixture helps, injury doubt hurts.
  double score(Player p) {
    final (diff, _) = nextFixture(p.team);
    var s = p.epNext + p.form * 0.7 + (3 - diff) * 0.5;
    if (!p.available) s -= 4;
    final chance = p.chanceNext;
    if (chance != null && chance < 100) s -= (100 - chance) / 25;
    return s;
  }
}
