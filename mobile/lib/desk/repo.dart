// Студия для ПК: папка репозитория, git, правила (AGENTS.md) и макеты (mockups/).
// Повторяет studio/main.js и studio/lib/rules.js из старой версии (Electron).
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';
import 'lib_data.dart';
import '../brand_data.dart';
import 'package:path/path.dart' as pth;
import '../data.dart';

// ---------- правила ----------
class RRule {
  RRule(this.t, this.x, this.s);
  String t, x;
  List<String> s;
  RRule copy() => RRule(t, x, [...s]);
}

class RSection {
  RSection(this.name, this.intro, this.rules);
  String name;
  List<String> intro;
  List<RRule> rules;
  RSection copy() => RSection(name, [...intro], [for (final r in rules) r.copy()]);
}

class RulesDoc {
  RulesDoc(this.preamble, this.sections);
  String preamble;
  List<RSection> sections;
  RulesDoc copy() => RulesDoc(preamble, [for (final s in sections) s.copy()]);

  /// Формат: «## Раздел», «1. **Заголовок.** Пояснение», подпункты «   - текст».
  static RulesDoc parse(String md) {
    final pre = <String>[];
    final secs = <RSection>[];
    RSection? sec;
    RRule? rule;
    final h2 = RegExp(r'^##\s+(.*)$'), num = RegExp(r'^\d+\.\s+\*\*(.+?)\*\*\s*(.*)$'), sub = RegExp(r'^\s+[-*]\s+(.*)$');
    for (final l in md.replaceAll('\r', '').split('\n')) {
      RegExpMatch? m;
      if ((m = h2.firstMatch(l)) != null) {
        sec = RSection(m!.group(1)!.trim(), [], []);
        secs.add(sec);
        rule = null;
        continue;
      }
      if (sec == null) {
        pre.add(l);
        continue;
      }
      if ((m = num.firstMatch(l)) != null) {
        rule = RRule(m!.group(1)!.trim().replaceFirst(RegExp(r'\.$'), ''), m.group(2)!.trim(), []);
        sec.rules.add(rule);
        continue;
      }
      if (rule != null && (m = sub.firstMatch(l)) != null) {
        rule.s.add(m!.group(1)!.trim());
        continue;
      }
      if (l.trim().isEmpty) continue;
      if (rule == null) {
        sec.intro.add(l.trim());
      } else {
        rule.x = '${rule.x} ${l.trim()}'.trim();
      }
    }
    return RulesDoc(pre.join('\n').trim(), secs);
  }

  String serialize() {
    final out = <String>[preamble.trim(), ''];
    for (final s in sections) {
      out.addAll(['## ${s.name}', '']);
      if (s.intro.isNotEmpty) out.addAll([s.intro.join(' '), '']);
      for (var i = 0; i < s.rules.length; i++) {
        final r = s.rules[i], t = r.t.trim(), end = RegExp(r'[.!?:…]$').hasMatch(t) ? '' : '.';
        final x = r.x.trim().replaceAll(RegExp(r'\n+'), ' ');
        out.add('${i + 1}. **$t$end**${x.isNotEmpty ? ' $x' : ''}');
        for (final y in r.s) {
          if (y.trim().isNotEmpty) out.add('   - ${y.trim().replaceAll(RegExp(r'\n+'), ' ')}');
        }
      }
      if (s.rules.isNotEmpty) out.add('');
    }
    return '${out.join('\n').replaceAll(RegExp(r'\n{3,}'), '\n\n').trimRight()}\n';
  }
}

// ---------- макеты ----------
class DVersion {
  const DVersion(this.name, this.file);
  final String name, file;
}

class DMock {
  DMock({required this.id, required this.title, required this.about, required this.status, required this.devices, required this.date, required this.chat, required this.note, required this.versions, this.thumb});
  final String id, title, about, status, date, chat, note;
  /// Картинка-превью (thumb.jpg), если она снята с текущего index.html; иначе null — показываем вживую.
  final Uint8List? thumb;
  final List<String> devices;
  final List<DVersion> versions;
}

// ---------- обновления ----------
class UCommit {
  const UCommit(this.hash, this.who, this.when, this.msg);
  final String hash, who, when, msg;
}

class UGroup {
  UGroup(this.key, this.title, this.kind);
  final String key, title;
  String kind;
  final files = <String>[];
}

