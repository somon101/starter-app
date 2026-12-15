// Данные Студии: каталог из assets/catalog.json и локальное хранилище (чаты, аккаунты, настройки).
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'brand_data.dart';

class Variant {
  Variant(Map j) : name = j['name'] ?? '', html = j['html'] ?? '', dart = j['dart'] ?? '';
  final String name, html, dart;
}

class Comp {
  Comp(Map j)
      : id = j['id'],
        title = j['title'] ?? j['id'],
        section = j['section'] ?? 'Компоненты',
        order = (j['order'] ?? 0) as num,
        about = j['about'] ?? '',
        rules = List<String>.from(j['rules'] ?? const []),
        wide = j['wide'] == true,
        phone = j['phone'] == true,
        height = ((j['height'] ?? 0) as num).toDouble(),
        files = List<String>.from(j['files'] ?? const []),
        dart = j['dart'] ?? '',
        css = j['css'] ?? '',
        variants = [for (final v in (j['variants'] as List? ?? const [])) Variant(v)];
  final String id, title, section, about, dart, css;
  final num order;
  final List<String> rules, files;
  final bool wide, phone;
  final double height;
  final List<Variant> variants;
}

class MockVersion {
  MockVersion(Map j) : name = j['name'] ?? '', file = j['file'] ?? 'index.html';
  final String name, file;
}

class Mockup {
  Mockup(Map j)
      : id = j['id'],
        title = j['title'] ?? j['id'],
        about = j['about'] ?? '',
        status = j['status'] ?? 'run',
        devices = List<String>.from(j['devices'] ?? const []),
        date = j['date'] ?? '',
        versions = [for (final v in (j['versions'] as List? ?? const [])) MockVersion(v)];
  final String id, title, about, status, date;
  final List<String> devices;
  final List<MockVersion> versions;
}

class Rule {
  Rule(Map j) : title = j['t'] ?? '', text = j['x'] ?? '', sub = List<String>.from(j['s'] ?? const []);
  final String title, text;
  final List<String> sub;
}

class RuleSection {
  RuleSection(Map j) : name = j['name'] ?? '', rules = [for (final r in (j['rules'] as List? ?? const [])) Rule(r)];
  final String name;
  final List<Rule> rules;
}

class Catalog {
  Catalog(Map j)
      : comps = [for (final c in j['components'] as List) Comp(c)]..sort((a, b) => a.order.compareTo(b.order)),
        mockups = [for (final m in j['mockups'] as List) Mockup(m)],
        rules = [for (final r in j['rules'] as List) RuleSection(r)],
        projects = List<Map>.from(j['projects'] ?? const []),
        tokens = Map<String, dynamic>.from(j['tokens'] ?? const {}),
        brand = Brand([for (final i in (j['icons'] as List? ?? const [])) BIcon.from(i)], [for (final l in (j['logos'] as List? ?? const [])) BLogo.from(l)],
            Map<String, dynamic>.from((j['tokens'] as Map?)?['color'] ?? const {}));
  final List<Comp> comps;

  /// Иконки и логотипы Студии.
  final Brand brand;
  final List<Mockup> mockups;
  final List<RuleSection> rules;
  final List<Map> projects;
  final Map<String, dynamic> tokens;

  static const sections = ['Компоненты', 'Анимации', 'Шаблоны'];
  Comp? byId(String id) => comps.where((c) => c.id == id).firstOrNull;

  static Future<Catalog> load() async => Catalog(jsonDecode(await rootBundle.loadString('assets/catalog.json')));

  /// Поиск для чата: по названию, разделу и вариантам; терпит окончания («кноп», «кнопку»).
  List<Comp> search(String q) {
    q = q.toLowerCase().trim();
    if (q.length < 2) return const [];
    final words = q.split(RegExp(r'\s+')).where((w) => w.length >= 2).map((w) => w.length > 4 ? w.substring(0, w.length - 2) : w).toList();
    final hits = <Comp, int>{};
    for (final c in comps) {
      final hay = '${c.title} ${c.section} ${c.about} ${c.variants.map((v) => v.name).join(' ')}'.toLowerCase();
      final title = c.title.toLowerCase();
      var score = 0;
      for (final w in words) {
        if (title.contains(w)) score += 3;
        if (hay.contains(w)) score += 1;
      }
      if (score > 0) hits[c] = score;
    }
    final out = hits.keys.toList()..sort((a, b) => hits[b]!.compareTo(hits[a]!));
    return out;
  }
}

