// Data service: try the live FPL API first, fall back to the snapshot.
//
// Important honest note: fantasy.premierleague.com does not send CORS
// headers, so a browser will usually block direct live fetch. That is why
// the app ships assets/snapshot.json (real data saved at build time) and
// always shows the data date/time. On Android/iOS builds live fetch works.
import 'dart:convert';
// ignore: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;

import 'package:flutter/services.dart' show rootBundle;

import 'models.dart';

class DataService {
  static const api = 'https://fantasy.premierleague.com/api';

  Future<String> _get(String url) =>
      html.HttpRequest.getString(url).timeout(const Duration(seconds: 12));

  /// Load snapshot immediately, then try live and return live if it works.
  Future<FplData> loadSnapshot() async {
    final text = await rootBundle.loadString('assets/snapshot.json');
    return FplData.fromSnapshot(jsonDecode(text) as Map<String, dynamic>);
  }

  Future<FplData?> tryLive() async {
    try {
      final boot = jsonDecode(
        await _get('$api/bootstrap-static/'),
      ) as Map<String, dynamic>;
      final fixtures = jsonDecode(await _get('$api/fixtures/')) as List;
      return FplData.fromLive(boot, fixtures);
    } catch (_) {
      return null; // Browser CORS or no internet: keep the snapshot.
    }
  }

  /// A manager's picks for a gameweek. Only public after the deadline.
  /// Returns null when the browser blocks it or the ID is wrong.
  Future<Map<String, dynamic>?> tryEntryPicks(int teamId, int gw) async {
    try {
      final text = await _get('$api/entry/$teamId/event/$gw/picks/');
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> tryEntry(int teamId) async {
    try {
      final text = await _get('$api/entry/$teamId/');
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}