class Upd {
  Upd({this.ok = true, this.error = '', this.behind = 0, this.commits = const [], this.changes = const []});
  final bool ok;
  final String error;
  final int behind;
  final List<UCommit> commits;
  final List<UGroup> changes;
}

const defaultRepoUrl = 'https://github.com/somon101/starter-app.git';

class Desk extends ChangeNotifier {
  Desk._();
  static final i = Desk._();

  late Catalog cat;
  /// Компоненты и токены из папки; bundledLib — копия, с которой собрана программа (её Dart-превью).
  DLib lib = DLib.empty, bundledLib = DLib.empty;
  String root = '';
  bool repo = false, git = false;
  String branch = '';
  RulesDoc rules = RulesDoc('', []);
  List<DMock> mockups = [];
  Upd? upd;
  bool rulesDirty = false;
  final marks = <String>{}; // «новое» у макетов после «Принять»
  StreamSubscription? _watch;
  Timer? _deb, _poll;

  bool get canEdit => repo;

  // настройки общие со старой версией: %APPDATA%/Studio/settings.json
  static String get _cfgDir {
    final e = Platform.environment;
    if (Platform.isWindows) return pth.join(e['APPDATA'] ?? '.', 'Studio');
    if (Platform.isMacOS) return pth.join(e['HOME'] ?? '.', 'Library', 'Application Support', 'Studio');
    return pth.join(e['XDG_CONFIG_HOME'] ?? pth.join(e['HOME'] ?? '.', '.config'), 'Studio');
  }

  static File get _cfg => File(pth.join(_cfgDir, 'settings.json'));
  Map<String, dynamic> _settings() {
    try {
      return Map<String, dynamic>.from(jsonDecode(_cfg.readAsStringSync()) as Map);
    } catch (_) {
      return {};
    }
  }

  Map<String, dynamic> settings() => _settings();
  void saveSettings(Map<String, dynamic> s) => _saveSettings(s);

  /// Имя репозитория самой Студии на GitHub (его нельзя сделать проектом).
  Future<String?> originRepoName() async {
    if (!git) return null;
    try {
      final u = (await _git(['remote', 'get-url', 'origin'])).trim();
      return RegExp(r'github\.com[/:][^/]+/([^/\s]+?)(?:\.git)?$').firstMatch(u)?.group(1);
    } catch (_) {
      return null;
    }
  }

