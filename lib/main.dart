// FCBazian FPL app, made with Flutter and Dart.
// Start reading here: main() -> FplApp -> HomePage -> pages in pages.dart.
import 'package:material_ui/material_ui.dart';

import 'data_service.dart';
import 'l10n.dart';
import 'models.dart';
import 'pages.dart';
import 'widgets.dart';

void main() => runApp(const FplApp());

class FplApp extends StatelessWidget {
  const FplApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FCBazian FPL',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF04150F),
        colorScheme: ColorScheme.fromSeed(
          seedColor: volt,
          brightness: Brightness.dark,
          primary: volt,
          surface: const Color(0xFF0A2E21),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF0A2E21),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: deepGreen,
          indicatorColor: volt,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final service = DataService();
  FplData? data;
  int tab = 0;
  bool sorani = false;
  bool refreshing = false;
  int? teamId;
  Map<String, dynamic>? picks;
  String? picksNote;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final snapshot = await service.loadSnapshot();
    if (!mounted) return;
    setState(() => data = snapshot);
    _refreshLive();
  }

  Future<void> _refreshLive() async {
    setState(() => refreshing = true);
    final live = await service.tryLive();
    if (!mounted) return;
    setState(() {
      refreshing = false;
      if (live != null) data = live;
    });
    if (teamId != null) _loadPicks(teamId!);
  }

  Future<void> _loadPicks(int id) async {
    final d = data;
    if (d == null) return;
    setState(() {
      teamId = id;
      picksNote = 'Loading your team...';
    });
    // Picks are public after a deadline: try current GW, then last GW.
    var result = await service.tryEntryPicks(id, d.currentGw.id);
    result ??= await service.tryEntryPicks(id, d.currentGw.id - 1);
    if (!mounted) return;
    setState(() {
      picks = result;
      picksNote = result == null
          ? 'Could not load team $id here. The FPL API blocks browser fetch (no CORS), or picks are not public yet. Best XI below still works. No password is ever needed.'
          : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L(sorani);
    final d = data;
    return Directionality(
      textDirection: sorani ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: deepGreen,
          title: const Text(
            'FCBazian FPL',
            style: TextStyle(fontWeight: FontWeight.w900, color: volt),
          ),
          actions: [
            if (refreshing)
              const Padding(
                padding: EdgeInsets.all(14),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else
              IconButton(
                tooltip: l.refresh,
                icon: const Icon(Icons.refresh),
                onPressed: _refreshLive,
              ),
          ],
        ),
        body: d == null
            ? const Center(child: CircularProgressIndicator())
            : IndexedStack(
                index: tab,
                children: [
                  TeamPage(
                    d,
                    l,
                    teamId: teamId,
                    picks: picks,
                    picksNote: picksNote,
                    onSaveId: _loadPicks,
                  ),
                  LivePage(d, l),
                  TipsPage(d, l),
                  BestXiPage(d, l),
                  PlayersPage(d, l),
                  MorePage(
                    d,
                    l,
                    sorani: sorani,
                    onLanguage: (v) => setState(() => sorani = v),
                  ),
                ],
              ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.groups),
              label: l.team,
            ),
            NavigationDestination(
              icon: const Icon(Icons.live_tv),
              label: l.live,
            ),
            NavigationDestination(
              icon: const Icon(Icons.lightbulb),
              label: l.tips,
            ),
            NavigationDestination(
              icon: const Icon(Icons.sports_soccer),
              label: l.bestXi,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_search),
              label: l.players,
            ),
            NavigationDestination(
              icon: const Icon(Icons.more_horiz),
              label: l.more,
            ),
          ],
        ),
      ),
    );
  }
}
