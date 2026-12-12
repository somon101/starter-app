// Студия для ПК: GitHub. Вход по коду (device flow), репозитории, проекты Студии.
// Перенесено из studio/lib/github.js и studio/main.js (gh:*) один в один.
// Ключ входа на Windows хранится в settings.json зашифрованным (DPAPI, как safeStorage в старой версии),
// в открытом виде не пишется никогда. На других системах вход действует до закрытия программы.
import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as pth;
import 'package:url_launcher/url_launcher.dart';
import 'package:win32/win32.dart' as w32;
import 'repo.dart';

const _api = 'https://api.github.com';
const _scope = 'repo delete_repo';
const ghPlatforms = ['Flutter', 'Сайт', 'Flutter + сайт', 'Python backend'];

class GhError implements Exception {
  GhError(this.message, [this.status = 0]);
  final String message;
  final int status;
  @override
  String toString() => message;
}

class _Res {
  _Res(this.status, this.data);
  final int status;
  final dynamic data;
  bool get ok => status >= 200 && status < 300;
}

// ---------- сеть: повтор при сбое и понятная ошибка вместо «fetch failed» ----------
final _client = HttpClient()
  ..connectionTimeout = const Duration(seconds: 15)
  ..findProxy = HttpClient.findProxyFromEnvironment;

Future<_Res> _http(String url, {String method = 'GET', String? token, Object? body, Map<String, String>? form}) async {
  Object? last;
  for (var i = 0; i < 3; i++) {
    try {
      final rq = await _client.openUrl(method, Uri.parse(url)).timeout(const Duration(seconds: 20));
      rq.headers.set('Accept', form != null ? 'application/json' : 'application/vnd.github+json');
      rq.headers.set('User-Agent', 'Studio');
      rq.headers.set('X-GitHub-Api-Version', '2022-11-28');
      if (token != null) rq.headers.set('Authorization', 'Bearer $token');
      final b = body ?? form;
      if (b != null) {
        rq.headers.contentType = ContentType.json;
        rq.add(utf8.encode(jsonEncode(b)));
      }
      final rs = await rq.close().timeout(const Duration(seconds: 30));
      final text = await rs.transform(utf8.decoder).join();
      dynamic data;
      try {
        data = text.isEmpty ? null : jsonDecode(text);
      } catch (_) {
        data = text;
      }
      return _Res(rs.statusCode, data);
    } catch (e) {
      last = e;
      await Future.delayed(Duration(milliseconds: 600 * (i + 1)));
    }
  }
  throw GhError('Нет связи с GitHub. Проверь интернет: Студия попробует снова сама. ($last)'.replaceAll(RegExp(r'\s+'), ' '));
}

String _msgOf(_Res r) {
  final d = r.data is Map ? r.data as Map : const {};
  if (r.status == 401) return 'GitHub не принял вход. Войди в Настройках заново.';
  if (r.status == 403) return (d['message'] as String?) ?? 'GitHub не разрешил это действие.';
  if (r.status == 404) return 'Не найдено на GitHub.';
  if (r.status == 422) {
    final e = d['errors'];
    return (e is List && e.isNotEmpty && e[0] is Map ? e[0]['message'] as String? : null) ?? (d['message'] as String?) ?? 'GitHub не принял данные.';
  }
  return (d['message'] as String?) ?? 'Ошибка GitHub ${r.status}';
}

Future<_Res> _call(String token, String method, String p, [Object? body, List<int> okStatuses = const []]) async {
  final r = await _http(p.startsWith('http') ? p : '$_api$p', method: method, token: token, body: body);
  if (!r.ok && !okStatuses.contains(r.status)) throw GhError(_msgOf(r), r.status);
  return r;
}

String _enc(String s) => Uri.encodeComponent(s);

// ---------- хранение ключа (Windows DPAPI) ----------
String? _protect(String s) {
  if (!Platform.isWindows) return null;
  final bytes = utf8.encode(s);
  final inB = calloc<w32.CRYPT_INTEGER_BLOB>();
  final outB = calloc<w32.CRYPT_INTEGER_BLOB>();
  final buf = calloc<Uint8>(bytes.length);
  try {
    buf.asTypedList(bytes.length).setAll(0, bytes);
    inB.ref
      ..cbData = bytes.length
      ..pbData = buf;
    if (w32.CryptProtectData(inB, nullptr, nullptr, nullptr, nullptr, 0, outB) == 0) return null;
    final r = base64Encode(outB.ref.pbData.asTypedList(outB.ref.cbData));
    w32.LocalFree(outB.ref.pbData);
    return r;
  } finally {
    calloc.free(inB);
    calloc.free(outB);
    calloc.free(buf);
  }
}