  void _saveSettings(Map<String, dynamic> s) {
    _cfg.parent.createSync(recursive: true);
    _cfg.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(s));
  }

  static bool isStudio(String? d) => d != null && d.isNotEmpty && File(pth.join(d, 'tokens', 'tokens.json')).existsSync();

  /// Копия внутри программы: assets/ рядом с exe.
  static String get _bundled => pth.join(pth.dirname(Platform.resolvedExecutable), 'data', 'flutter_assets', 'assets');

  Future<void> init(Catalog c) async {
    cat = c;
    bundledLib = DLib.read(_bundled) ?? DLib.empty;
    await reload();
    _poll?.cancel();
    Timer(const Duration(seconds: 3), _tick);
    _poll = Timer.periodic(const Duration(minutes: 1), (_) => _tick());
  }

  // ---------- автоприём, как в старой версии ----------
  /// Что сейчас занято: правка правила, создание компонента. Пока занято, обновление ждёт.
  final holds = <Object>{};
  /// Навигатор программы: открытое окно или макет тоже значит «занято».
  GlobalKey<NavigatorState>? nav;
  /// Сообщить программе: принято само, N изменений.
  void Function(int n)? onAuto;
  bool _autoRun = false;
  bool get free => holds.isEmpty && !(nav?.currentState?.canPop() ?? false);

  Future<void> _tick() async {
    final u = await check();
    if (!u.ok || u.changes.isEmpty || _autoRun || !free) return;
    _autoRun = true;
    try {
      // сам принимаем только безопасное: папка на основной ветке и свои правки не пересекаются с обновлением.
      // Иначе остаётся кнопка «Обновление · N»: решает владелец (правило «Не удаляй и не затирай данные владельца»).
      if (!await _autoSafe()) return;
      final n = u.changes.length;
      final e = await accept();
      if (e == null) onAuto?.call(n);
    } finally {
      _autoRun = false;
    }
  }

  Future<bool> _autoSafe() async {
    try {
      final up = await _upstream();
      if (up != '@{u}') {
        final cur = (await _git(['rev-parse', '--abbrev-ref', 'HEAD'])).trim();
        if (cur != up.replaceFirst('origin/', '')) return false;
      }
      final st = (await _git(['status', '--porcelain'])).split('\n').where((l) => l.trim().isNotEmpty).map((l) => l.substring(3).split(' -> ').last.replaceAll('"', '').trim()).toSet();
      if (st.isEmpty) return true;
      final inc = (await _git(['diff', '--name-only', 'HEAD', up])).split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toSet();
      return st.intersection(inc).isEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Версия папки Студии (коммит git): по ней проекты понимают, что пора синхронизироваться.
  Future<String> head() async {
    if (!git) return '';
    try {
      return (await _git(['rev-parse', 'HEAD'])).trim();
    } catch (_) {
      return '';
    }
  }

  Future<void> reload() async {
    final s = _settings();
    final r = s['repo'] as String?;
    repo = isStudio(r);
    root = repo ? r! : _bundled;
    git = repo && await _isGit();
    branch = '';
    if (git) {
      try {
        branch = (await _git(['rev-parse', '--abbrev-ref', 'HEAD'])).trim();
      } catch (_) {}
    }
    _load();
    _watchRoot();
    notifyListeners();
  }

  void _load() {
    lib = (repo ? DLib.read(root) : null) ?? bundledLib;
    // правила
    final agents = File(pth.join(root, 'AGENTS.md'));
    if (repo && agents.existsSync()) {
      rules = RulesDoc.parse(agents.readAsStringSync());
    } else {
      rules = RulesDoc('', [
        for (final s in cat.rules) RSection(s.name, [], [for (final r in s.rules) RRule(r.title, r.text, [...r.sub])]),
      ]);
    }
    // макеты
    final list = <DMock>[];
    final dir = Directory(pth.join(root, 'mockups'));
    if (dir.existsSync()) {
      for (final d in dir.listSync().whereType<Directory>()) {
        final id = pth.basename(d.path);
        final index = File(pth.join(d.path, 'index.html'));
        if (id.startsWith('_') || !index.existsSync()) continue;
        Map m = {};
        try {
          m = jsonDecode(File(pth.join(d.path, 'info.json')).readAsStringSync()) as Map;
        } catch (_) {}
        final vs = (m['versions'] as List? ?? const []);
        list.add(DMock(
          thumb: _thumbOf(d.path, index),
          id: id,
          title: (m['title'] ?? id).toString(),
          about: (m['about'] ?? '').toString(),
          status: const ['ok', 'run', 'bad'].contains(m['status']) ? m['status'] : 'run',
          devices: (m['devices'] is List && (m['devices'] as List).isNotEmpty) ? List<String>.from(m['devices']) : const ['pc'],
          date: (m['date'] ?? index.lastModifiedSync().toIso8601String().substring(0, 10)).toString(),
          chat: RegExp(r'^https://').hasMatch((m['chat'] ?? '').toString()) ? m['chat'] : '',
          note: (m['note'] ?? '').toString(),
          versions: [
            for (var k = 0; k < vs.length; k++)
              vs[k] is String
                  ? DVersion(vs[k], k == 0 ? 'index.html' : '')
                  : DVersion(
                      (vs[k]['name'] ?? '').toString(),
                      RegExp(r'^[\w./-]+\.html$').hasMatch((vs[k]['file'] ?? '').toString()) && !(vs[k]['file'] as String).contains('..') ? vs[k]['file'] : '',
                    ),
          ],
        ));
      }
    }
    list.sort((a, b) {
      final c = b.date.compareTo(a.date);
      return c != 0 ? c : a.title.compareTo(b.title);
    });
    mockups = list;
  }

  void _watchRoot() {
    _watch?.cancel();
    if (!repo) return;
    try {
      _watch = Directory(root).watch(recursive: true).listen((e) {
        final rel = pth.relative(e.path, from: root).replaceAll('\\', '/');
        if (RegExp(r'^(\.git|studio/|node_modules|mobile/)').hasMatch(rel)) return;
        _deb?.cancel();
        _deb = Timer(const Duration(milliseconds: 300), () {
          _load();
          notifyListeners();
        });
      });
    } catch (_) {}
  }

  /// thumb.jpg макета, если он снят с текущего index.html (sha в thumb.sha). Картинка читается один раз
  /// и берётся из памяти, пока файлы не поменялись: карточки не перерисовываются заново.
  static final _thumbs = <String, (String, Uint8List?)>{};
  Uint8List? _thumbOf(String dir, File index) {
    try {
      final jpg = File(pth.join(dir, 'thumb.jpg')), shaF = File(pth.join(dir, 'thumb.sha'));
      if (!jpg.existsSync() || !shaF.existsSync()) return null;
      final stamp = '${index.lastModifiedSync().microsecondsSinceEpoch}:${jpg.lastModifiedSync().microsecondsSinceEpoch}:${shaF.lastModifiedSync().microsecondsSinceEpoch}';
      final hit = _thumbs[dir];
      if (hit != null && hit.$1 == stamp) return hit.$2;
      final sha = sha1.convert(utf8.encode(index.readAsStringSync().replaceAll('\r\n', '\n'))).toString();
      final ok = shaF.readAsStringSync().trim() == sha;
      final bytes = ok ? jpg.readAsBytesSync() : null;
      _thumbs[dir] = (stamp, bytes);
      return bytes;
    } catch (_) {
      return null;
    }
  }

  // ---------- git ----------
  Future<String> _git(List<String> a, [String? cwd]) async {
    final r = await Process.run('git', a, workingDirectory: cwd ?? root, stdoutEncoding: utf8, stderrEncoding: utf8);
    if (r.exitCode != 0) throw Exception(((r.stderr as String).trim().isEmpty ? 'git ${a.first}: код ${r.exitCode}' : (r.stderr as String).trim()));
    return r.stdout as String;
  }

  Future<bool> _isGit() async {
    try {
      await _git(['rev-parse', '--is-inside-work-tree']);
      return true;
    } catch (_) {
      return false;
    }
  }

  // Сравниваем с основной веткой репозитория (origin/HEAD), а не с веткой папки.
  Future<String> _upstream() async {
    try { await _git(['remote', 'set-head', 'origin', '-a']); } catch (_) {}
    try { return (await _git(['symbolic-ref', '--short', 'refs/remotes/origin/HEAD'])).trim(); } catch (_) { return '@{u}'; }
  }

  Future<Upd> check() async {
    if (!git) return upd = Upd(ok: false, error: 'Папка Студии не подключена к git.');
    try {
      await _git(['fetch', '--quiet']);
      final up = await _upstream();
      final behind = int.tryParse((await _git(['rev-list', '--count', 'HEAD..$up'])).trim()) ?? 0;
      if (behind == 0) {
        upd = Upd();
      } else {
        final commits = [
          for (final l in (await _git(['log', 'HEAD..$up', '--format=%h%x09%an%x09%ar%x09%s'])).trim().split('\n'))
            if (l.isNotEmpty)
              () {
                final p = l.split('\t');
                return UCommit(p[0], p.length > 1 ? p[1] : '', p.length > 2 ? p[2] : '', p.length > 3 ? p.sublist(3).join('\t') : '');
              }(),
        ];
        final groups = <String, UGroup>{};
        void put(String key, String title, String kind, String file) {
          final g = groups.putIfAbsent(key, () => UGroup(key, title, kind));
          if (kind == 'new' || kind == 'del') g.kind = kind;
          g.files.add(file);
        }

        for (final l in (await _git(['diff', '--name-status', 'HEAD...$up'])).trim().split('\n')) {
          if (l.isEmpty) continue;
          final p = l.split('\t'), st = p[0][0], file = p.last;
          final kind = st == 'A' ? 'new' : st == 'D' ? 'del' : 'mod';
          RegExpMatch? m;
          if ((m = RegExp(r'^library/([^/]+)/').firstMatch(file)) != null && !m!.group(1)!.startsWith('_')) {
            put('c:${m.group(1)}', m.group(1)!, file.endsWith('info.json') ? kind : 'mod', file);
          } else if (file.startsWith('tokens/')) {
            put('tokens', 'Токены (цвета, размеры)', 'mod', file);
          } else if (file == 'AGENTS.md') {
            put('rules', 'Правила студии', 'mod', file);
          } else if ((m = RegExp(r'^mockups/([^/]+)/').firstMatch(file)) != null) {
            put('m:${m!.group(1)}', m.group(1)!, file.endsWith('index.html') ? kind : 'mod', file);
          } else if ((m = RegExp(r'^projects/([^/]+)/').firstMatch(file)) != null) {
            put('p:${m!.group(1)}', 'Проект ${m.group(1)}', file.endsWith('project.json') ? kind : 'mod', file);
          } else if (file.startsWith('previews/')) {
            put('previews', 'Flutter-превью (собраны в GitHub)', 'mod', file);
          } else if (file.startsWith('studio/') || file.startsWith('mobile/')) {
            put('app', 'Программа Студии (нужна новая сборка)', 'mod', file);
          } else {
            put('other', 'Прочие файлы', 'mod', file);
          }
        }
        upd = Upd(behind: behind, commits: commits, changes: groups.values.toList());
      }
    } catch (e) {
      upd = Upd(ok: false, error: '$e'.replaceFirst('Exception: ', ''));
    }
    notifyListeners();
    return upd!;
  }

  Future<String?> accept() async {
    var stashed = false;
    try {
      final news = [for (final g in upd?.changes ?? const <UGroup>[]) if (g.key.startsWith('m:')) g.key.substring(2)];
      // свои правки (статусы и заметки макетов) убираем в сторону, чтобы обновление их не затирало
      if ((await _git(['status', '--porcelain'])).trim().isNotEmpty) {
        await _git(['stash', 'push', '-u', '-m', 'Студия: до обновления']);
        stashed = true;
      }
      final up = await _upstream();
      var moved = false;
      if (up != '@{u}') {
        final def = up.replaceFirst('origin/', '');
        final cur = (await _git(['rev-parse', '--abbrev-ref', 'HEAD'])).trim();
        if (cur != def) {
          try { await _git(['checkout', '-B', def, '--track', up]); moved = true; } catch (_) {}
        }
      }
      if (!moved) await _git(['merge', '--ff-only', up]);
      await _restoreStash(stashed);
      marks.addAll(news);
      upd = Upd();
      _load();
      notifyListeners();
      return null;
    } catch (e) {
      await _restoreStash(stashed);
      return '$e'.replaceFirst('Exception: ', '');
    }
  }

  // Возвращает отложенные правки; если они спорят с новым, остаётся версия из репозитория, правки лежат в git stash.
  Future<void> _restoreStash(bool stashed) async {
    if (!stashed) return;
    try { await _git(['stash', 'pop']); return; } catch (_) {}
    try { await _git(['reset', '--hard', 'HEAD']); } catch (_) {}
    onStash?.call();
  }

  /// Свои правки не легли поверх обновления: они целы и лежат в git stash «Студия: до обновления».
  void Function()? onStash;

  // ---------- папка ----------
  Future<String?> useFolder(String dir) async {
    if (!isStudio(dir)) return 'В этой папке нет tokens/tokens.json: это не репозиторий Студии.';
    _saveSettings({..._settings(), 'repo': dir});
    await reload();
    unawaited(check());
    return null;
  }

  static String _norm(String u) => u.trim().toLowerCase().replaceFirst(RegExp(r'\.git/?$'), '').replaceFirst(RegExp(r'/+$'), '');

  // Скачать репозиторий. Существующую папку не удаляем никогда: её держит открытой сама программа,
  // и Windows не даёт её удалить (EPERM), а в ней могут быть правки владельца.
  Future<String?> clone(String url) async {
    final u = url.trim().isEmpty ? defaultRepoUrl : url.trim();
    final dest = pth.join(_cfgDir, 'repo');
    try {
      Directory(_cfgDir).createSync(recursive: true);
      // папка уже скачана из этого репозитория: просто подтягиваем новое (свои правки откладываются в accept)
      if (isStudio(dest)) {
        var origin = '';
        try { origin = (await _git(['remote', 'get-url', 'origin'], dest)).trim(); } catch (_) {}
        if (origin.isNotEmpty && _norm(origin) == _norm(u)) {
          _saveSettings({..._settings(), 'repo': dest});
          await reload();
          final c = await check();
          if (!c.ok) return c.error;
          return c.behind > 0 ? await accept() : null;
        }
      }
      // иначе скачиваем в новую папку рядом; старую не трогаем
      final target = Directory(dest).existsSync() ? pth.join(_cfgDir, 'repo-${DateTime.now().millisecondsSinceEpoch}') : dest;
      await _git(['clone', u, target], _cfgDir);
      _saveSettings({..._settings(), 'repo': target});
      await reload();
      unawaited(check());
      return null;
    } catch (e) {
      return '$e'.replaceFirst('Exception: ', '');
    }
  }

  Future<void> resetFolder() async {
    final s = _settings()..remove('repo');
    _saveSettings(s);
    upd = null;
    await reload();
  }

  Future<void> openPath(String rel) async {
    final f = pth.join(root, rel);
    if (Platform.isWindows) {
      await Process.run('explorer', [pth.normalize(f)]);
    } else if (Platform.isMacOS) {
      await Process.run('open', [f]);
    } else {
      await Process.run('xdg-open', [f]);
    }
  }

  // ---------- запись ----------
  Future<String?> saveRules(RulesDoc doc) async {
    if (!repo) return 'Подключите папку репозитория в настройках.';
    try {
      final f = File(pth.join(root, 'AGENTS.md'));
      final cur = RulesDoc.parse(f.existsSync() ? f.readAsStringSync() : '# Правила Студии (обязательны для всех агентов)');
      final out = RulesDoc(cur.preamble, [
        for (final s in doc.sections)
          RSection(s.name.trim().isEmpty ? 'Раздел' : s.name.trim(), s.intro, [
            for (final r in s.rules)
              if (r.t.trim().isNotEmpty) RRule(r.t.trim(), r.x, r.s),
          ]),
      ]);
      f.writeAsStringSync(out.serialize());
      rules = RulesDoc.parse(f.readAsStringSync());
      rulesDirty = true;
      notifyListeners();
      return null;
    } catch (e) {
      return '$e';
    }
  }

  /// null — отправлено; '' — нечего отправлять; иначе текст ошибки.
  Future<String?> pushRules() async {
    try {
      if ((await _git(['status', '--porcelain', '--', 'AGENTS.md'])).trim().isEmpty) {
        rulesDirty = false;
        notifyListeners();
        return '';
      }
      await _git(['add', '--', 'AGENTS.md']);
      await _git(['commit', '-m', 'Студия: правила обновлены', '--', 'AGENTS.md']);
      await _git(['push']);
      rulesDirty = false;
      notifyListeners();
      return null;
    } catch (e) {
      return '$e'.replaceFirst('Exception: ', '');
    }
  }

  Future<String?> mockMeta(String id, {String? status, String? note}) async {
    if (!repo) return 'Подключите папку репозитория в настройках.';
    if (!RegExp(r'^[\w.-]+$').hasMatch(id)) return 'Неверное имя макета.';
    final f = File(pth.join(root, 'mockups', id, 'info.json'));
    try {
      final cur = f.existsSync() ? Map<String, dynamic>.from(jsonDecode(f.readAsStringSync()) as Map) : <String, dynamic>{'title': id};
      if (status != null && const ['ok', 'run', 'bad'].contains(status)) cur['status'] = status;
      if (note != null) cur['note'] = note;
      f.writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(cur)}\n');
      _load();
      notifyListeners();
      return null;
    } catch (e) {
      return '$e';
    }
  }

  /// Взять свободный цвет: перенести из free в color с подписью, пересобрать library/_tokens, отправить.
  /// (ошибка или null, текст для всплывашки)
  Future<(String?, String)> takeColor(String key, String use) async {
    if (!repo) return ('Подключите папку репозитория в настройках.', '');
    use = use.trim();
    if (use.length > 60) use = use.substring(0, 60);
    if (!RegExp(r'^[a-z][a-zA-Z0-9]*$').hasMatch(key) || use.isEmpty) return ('Нужно имя цвета и подпись.', '');
    final f = File(pth.join(root, 'tokens', 'tokens.json'));
    try {
      final t = Map<String, dynamic>.from(jsonDecode(f.readAsStringSync()) as Map);
      final free = (t['free'] as Map?) ?? {};
      final color = (t['color'] as Map?) ?? {};
      final c = free[key];
      if (c is! Map || color.containsKey(key)) return ('Этого цвета нет среди доступных.', '');
      color[key] = {'dark': c['dark'], 'light': c['light'], 'use': use};
      free.remove(key);
      f.writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(t)}\n');
      final out = Directory(pth.join(root, 'library', '_tokens'))..createSync(recursive: true);
      tokenFiles(t).forEach((n, code) => File(pth.join(out.path, n)).writeAsStringSync(code));
    } catch (e) {
      return ('Не удалось записать: $e', '');
    }
    _load();
    notifyListeners();
    if (!git) return (null, 'Цвет $key добавлен');
    try {
      const files = ['tokens/tokens.json', 'library/_tokens'];
      await _git(['add', '--', ...files]);
      await _git(['commit', '-m', 'Студия: цвет $key — $use', '--', ...files]);
      await _git(['push']);
      return (null, 'Цвет $key добавлен и отправлен');
    } catch (e) {
      return (null, 'Цвет $key добавлен, но не отправлен: ${'$e'.replaceFirst('Exception: ', '')}');
    }
  }

  /// Сохранить компонент в library/`id`/ (как component:save в старой версии). (ошибка или null, текст)
  Future<(String?, String)> saveComponent({
    required String id,
    required String title,
    required String section,
    required num order,
    required String about,
    required List<String> rules,
    required List<String> uses,
    required String css,
    required String js,
    required String dart,
    required List<DVariant> variants,
    double height = 0,
    bool wide = false,
    bool push = false,
  }) async {
    if (!repo) return ('Подключите папку репозитория в настройках.', '');
    if (!RegExp(r'^[a-z0-9][a-z0-9-]*$').hasMatch(id)) return ('Неверное имя папки.', '');
    final dir = pth.join(root, 'library', id);
    String rel(String f) => pth.join(dir, f);
    String end(String x) => '${x.replaceFirst(RegExp(r'\s*$'), '')}\n';
    try {
      Map old = {};
      try {
        old = jsonDecode(File(rel('info.json')).readAsStringSync()) as Map;
      } catch (_) {}
      final ow = old['web'] is Map ? old['web'] as Map : const {};
      final cssFile = (ow['css'] as String?) ?? 'web/$id.css';
      final jsFile = (ow['js'] as String?) ?? 'web/$id.js';
      final dartFile = (old['flutter'] as String?) ?? 'flutter/${id.replaceAll('-', '_')}.dart';
      Directory(rel('web')).createSync(recursive: true);
      Directory(pth.dirname(rel(dartFile))).createSync(recursive: true);
      final web = <String, String>{};
      if (css.trim().isNotEmpty) {
        File(rel(cssFile)).writeAsStringSync(end(css));
        web['css'] = cssFile;
      } else if (File(rel(cssFile)).existsSync()) {
        File(rel(cssFile)).deleteSync();
      }
      if (js.trim().isNotEmpty) {
        File(rel(jsFile)).writeAsStringSync(end(js));
        web['js'] = jsFile;
      } else if (File(rel(jsFile)).existsSync()) {
        File(rel(jsFile)).deleteSync();
      }
      File(rel(dartFile)).writeAsStringSync(end(dart));
      final info = <String, dynamic>{'title': title, 'section': section, 'order': order == 0 ? 100 : order};
      if (height > 0) info['height'] = height == height.roundToDouble() ? height.toInt() : height;
      if (wide) info['wide'] = true;
      info.addAll({
        'about': about,
        'rules': rules,
        'uses': uses,
        'web': web,
        'flutter': dartFile,
        'variants': [for (final v in variants) {'name': v.name, 'html': v.html, 'dart': v.dart}],
      });
      File(rel('info.json')).writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(info)}\n');
    } catch (e) {
      return ('Не удалось записать файлы: $e', '');
    }
    _load();
    notifyListeners();
    if (!push) return (null, 'Компонент сохранён');
    try {
      final p = 'library/$id';
      await _git(['add', '--', p]);
      await _git(['commit', '-m', 'Студия: компонент «$title» ($id)', '--', p]);
      await _git(['push']);
      return (null, 'Сохранено и отправлено');
    } catch (e) {
      return (null, 'Сохранено, но не отправлено: ${'$e'.replaceFirst('Exception: ', '')}');
    }
  }

  /// Пересобрать library/_tokens/icons.*, logos.* из library/_icons и _logos (шаблоны — tools/icons/*.tpl).
  void _brandFiles() {
    final tplDir = Directory(pth.join(root, 'tools', 'icons'));
    final tpl = <String, String>{
      for (final n in ['icons.dart.tpl', 'logos.dart.tpl', 'icons.js.tpl', 'logos.js.tpl']) n: File(pth.join(tplDir.path, n)).readAsStringSync(),
    };
    final t = Map<String, dynamic>.from(jsonDecode(File(pth.join(root, 'tokens', 'tokens.json')).readAsStringSync()) as Map);
    final b = readBrand(root, Map<String, dynamic>.from(t['color'] as Map? ?? {}));
    final out = Directory(pth.join(root, 'library', '_tokens'))..createSync(recursive: true);
    brandFiles(b, tpl).forEach((n, code) => File(pth.join(out.path, n)).writeAsStringSync(code));
  }

  Future<String> _sendBrand(List<String> paths, String msg, String done) async {
    if (!git) return done;
    try {
      await _git(['add', '--', ...paths]);
      await _git(['commit', '-m', msg, '--', ...paths]);
      await _git(['push']);
      return '$done и отправлена: придёт во все проекты сама';
    } catch (e) {
      return '$done, но не отправлена: ${'$e'.replaceFirst('Exception: ', '')}';
    }
  }

  /// Новая иконка: library/_icons/имя.svg и запись в icons.json, файлы для приложений, отправка. (ошибка или null, текст)
  Future<(String?, String)> saveIcon(String name, String ru, String group, String inner) async {
    if (!repo) return ('Подключите папку репозитория в настройках.', '');
    if (!RegExp(r'^[a-z][a-z0-9-]*$').hasMatch(name)) return ('Имя: латиница, цифры и дефис.', '');
    final dir = Directory(pth.join(root, 'library', '_icons'))..createSync(recursive: true);
    final svg = File(pth.join(dir.path, '$name.svg'));
    final idx = File(pth.join(dir.path, 'icons.json'));
    try {
      final list = idx.existsSync() ? List<dynamic>.from(jsonDecode(idx.readAsStringSync()) as List) : <dynamic>[];
      if (svg.existsSync() || list.any((i) => i is Map && i['name'] == name)) return ('Иконка $name уже есть.', '');
      // новая встаёт в конец своей группы
      final at = list.lastIndexWhere((i) => i is Map && i['group'] == group);
      list.insert(at < 0 ? list.length : at + 1, {'name': name, 'ru': ru, 'group': group});
      svg.writeAsStringSync(iconFile(inner));
      idx.writeAsStringSync('[\n${list.map((i) => ' ${jsonEncode(i).replaceAll('","', '", "').replaceAll('{"', '{ "')}').join(',\n')}\n]\n');
      _brandFiles();
    } catch (e) {
      return ('Не удалось записать: $e', '');
    }
    _load();
    notifyListeners();
    return (null, await _sendBrand(['library/_icons', 'library/_tokens'], 'Студия: иконка $name — $ru', 'Иконка $name сохранена'));
  }

  /// Новый логотип: library/_logos/id/ (info.json, full/mark/app.svg), файлы для приложений, отправка.
  Future<(String?, String)> saveLogo(String id, String title, Map<String, String> files) async {
    if (!repo) return ('Подключите папку репозитория в настройках.', '');
    if (!RegExp(r'^[a-z][a-z0-9-]*$').hasMatch(id)) return ('Название латиницей не получилось: напишите другое.', '');
    final dir = Directory(pth.join(root, 'library', '_logos', id));
    if (dir.existsSync()) return ('Логотип $id уже есть.', '');
    try {
      dir.createSync(recursive: true);
      final all = files.values.join();
      final colors = <String>{for (final m in RegExp(r'var\(\s*--([\w-]+)').allMatches(all)) m.group(1)!}.toList();
      final n = Directory(pth.join(root, 'library', '_logos')).listSync().whereType<Directory>().length;
      File(pth.join(dir.path, 'info.json')).writeAsStringSync('${const JsonEncoder.withIndent('  ').convert({'title': title, 'about': '', 'order': n, 'colors': colors})}\n');
      files.forEach((k, svg) => File(pth.join(dir.path, '$k.svg')).writeAsStringSync('${svg.trim()}\n'));
      _brandFiles();
    } catch (e) {
      return ('Не удалось записать: $e', '');
    }
    _load();
    notifyListeners();
    return (null, await _sendBrand(['library/_logos/$id', 'library/_tokens'], 'Студия: логотип «$title» ($id)', 'Логотип «$title» сохранён'));
  }

  String mockFile(String id, String file) => pth.join(root, 'mockups', id, file);
}