class ChatMsg {
  ChatMsg({required this.me, required this.text, this.found = const [], this.images = 0});
  final bool me;
  final String text;
  final List<String> found;
  final int images;
  Map toJson() => {'me': me, 't': text, 'f': found, 'i': images};
  static ChatMsg from(Map j) => ChatMsg(me: j['me'] == true, text: j['t'] ?? '', found: List<String>.from(j['f'] ?? const []), images: j['i'] ?? 0);
}

class Chat {
  Chat({required this.id, required this.title, required this.at, this.pin = false, List<ChatMsg>? msgs}) : msgs = msgs ?? [];
  final String id;
  String title;
  DateTime at;
  bool pin;
  final List<ChatMsg> msgs;
  Map toJson() => {'id': id, 't': title, 'at': at.millisecondsSinceEpoch, 'p': pin, 'm': msgs.map((m) => m.toJson()).toList()};
  static Chat from(Map j) => Chat(
      id: j['id'], title: j['t'] ?? '', at: DateTime.fromMillisecondsSinceEpoch(j['at'] ?? 0), pin: j['p'] == true,
      msgs: [for (final m in (j['m'] as List? ?? const [])) ChatMsg.from(m)]);
}

/// Всё, что хранится на телефоне.
class Store extends ChangeNotifier {
  Store(this._p, this.cat) {
    try {
      chats = [for (final c in jsonDecode(_p.getString('chats') ?? '[]') as List) Chat.from(c)];
    } catch (_) {}
    accounts = _p.getStringList('accounts') ?? ['somon101'];
    account = _p.getString('account') ?? accounts.first;
    light = _p.getBool('light') ?? false;
    previewLight = _p.getBool('previewLight') ?? false;
    try {
      status = Map<String, String>.from(jsonDecode(_p.getString('mkStatus') ?? '{}'));
      notes = Map<String, String>.from(jsonDecode(_p.getString('mkNotes') ?? '{}'));
    } catch (_) {}
  }
  final SharedPreferences _p;
  final Catalog cat;
  List<Chat> chats = [];
  List<String> accounts = [];
  String account = '';
  bool light = false, previewLight = false;
  Map<String, String> status = {}, notes = {};

  static Future<Store> open(Catalog cat) async => Store(await SharedPreferences.getInstance(), cat);

  void _saveChats() => _p.setString('chats', jsonEncode(chats.map((c) => c.toJson()).toList()));
  void changed({bool chatsToo = true}) {
    if (chatsToo) _saveChats();
    notifyListeners();
  }

  Chat newChat(String title) {
    final c = Chat(id: DateTime.now().microsecondsSinceEpoch.toString(), title: title, at: DateTime.now());
    chats.insert(0, c);
    return c;
  }

  void deleteChats(Set<String> ids) {
    chats.removeWhere((c) => ids.contains(c.id));
    changed();
  }

  void setAccount(String a) {
    account = a;
    _p.setString('account', a);
    notifyListeners();
  }

  void addAccount(String a) {
    if (!accounts.contains(a)) accounts.add(a);
    _p.setStringList('accounts', accounts);
    setAccount(a);
  }

  void removeAccount(String a) {
    if (accounts.length < 2) return;
    accounts.remove(a);
    _p.setStringList('accounts', accounts);
    if (account == a) setAccount(accounts.first);
    notifyListeners();
  }

  void setLight(bool v) {
    light = v;
    _p.setBool('light', v);
    notifyListeners();
  }

  void setPreviewLight(bool v) {
    previewLight = v;
    _p.setBool('previewLight', v);
    notifyListeners();
  }

  String statusOf(Mockup m) => status[m.id] ?? m.status;
  void setStatus(Mockup m, String s) {
    status[m.id] = s;
    _p.setString('mkStatus', jsonEncode(status));
    notifyListeners();
  }

  void setNote(Mockup m, String s) {
    notes[m.id] = s;
    _p.setString('mkNotes', jsonEncode(notes));
  }
}

/// Доступ к хранилищу из любого виджета.
class StoreScope extends InheritedNotifier<Store> {
  const StoreScope({super.key, required Store store, required super.child}) : super(notifier: store);
  static Store of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;
  static Store read(BuildContext c) => c.getInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}

String variantsWord(int n) {
  final m10 = n % 10, m100 = n % 100;
  final w = m10 == 1 && m100 != 11 ? 'вариант' : (m10 >= 2 && m10 <= 4 && (m100 < 10 || m100 >= 20)) ? 'варианта' : 'вариантов';
  return '$n $w';
}