String? _unprotect(String b64) {
  if (!Platform.isWindows) return null;
  final bytes = base64Decode(b64);
  final inB = calloc<w32.CRYPT_INTEGER_BLOB>();
  final outB = calloc<w32.CRYPT_INTEGER_BLOB>();
  final buf = calloc<Uint8>(bytes.length);
  try {
    buf.asTypedList(bytes.length).setAll(0, bytes);
    inB.ref
      ..cbData = bytes.length
      ..pbData = buf;
    if (w32.CryptUnprotectData(inB, nullptr, nullptr, nullptr, nullptr, 0, outB) == 0) return null;
    final r = utf8.decode(outB.ref.pbData.asTypedList(outB.ref.cbData));
    w32.LocalFree(outB.ref.pbData);
    return r;
  } catch (_) {
    return null;
  } finally {
    calloc.free(inB);
    calloc.free(outB);
    calloc.free(buf);
  }
}

// ---------- данные ----------
class GhUser {
  GhUser(this.login, this.name);
  final String login, name;
}

class GhLogin {
  GhLogin(this.code, this.uri, this.device, this.every, this.until);
  final String code, uri, device;
  int every;
  final DateTime until;
  String error = '';
}

class GhRepo {
  GhRepo({required this.id, required this.name, required this.priv, required this.plat, required this.uses, required this.old, required this.when, required this.studio, required this.self, required this.lang, required this.branch, required this.url});
  final String id, name, plat, when, lang, branch, url;
  final bool priv, studio, self;
  final List<String> uses, old;
}

class GhCommit {
  GhCommit(this.msg, this.when);
  final String msg, when;
}

class GhDetail {
  GhDetail(this.commits, this.rules, this.old);
  final List<GhCommit> commits;
  final List<String> rules, old;
}

class _File {
  _File(this.path, this.content, this.group, [this.src = '']);
  final String path, group, src;
  final List<int> content;
}

String ghSlug(String s) {
  const tr = {'а': 'a', 'б': 'b', 'в': 'v', 'г': 'g', 'д': 'd', 'е': 'e', 'ё': 'e', 'ж': 'zh', 'з': 'z', 'и': 'i', 'й': 'y', 'к': 'k', 'л': 'l', 'м': 'm', 'н': 'n', 'о': 'o', 'п': 'p', 'р': 'r', 'с': 's', 'т': 't', 'у': 'u', 'ф': 'f', 'х': 'h', 'ц': 'ts', 'ч': 'ch', 'ш': 'sh', 'щ': 'sch', 'ъ': '', 'ы': 'y', 'ь': '', 'э': 'e', 'ю': 'yu', 'я': 'ya'};
  final t = s.toLowerCase().split('').map((c) => tr[c] ?? c).join();
  return t.replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');
}

/// «5 минут назад» по-русски, как Intl.RelativeTimeFormat в старой версии.
String ghAgo(String iso) {
  if (iso.isEmpty) return '';
  final t = DateTime.tryParse(iso);
  if (t == null) return '';
  final s = DateTime.now().difference(t).inSeconds.clamp(0, 1 << 31);
  if (s < 60) return 'только что';
  String pl(int n, String one, String few, String many) {
    final a = n % 10, b = n % 100;
    return a == 1 && b != 11 ? one : a >= 2 && a <= 4 && (b < 12 || b > 14) ? few : many;
  }

  String f(int n, String one, String few, String many, String prev) => n == 1 ? prev : '$n ${pl(n, one, few, many)} назад';
  if (s < 3600) return f(s ~/ 60, 'минуту', 'минуты', 'минут', '1 минуту назад');
  if (s < 86400) return f(s ~/ 3600, 'час', 'часа', 'часов', '1 час назад');
  if (s < 86400 * 30) return f(s ~/ 86400, 'день', 'дня', 'дней', 'вчера');
  if (s < 86400 * 365) return f(s ~/ (86400 * 30), 'месяц', 'месяца', 'месяцев', 'в прошлом месяце');
  return f(s ~/ (86400 * 365), 'год', 'года', 'лет', 'в прошлом году');
}

