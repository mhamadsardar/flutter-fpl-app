// Shared small widgets: player row, section title, pitch.
import 'package:material_ui/material_ui.dart';

import 'models.dart';

const volt = Color(0xFFC6F135);
const deepGreen = Color(0xFF06281D);
const pitchGreen = Color(0xFF0B6B3A);

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w800,
        color: volt,
      ),
    ),
  );
}

class PlayerAvatar extends StatelessWidget {
  final Player player;
  final double size;
  const PlayerAvatar(this.player, {super.key, this.size = 44});
  @override
  Widget build(BuildContext context) {
    if (player.photoUrl.isEmpty) {
      return CircleAvatar(
        radius: size / 2,
        backgroundColor: Colors.white24,
        child: const Icon(Icons.person, color: Colors.white),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        player.photoUrl,
        width: size,
        height: size * 1.15,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => CircleAvatar(
          radius: size / 2,
          backgroundColor: Colors.white24,
          child: const Icon(Icons.person, color: Colors.white),
        ),
      ),
    );
  }
}

class PlayerRow extends StatelessWidget {
  final FplData data;
  final Player player;
  final String? trailing;
  final String? subtitle;
  const PlayerRow(
    this.data,
    this.player, {
    super.key,
    this.trailing,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final club = data.club(player.team);
    final (_, next) = data.nextFixture(player.team);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: PlayerAvatar(player),
        title: Row(
          children: [
            Flexible(
              child: Text(
                player.name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 6),
            Image.network(
              club.badgeUrl,
              width: 18,
              height: 18,
              errorBuilder: (_, _, _) => const SizedBox(width: 18),
            ),
          ],
        ),
        subtitle: Text(
          subtitle ??
              '${player.position} · ${club.shortName} · Next $next · Form ${player.form.toStringAsFixed(1)} · ${player.owned.toStringAsFixed(1)}% owned'
                  '${player.available ? '' : ' · ${player.statusText}'}',
        ),
        trailing: Text(
          trailing ?? player.price,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 15,
            color: volt,
          ),
        ),
        onTap: () => showPlayerSheet(context, data, player),
      ),
    );
  }
}

void showPlayerSheet(BuildContext context, FplData data, Player p) {
  final club = data.club(p.team);
  final (_, next) = data.nextFixture(p.team);
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PlayerAvatar(p, size: 84),
          const SizedBox(height: 10),
          Text(
            '${p.firstName} ${p.secondName}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          Text('${p.position} · ${club.name} · ${p.price} · ${p.statusText}'),
          if (p.news.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(p.news, textAlign: TextAlign.center),
            ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              Chip(label: Text('Form ${p.form.toStringAsFixed(1)}')),
              Chip(label: Text('Next $next')),
              Chip(label: Text('Points ${p.totalPoints}')),
              Chip(label: Text('Goals ${p.goals}')),
              Chip(label: Text('Assists ${p.assists}')),
              Chip(label: Text('Clean sheets ${p.cleanSheets}')),
              Chip(label: Text('Bonus ${p.bonus}')),
              Chip(label: Text('DefCon ${p.defCon}')),
              Chip(label: Text('${p.owned.toStringAsFixed(1)}% owned')),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ),
    ),
  );
}

/// A simple football pitch with rows of players (GKP / DEF / MID / FWD).
class Pitch extends StatelessWidget {
  final FplData data;
  final List<Player> xi;
  final int? captainId, viceId;
  const Pitch(this.data, this.xi, {super.key, this.captainId, this.viceId});

  @override
  Widget build(BuildContext context) {
    final rows = <int, List<Player>>{1: [], 2: [], 3: [], 4: []};
    for (final p in xi) {
      rows[p.type]?.add(p);
    }
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        color: pitchGreen,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white38, width: 2),
      ),
      child: Column(
        children: [
          for (final type in [1, 2, 3, 4])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final p in rows[type]!)
                    _PitchPlayer(
                      data,
                      p,
                      badge: p.id == captainId
                          ? 'C'
                          : p.id == viceId
                          ? 'V'
                          : null,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PitchPlayer extends StatelessWidget {
  final FplData data;
  final Player player;
  final String? badge;
  const _PitchPlayer(this.data, this.player, {this.badge});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => showPlayerSheet(context, data, player),
      child: SizedBox(
        width: 72,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                PlayerAvatar(player, size: 46),
                if (badge != null)
                  Positioned(
                    right: -6,
                    top: -6,
                    child: CircleAvatar(
                      radius: 11,
                      backgroundColor: volt,
                      child: Text(
                        badge!,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                player.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '${data.club(player.team).shortName} · ${player.price}',
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

String fmtDateTime(DateTime t) {
  final l = t.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${l.year}-${two(l.month)}-${two(l.day)} ${two(l.hour)}:${two(l.minute)}';
}

String fmtCountdown(DateTime deadline) {
  final diff = deadline.difference(DateTime.now());
  if (diff.isNegative) return 'Deadline passed';
  final d = diff.inDays, h = diff.inHours % 24, m = diff.inMinutes % 60;
  if (d > 0) return '${d}d ${h}h ${m}m';
  if (h > 0) return '${h}h ${m}m';
  return '${m}m';
}
