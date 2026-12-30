// All pages of the app. Each page is one simple widget.
import 'package:material_ui/material_ui.dart';

import 'l10n.dart';
import 'models.dart';
import 'widgets.dart';

List<Player> _sorted(
  FplData d,
  Iterable<Player> ps,
  double Function(Player) key,
) {
  final list = ps.toList()..sort((a, b) => key(b).compareTo(key(a)));
  return list;
}

/// Pick a strong XI: try 4 formations, max 3 from one club, budget £100m
/// for the whole 15-man squad is checked loosely (XI + cheap bench).
({
  List<Player> xi,
  List<Player> bench,
  Player captain,
  Player vice,
  String formation,
  double cost,
})
bestXi(FplData d) {
  final pool = _sorted(d, d.players.where((p) => p.available), d.score);
  List<Player>? best;
  var bestScore = -1.0;
  var bestFormation = '';
  for (final (defs, mids, fwds) in [
    (3, 4, 3),
    (3, 5, 2),
    (4, 4, 2),
    (4, 3, 3),
    (5, 4, 1),
  ]) {
    final need = {1: 1, 2: defs, 3: mids, 4: fwds};
    final picked = <Player>[];
    final clubCount = <int, int>{};
    for (final p in pool) {
      if ((need[p.type] ?? 0) <= 0) continue;
      if ((clubCount[p.team] ?? 0) >= 3) continue;
      // Keep money for the rest: skip very expensive if budget tight.
      final spent = picked.fold(0, (s, x) => s + x.cost);
      final left = need.values.fold(0, (s, x) => s + x);
      if (spent + p.cost + (left - 1) * 40 > 1000) continue;
      picked.add(p);
      need[p.type] = need[p.type]! - 1;
      clubCount[p.team] = (clubCount[p.team] ?? 0) + 1;
      if (picked.length == 11) break;
    }
    if (picked.length < 11) continue;
    final s = picked.fold(0.0, (sum, p) => sum + d.score(p));
    if (s > bestScore) {
      bestScore = s;
      best = picked;
      bestFormation = '$defs-$mids-$fwds';
    }
  }
  final xi = best ?? pool.take(11).toList();
  final xiIds = xi.map((p) => p.id).toSet();
  final benchPool = _sorted(
    d,
    d.players.where((p) => p.available && !xiIds.contains(p.id)),
    (p) => d.score(p) - p.cost / 50,
  );
  final bench = <Player>[];
  for (final type in [1, 2, 3, 4]) {
    final c = benchPool.where((p) => p.type == type).firstOrNull;
    if (c != null && bench.length < 4) bench.add(c);
  }
  final byScore = _sorted(d, xi, d.score);
  return (
    xi: xi,
    bench: bench,
    captain: byScore.first,
    vice: byScore[1],
    formation: bestFormation,
    cost: xi.fold(0, (s, p) => s + p.cost) / 10,
  );
}

class TeamPage extends StatelessWidget {
  final FplData data;
  final L l;
  final int? teamId;
  final Map<String, dynamic>? picks;
  final String? picksNote;
  final void Function(int) onSaveId;
  const TeamPage(
    this.data,
    this.l, {
    super.key,
    required this.teamId,
    required this.picks,
    required this.picksNote,
    required this.onSaveId,
  });