/// GitHub для Студии: состояние входа и проекты.
class Gh extends ChangeNotifier {
  Gh._();
  static final i = Gh._();

  String? _token;
  GhUser? user;
  GhLogin? login;
  Timer? _timer;
  bool memoryOnly = false;

  // проекты
  List<GhRepo>? items;
  DateTime? at;
  String err = '';
  bool loading = false;
  final _meta = <String, (String, Map?, bool)>{};
  String? _self;
  bool _selfRead = false;
  Timer? _auto;

  bool get connected => _token != null && user != null;
  String get clientId => (Desk.i.settings()['ghClient'] as String?) ?? '';
  bool get hasClient => clientId.isNotEmpty;
  List<GhRepo> get mine => (items ?? []).where((x) => x.studio).toList();

  void init() {
    final s = Desk.i.settings();
    final enc = s['ghTokenWin'] as String?;
    final u = s['ghUserWin'];
    if (enc != null && u is Map) {
      _token = _unprotect(enc);
      if (_token != null) user = GhUser('${u['login']}', '${u['name'] ?? ''}');
    }
    // список обновляется сам раз в минуту
    _auto = Timer.periodic(const Duration(minutes: 1), (_) {
      if (connected && items != null && autoRefresh) load(force: true);
    });
  }

  /// Пока открыты «Проекты» или «Настройки».
  bool autoRefresh = false;

  void _save() {
    final s = Desk.i.settings();
    s.remove('ghTokenWin');
    s.remove('ghUserWin');
    memoryOnly = false;
    if (_token != null) {
      final e = _protect(_token!);
      if (e != null) {
        s['ghTokenWin'] = e;
        s['ghUserWin'] = {'login': user?.login, 'name': user?.name};
      } else {
        memoryOnly = true;
      }
    }
    Desk.i.saveSettings(s);
  }

  void _drop() {
    items = null;
    at = null;
    err = '';
  }

  Future<String?> setClient(String id) async {
    id = id.trim();
    if (!RegExp(r'^[A-Za-z0-9._-]{8,40}$').hasMatch(id)) return 'Client ID выглядит иначе: это 20 букв и цифр со страницы приложения на GitHub.';
    final s = Desk.i.settings()..['ghClient'] = id;
    Desk.i.saveSettings(s);
    notifyListeners();
    return null;
  }

  Future<String?> startLogin() async {
    if (!hasClient) return 'Сначала вставь Client ID приложения GitHub.';
    _timer?.cancel();
    try {
      final r = await _http('https://github.com/login/device/code', method: 'POST', form: {'client_id': clientId, 'scope': _scope});
      final d = r.data is Map ? r.data as Map : const {};
      if (!r.ok || d['device_code'] == null) return (d['error_description'] ?? d['error'] ?? 'Не удалось начать вход. Проверь Client ID.') as String;
      login = GhLogin('${d['user_code']}', '${d['verification_uri']}', '${d['device_code']}', ((d['interval'] as num?)?.toInt() ?? 5).clamp(5, 60),
          DateTime.now().add(Duration(seconds: (d['expires_in'] as num?)?.toInt() ?? 900)));
      if (login!.uri.startsWith('https://')) openUrl(login!.uri);
      _poll();
      notifyListeners();
      return null;
    } on GhError catch (e) {
      return e.message;
    }
  }

