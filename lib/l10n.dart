// Very small English / Kurdish Sorani labels for the main words.
// Player and club names stay in English, like the real FPL app.

class L {
  final bool sorani;
  const L(this.sorani);

  String get team => sorani ? 'تیمەکەم' : 'Team';
  String get live => sorani ? 'زیندوو' : 'Live';
  String get tips => sorani ? 'ئامۆژگاری' : 'Tips';
  String get bestXi => sorani ? 'باشترین ١١' : 'Best XI';
  String get players => sorani ? 'یاریزانەکان' : 'Players';
  String get more => sorani ? 'زیاتر' : 'More';
  String get prices => sorani ? 'نرخەکان' : 'Prices';
  String get fixtures => sorani ? 'یارییەکان' : 'Fixtures';
  String get deadline => sorani ? 'کۆتایی کات' : 'Deadline';
  String get search => sorani ? 'گەڕان بە ناو...' : 'Search player...';
  String get captain => sorani ? 'کاپتن' : 'Captain';
  String get refresh => sorani ? 'نوێکردنەوە' : 'Refresh';
  String get dataFrom => sorani ? 'داتاکان لە' : 'Data from';
  String get liveData => sorani ? 'داتای زیندوو' : 'Live data';
  String get enterTeamId =>
      sorani ? 'ژمارەی تیمەکەت بنووسە' : 'Enter your FPL team ID';
  String get save => sorani ? 'پاشەکەوت' : 'Save';
  String get settings => sorani ? 'ڕێکخستنەکان' : 'Settings';
  String get language => sorani ? 'زمان' : 'Language';
}