  @override
  Widget build(BuildContext context) {
    final gw = data.nextGw;
    final controller = TextEditingController(text: teamId?.toString() ?? '');
    List<Player> xi = [];
    List<Player> bench = [];
    int? cap, vice;
    if (picks != null) {
      for (final raw in (picks!['picks'] as List? ?? [])) {
        final pick = Map<String, dynamic>.from(raw as Map);
        final p = data.player(pick['element'] as int);
        if (p == null) continue;
        if (pick['is_captain'] == true) cap = p.id;
        if (pick['is_vice_captain'] == true) vice = p.id;
        ((pick['position'] as int) <= 11 ? xi : bench).add(p);
      }
    }
    return ListView(
      children: [
        Card(
          margin: const EdgeInsets.all(12),
          color: deepGreen,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  'FCBazian · ${gw.name}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: volt,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${l.deadline}: ${fmtDateTime(gw.deadline)}',
                  style: const TextStyle(color: Colors.white),
                ),
                Text(
                  fmtCountdown(gw.deadline),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                Text(
                  data.isLive
                      ? l.liveData
                      : '${l.dataFrom} ${fmtDateTime(data.fetchedAt)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l.enterTeamId,
                    hintText: 'Example: 1234567',
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () {
                  final id = int.tryParse(controller.text.trim());
                  if (id != null) onSaveId(id);
                },
                child: Text(l.save),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            'No password needed. Your team ID is the number in your FPL team link. Picks are public only after the deadline.',
            style: TextStyle(fontSize: 12, color: Colors.white60),
          ),
        ),
        if (picksNote != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              picksNote!,
              style: const TextStyle(color: Colors.orangeAccent),
            ),
          ),
        if (xi.isNotEmpty) ...[
          SectionTitle(l.team),
          Pitch(data, xi, captainId: cap, viceId: vice),
          SectionTitle('Bench'),
          for (final p in bench) PlayerRow(data, p),
        ] else ...[
          SectionTitle('${l.bestXi} (${l.tips})'),
          Builder(
            builder: (_) {
              final b = bestXi(data);
              return Column(
                children: [
                  Pitch(data, b.xi, captainId: b.captain.id, viceId: b.vice.id),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Enter your team ID to load your real team when the API allows it. This is the Best XI from current form and fixtures.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}

class LivePage extends StatelessWidget {
  final FplData data;
  final L l;
  const LivePage(this.data, this.l, {super.key});
  @override
  Widget build(BuildContext context) {
    final gw = data.currentGw.id == data.nextGw.id
        ? data.nextGw
        : (data.fixturesFor(data.currentGw.id).any((f) => f.started)
              ? data.currentGw
              : data.nextGw);
    final fixtures = data.fixturesFor(gw.id);
    final topLive = _sorted(
      data,
      data.players,
      (p) => p.eventPoints.toDouble(),
    ).where((p) => p.eventPoints > 0).take(10);
    return ListView(
      children: [
        SectionTitle('${l.live} · ${gw.name}'),
        for (final f in fixtures)
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: ListTile(
              leading: Image.network(
                data.club(f.home).badgeUrl,
                width: 30,
                height: 30,
                errorBuilder: (_, _, _) => const Icon(Icons.shield),
              ),
              title: Text(
                '${data.club(f.home).name} ${f.homeScore ?? '-'} : ${f.awayScore ?? '-'} ${data.club(f.away).name}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                f.finished
                    ? 'Full time'
                    : f.started
                    ? 'Playing · ${f.minutes} min'
                    : (f.kickoff == null ? '' : fmtDateTime(f.kickoff!)),
              ),
              trailing: Image.network(
                data.club(f.away).badgeUrl,
                width: 30,
                height: 30,
                errorBuilder: (_, _, _) => const Icon(Icons.shield),
              ),
            ),
          ),
        const SectionTitle('Bonus & DefCon'),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Bonus: best 3 players in each match get 3, 2 and 1 extra points (BPS race, provisional while playing).\n'
            'DefCon: defenders get +2 at 10 defensive actions. Midfielders and forwards get +2 at 12. Goalkeepers cannot get DefCon.',
          ),
        ),
        if (topLive.isNotEmpty) ...[
          const SectionTitle('Top points last gameweek'),
          for (final p in topLive)
            PlayerRow(data, p, trailing: '${p.eventPoints} pts'),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}

class TipsPage extends StatelessWidget {
  final FplData data;
  final L l;
  const TipsPage(this.data, this.l, {super.key});
  @override
  Widget build(BuildContext context) {
    final fit = data.players.where((p) => p.available);
    final top = _sorted(data, fit, data.score).take(8);
    final captains = _sorted(data, fit, (p) => p.epNext + p.form).take(5);
    final budget = _sorted(
      data,
      fit.where((p) => p.cost <= 65),
      data.score,
    ).take(8);
    final avoid = _sorted(
      data,
      data.players.where((p) => !p.available || p.form < 2),
      (p) => p.owned,
    ).take(8);
    return ListView(
      children: [
        SectionTitle('Top picks · ${data.nextGw.name}'),
        for (final p in top) PlayerRow(data, p),
        SectionTitle('${l.captain} picks'),
        for (final p in captains)
          PlayerRow(data, p, trailing: 'xP ${p.epNext.toStringAsFixed(1)}'),
        const SectionTitle('Best budget picks under £6.5m'),
        for (final p in budget) PlayerRow(data, p),
        const SectionTitle('Avoid / check fitness'),
        for (final p in avoid)
          PlayerRow(
            data,
            p,
            subtitle:
                '${p.position} · ${data.club(p.team).shortName} · ${p.statusText}${p.news.isEmpty ? '' : ' · ${p.news}'}',
          ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class BestXiPage extends StatelessWidget {
  final FplData data;
  final L l;
  const BestXiPage(this.data, this.l, {super.key});
  @override
  Widget build(BuildContext context) {
    final b = bestXi(data);
    return ListView(
      children: [
        SectionTitle(
          '${l.bestXi} · ${b.formation} · £${b.cost.toStringAsFixed(1)}m',
        ),
        Pitch(data, b.xi, captainId: b.captain.id, viceId: b.vice.id),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          child: ListTile(
            leading: const Icon(Icons.star, color: volt),
            title: Text('${l.captain}: ${b.captain.name}'),
            subtitle: Text(
              'Vice: ${b.vice.name} · Form, expected points, next fixture and fitness. Confirm in the official FPL app before the deadline.',
            ),
          ),
        ),
        const SectionTitle('Why these players?'),
        for (final p in _sorted(data, b.xi, data.score))
          PlayerRow(
            data,
            p,
            subtitle:
                '${p.position} · ${data.club(p.team).shortName} · Form ${p.form.toStringAsFixed(1)} · xP ${p.epNext.toStringAsFixed(1)} · Next ${data.nextFixture(p.team).$2}',
          ),
        const SectionTitle('Bench'),
        for (final p in b.bench) PlayerRow(data, p),
        const SizedBox(height: 24),
      ],
    );
  }
}

class PlayersPage extends StatefulWidget {
  final FplData data;
  final L l;
  const PlayersPage(this.data, this.l, {super.key});
  @override
  State<PlayersPage> createState() => _PlayersPageState();
}

class _PlayersPageState extends State<PlayersPage> {
  String query = '';
  int type = 0; // 0 all, 1 GKP, 2 DEF, 3 MID, 4 FWD
  @override
  Widget build(BuildContext context) {
    final d = widget.data;
    var list = d.players.where(
      (p) =>
          (type == 0 || p.type == type) &&
          ('${p.name} ${p.firstName} ${p.secondName} ${d.club(p.team).name}'
              .toLowerCase()
              .contains(query.toLowerCase())),
    );
    final players = _sorted(d, list, (p) => p.totalPoints.toDouble()).take(60);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: widget.l.search,
              border: const OutlineInputBorder(),
            ),
            onChanged: (v) => setState(() => query = v),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              for (final (value, label) in [
                (0, 'All'),
                (1, 'GKP'),
                (2, 'DEF'),
                (3, 'MID'),
                (4, 'FWD'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: type == value,
                    onSelected: (_) => setState(() => type = value),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            children: [
              for (final p in players)
                PlayerRow(d, p, trailing: '${p.price}\n${p.totalPoints} pts'),
            ],
          ),
        ),
      ],
    );
  }
}

class MorePage extends StatelessWidget {
  final FplData data;
  final L l;
  final bool sorani;
  final void Function(bool) onLanguage;
  const MorePage(
    this.data,
    this.l, {
    super.key,
    required this.sorani,
    required this.onLanguage,
  });

  @override
  Widget build(BuildContext context) {
    final risers = _sorted(
      data,
      data.players.where((p) => p.costChange > 0),
      (p) => p.transfersIn.toDouble(),
    );
    final fallers = _sorted(
      data,
      data.players.where((p) => p.costChange < 0),
      (p) => p.transfersOut.toDouble(),
    );
    final closeUp = _sorted(
      data,
      data.players.where((p) => p.costChange == 0),
      (p) => (p.transfersIn - p.transfersOut).toDouble(),
    ).take(5);
    final gw = data.nextGw;
    return ListView(
      children: [
        SectionTitle(l.prices),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Price rises',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        if (risers.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No rises in this data.'),
          ),
        for (final p in risers.take(10))
          PlayerRow(data, p, trailing: '▲ ${p.price}'),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(
            'Price falls',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        if (fallers.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No falls in this data.'),
          ),
        for (final p in fallers.take(10))
          PlayerRow(data, p, trailing: '▼ ${p.price}'),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(
            'Most transferred in',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        for (final p in closeUp)
          PlayerRow(data, p, trailing: '+${p.transfersIn - p.transfersOut}'),
        SectionTitle('${l.fixtures} · ${gw.name}'),
        for (final f in data.fixturesFor(gw.id))
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: ListTile(
              title: Text(
                '${data.club(f.home).name} vs ${data.club(f.away).name}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${f.kickoff == null ? '' : fmtDateTime(f.kickoff!)} · Difficulty ${f.homeDiff} / ${f.awayDiff}',
              ),
            ),
          ),
        SectionTitle(l.settings),
        SwitchListTile(
          title: Text('${l.language}: کوردی (Sorani)'),
          subtitle: const Text('Main labels in Kurdish Sorani, right-to-left.'),
          value: sorani,
          onChanged: onLanguage,
        ),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('About this Flutter app'),
          subtitle: Text(
            'Made with Flutter and Dart for FCBazian. ${data.isLive ? l.liveData : '${l.dataFrom} ${fmtDateTime(data.fetchedAt)}'}. '
            'The FPL API blocks browser live fetch (no CORS), so the app tries live first and uses saved real data if blocked. Never enter your FPL password here.',
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