  void _poll() {
    final l = login;
    if (l == null || l.error.isNotEmpty) return;
    _timer = Timer(Duration(seconds: l.every), () async {
      if (login != l) return;
      if (DateTime.now().isAfter(l.until)) {
        l.error = 'Код устарел. Нажми «Войти через GitHub» ещё раз.';
        notifyListeners();
        return;
      }
      try {
        final r = await _http('https://github.com/login/oauth/access_token',
            method: 'POST', form: {'client_id': clientId, 'device_code': l.device, 'grant_type': 'urn:ietf:params:oauth:grant-type:device_code'});
        if (login != l) return;
        final d = r.data is Map ? r.data as Map : const {};
        if (d['access_token'] != null) {
          final tok = '${d['access_token']}';
          final u = (await _call(tok, 'GET', '/user')).data as Map;
          _token = tok;
          user = GhUser('${u['login']}', '${u['name'] ?? ''}');
          login = null;
          _meta.clear();
          _drop();
          _save();
          notifyListeners();
          load();
          return;
        }
        final e = d['error'];
        if (e == 'slow_down') l.every += 5;
        if (e != 'authorization_pending' && e != 'slow_down') {
          l.error = e == 'expired_token'
              ? 'Код устарел. Нажми «Войти через GitHub» ещё раз.'
              : e == 'access_denied'
                  ? 'Вход отменён на GitHub.'
                  : '${d['error_description'] ?? e ?? 'Вход не удался.'}';
          notifyListeners();
          return;
        }
      } on GhError catch (e) {
        // нет связи: не сдаёмся, пробуем снова, пока код действует
        l.error = '';
        debugPrint(e.message);
      }
      _poll();
    });
  }

  void cancelLogin() {
    _timer?.cancel();
    login = null;
    notifyListeners();
  }

  void logout() {
    _timer?.cancel();
    login = null;
    _token = null;
    user = null;
    _meta.clear();
    _drop();
    _save();
    notifyListeners();
  }

  Future<void> openUrl(String u) => launchUrl(Uri.parse(u), mode: LaunchMode.externalApplication);

  (String, String) _need() {
    if (!connected) throw GhError('Войди в GitHub в Настройках.');
    return (_token!, user!.login);
  }

  /// Ошибки с понятным текстом; если GitHub не принял вход, выходим из аккаунта.
  Future<String?> _run(Future<void> Function() f) async {
    try {
      await f();
      return null;
    } on GhError catch (e) {
      if (e.status == 401 && _token != null) logout();
      return e.message;
    } catch (e) {
      return '$e';
    }
  }

  // ---------- репозитории ----------
  Future<_File?> _readFile(String tok, String owner, String repo, String file) async {
    final r = await _call(tok, 'GET', '/repos/$owner/$repo/contents/${_enc(file).replaceAll('%2F', '/')}', null, [404, 409]);
    if (!r.ok || r.data is! Map || r.data['content'] == null) return null;
    final b = base64Decode((r.data['content'] as String).replaceAll('\n', ''));
    return _File(file, b, '${r.data['sha']}');
  }

  Future<Map?> _studioMeta(String tok, String owner, String repo) async {
    final f = await _readFile(tok, owner, repo, 'studio.json');
    if (f == null) return null;
    try {
      final j = jsonDecode(utf8.decode(f.content));
      return j is Map && j['studio'] != null ? j : null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, String>> _tree(String tok, String owner, String repo, String branch) async {
    final r = await _call(tok, 'GET', '/repos/$owner/$repo/git/trees/${_enc(branch)}?recursive=1', null, [404, 409]);
    final m = <String, String>{};
    if (r.ok && r.data is Map && r.data['tree'] is List) {
      for (final t in r.data['tree'] as List) {
        if (t['type'] == 'blob') m['${t['path']}'] = '${t['sha']}';
      }
    }
    return m;
  }

  static String _blobSha(List<int> b) => sha1.convert([...utf8.encode('blob ${b.length}\u0000'), ...b]).toString();

  Future<String?> _selfName() async {
    if (_selfRead) return _self;
    _selfRead = true;
    _self = await Desk.i.originRepoName();
    return _self;
  }

  // ---------- какие файлы кладутся в проект ----------
  static bool _wantsFlutter(String plat) => plat.toLowerCase().contains('flutter');
  static bool _wantsWeb(String plat) => plat.toLowerCase().contains('сайт');
  Map? _info(String id) {
    try {
      return jsonDecode(File(pth.join(Desk.i.root, 'library', id, 'info.json')).readAsStringSync()) as Map;
    } catch (_) {
      return null;
    }
  }

  List<String> _withUses(List<String> ids) {
    final seen = <String>[];
    void add(String id) {
      if (seen.contains(id)) return;
      final i = _info(id);
      if (i == null) return;
      for (final u in (i['uses'] as List? ?? [])) {
        add('$u');
      }
      seen.add(id);
    }

    ids.forEach(add);
    return seen;
  }

  List<_File> _componentFiles(String plat, List<String> ids) {
    final out = <_File>[];
    void put(String rel, String dest, String group) {
      final f = File(pth.join(Desk.i.root, rel));
      if (f.existsSync()) out.add(_File(dest, f.readAsBytesSync(), group, rel));
    }

    if (_wantsFlutter(plat)) {
      for (final n in ['tokens.dart', 'colors.dart', 'sizes.dart']) {
        put('library/_tokens/$n', 'lib/ui/$n', 'tokens');
      }
    }
    if (_wantsWeb(plat)) put('library/_tokens/tokens.css', 'studio/tokens.css', 'tokens');
    for (final id in _withUses(ids)) {
      final i = _info(id)!;
      if (_wantsFlutter(plat) && i['flutter'] != null) put('library/$id/${i['flutter']}', 'lib/ui/${pth.basename('${i['flutter']}')}', id);
      final web = i['web'];
      if (_wantsWeb(plat) && web is Map) {
        for (final k in ['css', 'js']) {
          if (web[k] != null) put('library/$id/${web[k]}', 'studio/${pth.basename('${web[k]}')}', id);
        }
      }
    }
    return out;
  }

  static String _studioJson(String name, String plat, List<String> uses) =>
      '${const JsonEncoder.withIndent('  ').convert({'studio': 1, 'name': name, 'platform': plat, 'uses': uses})}\n';
  static String _rulesTemplate(String name, String plat, List<String> uses) =>
      '# $name: правила проекта\n\nСначала прочитай правила Студии: AGENTS.md в этом репозитории. Эти правила их дополняют и не отменяют.\n\nПлатформа: $plat.\nКомпоненты из Студии: ${uses.isEmpty ? 'пока нет' : uses.join(', ')}.\n\n## Правила\n';
  String _agentsText(String name) {
    var rules = '';
    try {
      rules = File(pth.join(Desk.i.root, 'AGENTS.md')).readAsStringSync();
    } catch (_) {}
    return '# Проект «$name»\n\nЭто проект Студии. Сначала правила Студии (ниже), потом RULES.md этого проекта. Компоненты из Студии лежат в lib/ui (Flutter) и studio (сайт): не придумывай своих.\n\n---\n\n${rules.isEmpty ? '(копия правил Студии не найдена, возьми AGENTS.md из репозитория Студии)' : rules}\n';
  }

  List<_File> _projectFiles(String name, String plat, List<String> uses) => [
        _File('studio.json', utf8.encode(_studioJson(name, plat, uses)), 'meta'),
        _File('AGENTS.md', utf8.encode(_agentsText(name)), 'meta'),
        _File('RULES.md', utf8.encode(_rulesTemplate(name, plat, _withUses(uses))), 'meta'),
        ..._componentFiles(plat, uses),
      ];

  // ---------- один commit со многими файлами ----------
  Future<String?> _commitFiles(String tok, String owner, String repo, String branch, List<_File> files, String message) async {
    if (files.isEmpty) return null;
    final ref = (await _call(tok, 'GET', '/repos/$owner/$repo/git/ref/heads/${_enc(branch)}')).data as Map;
    final head = '${ref['object']['sha']}';
    final base = (await _call(tok, 'GET', '/repos/$owner/$repo/git/commits/$head')).data as Map;
    final items = [];
    for (final f in files) {
      final b = (await _call(tok, 'POST', '/repos/$owner/$repo/git/blobs', {'content': base64Encode(f.content), 'encoding': 'base64'})).data as Map;
      items.add({'path': f.path, 'mode': '100644', 'type': 'blob', 'sha': b['sha']});
    }
    final t = (await _call(tok, 'POST', '/repos/$owner/$repo/git/trees', {'base_tree': base['tree']['sha'], 'tree': items})).data as Map;
    final c = (await _call(tok, 'POST', '/repos/$owner/$repo/git/commits', {'message': message, 'tree': t['sha'], 'parents': [head]})).data as Map;
    await _call(tok, 'PATCH', '/repos/$owner/$repo/git/refs/heads/${_enc(branch)}', {'sha': c['sha']});
    return '${c['sha']}';
  }

  Future<List<String>> _staleGroups(String tok, String owner, String repo, String branch, Map meta) async {
    final have = await _tree(tok, owner, repo, branch);
    final stale = <String>{};
    for (final f in _componentFiles('${meta['platform'] ?? ''}', [for (final u in (meta['uses'] as List? ?? [])) '$u'])) {
      if (have[f.path] != _blobSha(f.content)) stale.add(f.group);
    }
    return stale.toList();
  }

  // ---------- список проектов ----------
  Future<void> load({bool force = false}) async {
    if (!connected || loading) return;
    if (!force && items != null && at != null && DateTime.now().difference(at!).inSeconds < 60) return;
    loading = true;
    err = '';
    notifyListeners();
    final e = await _run(() async {
      final (tok, owner) = _need();
      final repos = <Map>[];
      for (var page = 1; page <= 5; page++) {
        final r = (await _call(tok, 'GET', '/user/repos?per_page=100&page=$page&sort=pushed&affiliation=owner')).data as List;
        repos.addAll(r.cast<Map>());
        if (r.length < 100) break;
      }
      final list = repos.where((x) => x['fork'] != true && x['archived'] != true).toList();
      final self = await _selfName();
      final out = List<GhRepo?>.filled(list.length, null);
      var next = 0;
      Future<void> worker() async {
        while (next < list.length) {
          final k = next++;
          final r = list[k];
          final name = '${r['name']}', full = '${r['full_name']}', pushed = '${r['pushed_at'] ?? ''}';
          Map? meta;
          var own = name == self;
          if (!own) {
            final prev = _meta[full];
            if (prev != null && prev.$1 == pushed) {
              meta = prev.$2;
              own = prev.$3;
            } else {
              meta = await _studioMeta(tok, owner, name);
              if (meta == null && self == null) {
                own = await _readFile(tok, owner, name, 'tools/build-flutter.js') != null && await _readFile(tok, owner, name, 'studio/main.js') != null;
              }
              _meta[full] = (pushed, meta, own);
            }
          }
          var old = <String>[];
          if (meta != null) {
            try {
              old = await _staleGroups(tok, owner, name, '${r['default_branch']}', meta);
            } catch (_) {}
          }
          out[k] = GhRepo(
              id: name,
              name: '${meta?['name'] ?? name}',
              priv: r['private'] == true,
              plat: '${meta?['platform'] ?? ''}',
              uses: [for (final u in (meta?['uses'] as List? ?? [])) '$u'],
              old: old,
              when: pushed,
              studio: meta != null,
              self: own,
              lang: '${r['language'] ?? ''}',
              branch: '${r['default_branch']}',
              url: '${r['html_url']}');
        }
      }

      await Future.wait(List.generate(list.isEmpty ? 0 : (list.length < 8 ? list.length : 8), (_) => worker()));
      final res = out.whereType<GhRepo>().toList()..sort((a, b) => (b.studio ? 1 : 0) - (a.studio ? 1 : 0) != 0 ? (b.studio ? 1 : 0) - (a.studio ? 1 : 0) : b.when.compareTo(a.when));
      items = res;
      at = DateTime.now();
    });
    loading = false;
    if (e != null) err = e;
    notifyListeners();
  }

  Future<Map> _metaOf(String tok, String owner, String id) async {
    final m = await _studioMeta(tok, owner, id);
    if (m == null) throw GhError('В репозитории нет studio.json: это не проект Студии.');
    return m;
  }

  Future<(GhDetail?, String?)> detail(String id, String branch) async {
    GhDetail? d;
    final e = await _run(() async {
      final (tok, owner) = _need();
      final meta = await _metaOf(tok, owner, id);
      final res = await Future.wait([
        _call(tok, 'GET', '/repos/$owner/$id/commits?per_page=4', null, [409]),
        _readFile(tok, owner, id, 'RULES.md'),
        _staleGroups(tok, owner, id, branch.isEmpty ? 'HEAD' : branch, meta),
      ]);
      final cr = res[0] as _Res;
      final commits = cr.ok
          ? [for (final c in cr.data as List) GhCommit('${c['commit']['message']}'.split('\n').first, '${c['commit']['author']?['date'] ?? ''}')]
          : <GhCommit>[];
      final rf = res[1] as _File?;
      final rules = rf == null
          ? <String>[]
          : utf8.decode(rf.content).split('\n').where((l) => RegExp(r'^\s*-\s+').hasMatch(l)).map((l) => l.replaceFirst(RegExp(r'^\s*-\s+'), '').trim()).toList();
      d = GhDetail(commits, rules, res[2] as List<String>);
    });
    return (d, e);
  }

  Future<String?> create({required String name, required String plat, required List<String> uses, required bool priv, void Function(int)? onStep}) => _run(() async {
        final (tok, _) = _need();
        final id = ghSlug(name);
        if (name.trim().isEmpty || id.isEmpty) throw GhError('Нужно название.');
        if (!ghPlatforms.contains(plat)) throw GhError('Неверная платформа.');
        onStep?.call(0);
        final r = (await _call(tok, 'POST', '/user/repos', {'name': id, 'private': priv, 'auto_init': true, 'description': 'Проект Студии «${name.trim()}»'})).data as Map;
        onStep?.call(1);
        final files = _projectFiles(name.trim(), plat, uses);
        onStep?.call(2);
        await _commitFiles(tok, '${r['owner']['login']}', '${r['name']}', '${r['default_branch']}', files, 'Студия: проект создан');
        onStep?.call(3);
        _drop();
      });

  /// Подключить готовый репозиторий: чужие файлы не трогаем, добавляем только то, чего нет.
  Future<String?> connect({required String id, required String branch, required String plat, required List<String> uses}) => _run(() async {
        final (tok, owner) = _need();
        if (!ghPlatforms.contains(plat)) throw GhError('Неверная платформа.');
        final b = branch.isEmpty ? 'main' : branch;
        final have = await _tree(tok, owner, id, b);
        final files = _projectFiles(id, plat, uses).where((f) => f.path == 'studio.json' || !have.containsKey(f.path)).toList();
        await _commitFiles(tok, owner, id, b, files, 'Студия: репозиторий подключён');
        _meta.remove('$owner/$id');
        _drop();
      });

  Future<(String?, String?)> rename(String id, String to) async {
    String? nid;
    final e = await _run(() async {
      final (tok, owner) = _need();
      final n = ghSlug(to);
      if (n.isEmpty) throw GhError('Нужно название.');
      final meta = await _studioMeta(tok, owner, id);
      var name = id, branch = 'HEAD';
      if (n != id) {
        final r = (await _call(tok, 'PATCH', '/repos/$owner/$id', {'name': n})).data as Map;
        name = '${r['name']}';
        branch = '${r['default_branch']}';
      }
      if (meta != null) {
        if (branch == 'HEAD') branch = '${((await _call(tok, 'GET', '/repos/$owner/$name')).data as Map)['default_branch']}';
        final j = {...meta, 'name': to.trim()};
        await _commitFiles(tok, owner, name, branch, [_File('studio.json', utf8.encode('${const JsonEncoder.withIndent('  ').convert(j)}\n'), 'meta')], 'Студия: проект переименован');
      }
      _meta.remove('$owner/$id');
      _drop();
      nid = name;
    });
    return (nid, e);
  }

  Future<String?> setPrivate(String id, bool priv) => _run(() async {
        final (tok, owner) = _need();
        await _call(tok, 'PATCH', '/repos/$owner/$id', {'private': priv});
        _drop();
      });

  Future<String?> remove(String id, String confirm) => _run(() async {
        final (tok, owner) = _need();
        if (confirm.trim() != id) throw GhError('Название не совпало.');
        await _call(tok, 'DELETE', '/repos/$owner/$id');
        _meta.remove('$owner/$id');
        _drop();
      });

  /// Все версии файла Студии, какие были в её истории git (и они же с переносами строк Windows).
  /// Файл проекта, равный одной из них, просто устарел; не равный ни одной — правили в самом проекте.
  Future<Set<String>> _history(String rel) async {
    final out = <String>{};
    if (rel.isEmpty) return out;
    try {
      final r = await Process.run('git', ['log', '--all', '--format=', '--raw', '--no-abbrev', '--', rel], workingDirectory: Desk.i.root, stdoutEncoding: utf8);
      if (r.exitCode != 0) return out;
      for (final m in RegExp(r'^:\S+ \S+ ([0-9a-f]{40}) ([0-9a-f]{40})', multiLine: true).allMatches('${r.stdout}')) {
        out..add(m[1]!)..add(m[2]!);
      }
      out.remove('0' * 40);
      for (final sha in [...out]) {
        final b = await Process.run('git', ['cat-file', 'blob', sha], workingDirectory: Desk.i.root, stdoutEncoding: null);
        if (b.exitCode != 0) continue;
        final lf = b.stdout as List<int>;
        final crlf = <int>[];
        for (var i = 0; i < lf.length; i++) {
          if (lf[i] == 10 && (i == 0 || lf[i - 1] != 13)) crlf.add(13);
          crlf.add(lf[i]);
        }
        out.add(_blobSha(crlf));
      }
    } catch (_) {}
    return out;
  }

  Future<(List<_File>, Map<String, String>)> _toUpdate(String tok, String owner, String id, String branch, List<String>? groups) async {
    final meta = await _metaOf(tok, owner, id);
    final have = await _tree(tok, owner, id, branch);
    final files = _componentFiles('${meta['platform'] ?? ''}', [for (final u in (meta['uses'] as List? ?? [])) '$u'])
        .where((f) => have[f.path] != _blobSha(f.content) && (groups == null || groups.isEmpty || groups.contains(f.group)))
        .toList();
    return (files, have);
  }

  /// Файлы проекта, которые «Обновить» затрёт, хотя их правили в самом проекте (их нет в истории Студии).
  Future<(List<String>, String?)> editedInProject(String id, String branch, List<String>? groups) async {
    final out = <String>[];
    final e = await _run(() async {
      final (tok, owner) = _need();
      final (files, have) = await _toUpdate(tok, owner, id, branch, groups);
      for (final f in files) {
        final cur = have[f.path];
        if (cur != null && !(await _history(f.src)).contains(cur)) out.add(f.path);
      }
    });
    return (out, e);
  }

  Future<(int, String?)> update(String id, String branch, List<String>? groups, {Set<String> skip = const {}}) async {
    var n = 0;
    final e = await _run(() async {
      final (tok, owner) = _need();
      final files = (await _toUpdate(tok, owner, id, branch, groups)).$1.where((f) => !skip.contains(f.path)).toList();
      if (files.isEmpty) return;
      await _commitFiles(tok, owner, id, branch, files, 'Студия: обновлены компоненты');
      n = files.length;
      _drop();
    });
    return (n, e);
  }

  Future<String?> setUses(String id, String branch, List<String> uses) => _run(() async {
        final (tok, owner) = _need();
        final meta = await _metaOf(tok, owner, id);
        final plat = '${meta['platform'] ?? ''}';
        final old = _withUses([for (final u in (meta['uses'] as List? ?? [])) '$u']).toSet();
        final fresh = _componentFiles(plat, uses).where((f) => f.group == 'tokens' || !old.contains(f.group)).toList();
        await _commitFiles(tok, owner, id, branch, [_File('studio.json', utf8.encode(_studioJson('${meta['name']}', plat, uses)), 'meta'), ...fresh], 'Студия: изменён список компонентов');
        _meta.remove('$owner/$id');
        _drop();
      });

  Future<String?> addRule(String id, String text) => _run(() async {
        final (tok, owner) = _need();
        if (text.trim().isEmpty) throw GhError('Пустое правило.');
        final line = '- ${text.replaceAll(RegExp(r'\s+'), ' ').trim()}\n';
        final f = await _readFile(tok, owner, id, 'RULES.md');
        final next = (f != null ? '${utf8.decode(f.content).replaceFirst(RegExp(r'\s*$'), '')}\n' : '# Правила проекта\n\n## Правила\n') + line;
        await _call(tok, 'PUT', '/repos/$owner/$id/contents/RULES.md', {
          'message': 'Студия: новое правило проекта',
          'content': base64Encode(utf8.encode(next)),
          if (f != null) 'sha': f.group,
        });
      });

  @override
  void dispose() {
    _timer?.cancel();
    _auto?.cancel();
    super.dispose();
  }
}
