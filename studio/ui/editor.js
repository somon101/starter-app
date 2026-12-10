// Студия: окно «Новый компонент» / «Изменить». Код сайта виден сразу, Dart проверяется в DartPad,
// «Сохранить» пишет папку library/<id>/ и (по желанию) отправляет её в GitHub, где соберётся Flutter-превью.
window.StudioEditor = (() => {
  const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  const ic = (k) => window.studioIcon(k);
  const TR = { а: 'a', б: 'b', в: 'v', г: 'g', д: 'd', е: 'e', ё: 'e', ж: 'zh', з: 'z', и: 'i', й: 'y', к: 'k', л: 'l', м: 'm', н: 'n', о: 'o', п: 'p', р: 'r', с: 's', т: 't', у: 'u', ф: 'f', х: 'h', ц: 'c', ч: 'ch', ш: 'sh', щ: 'sch', ъ: '', ы: 'y', ь: '', э: 'e', ю: 'yu', я: 'ya' };
  const slug = (s) => s.toLowerCase().split('').map((ch) => TR[ch] ?? ch).join('').replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '').slice(0, 40);
  const pascal = (id) => id.split('-').map((x) => x[0] ? x[0].toUpperCase() + x.slice(1) : '').join('') || 'MyWidget';

  let D = null;       // черновик
  let editing = null; // id компонента, который правим (null — новый)
  let idTouched = false;
  let sel = 0;        // выбранный вариант для превью
  let mode = 'html';  // html | dart
  let S, desk, timer;

  function blank() {
    return {
      title: '', id: '', section: 'Компоненты', about: '', rules: '', uses: [], order: 100,
      css: '/* Стили. Только токены: var(--accent), var(--card), var(--radius-pill)… */\n.my-comp {\n  padding: 12px 16px;\n  border-radius: var(--radius-card);\n  background: var(--card);\n  color: var(--ink);\n  border: 1px solid var(--line);\n}\n',
      js: '',
      dart: "// Нужен tokens.dart.\nimport 'package:flutter/material.dart';\nimport 'tokens.dart';\n\nclass MyWidget extends StatelessWidget {\n  const MyWidget(this.text, {super.key});\n  final String text;\n\n  @override\n  Widget build(BuildContext context) {\n    final p = context.pal;\n    return Container(\n      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),\n      decoration: BoxDecoration(\n        color: p.card,\n        borderRadius: BorderRadius.circular(Radii.card),\n        border: Border.all(color: p.line),\n      ),\n      child: Text(text, style: TextStyle(color: p.ink)),\n    );\n  }\n}\n",
      variants: [{ name: 'Обычный', html: '<div class="my-comp">Пример</div>', dart: "const MyWidget('Пример')" }],
    };
  }

  function edit(id) {
    const c = window.Studio.cat.components.find((x) => x.id === id);
    if (!c) return;
    editing = id; idTouched = true; sel = 0; mode = 'html';
    D = {
      title: c.title, id: c.id, section: c.section, about: c.about, rules: c.rules.join('\n'), uses: [...c.uses], order: c.order,
      css: c.web.css ? c.web.css.code : '', js: c.web.js ? c.web.js.code : '', dart: c.flutter ? c.flutter.code : '',
      variants: c.variants.map((v) => ({ name: v.name, html: v.html, dart: v.dart })), height: c.height, wide: c.wide,
    };
  }

  function draftComp() {
    return {
      id: D.id || 'new-component', title: D.title || 'Новый компонент', section: D.section, about: D.about, rules: [], uses: D.uses, variants: D.variants,
      web: { css: { file: 'web/x.css', code: D.css }, js: D.js.trim() ? { file: 'web/x.js', code: D.js } : null },
      flutter: { file: 'flutter/x.dart', code: D.dart },
    };
  }

  function sectionsList() {
    const set = new Set(['Компоненты', 'Анимации', 'Шаблоны', ...S.cat.components.map((c) => c.section)]);
    return [...set];
  }

  function area(name, value, rows, lang) {
    return `<textarea class="code-in" data-f="${name}" rows="${rows}" spellcheck="false" data-lang="${lang || ''}">${esc(value)}</textarea>`;
  }

  function render(B, state, d) {
    S = state; desk = d;
    if (!D) { D = blank(); editing = null; idTouched = false; sel = 0; mode = 'html'; }
    const others = S.cat.components.filter((c) => c.id !== editing);
    B.innerHTML = `<div class="ed">
      <form class="ed-form" id="edf" autocomplete="off">
        <section class="ed-s"><h3>Основное</h3>
          <label class="fl"><span>Название в Студии</span><input type="text" data-f="title" value="${esc(D.title)}" placeholder="Например, Карточка товара" required></label>
          <label class="fl"><span>Имя папки (латиницей)</span><input type="text" data-f="id" value="${esc(D.id)}" placeholder="product-card" ${editing ? 'readonly' : ''} required></label>
          <label class="fl"><span>Категория</span><select data-f="section">${sectionsList().map((s) => `<option${s === D.section ? ' selected' : ''}>${esc(s)}</option>`).join('')}<option value="__new">Новая категория…</option></select></label>
          <label class="fl" id="newsec" hidden><span>Новая категория</span><input type="text" data-f="sectionNew" placeholder="Например, Формы"></label>
          <label class="fl"><span>Что это и когда использовать</span><textarea data-f="about" rows="2">${esc(D.about)}</textarea></label>
          <label class="fl"><span>Правила (каждое с новой строки)</span><textarea data-f="rules" rows="3">${esc(D.rules)}</textarea></label>
          <div class="fl"><span>Использует другие компоненты</span><div class="opts">${others.map((c) => `<label><input type="checkbox" data-use="${esc(c.id)}"${D.uses.includes(c.id) ? ' checked' : ''}>${esc(c.title)}</label>`).join('') || '<span class="note">нет</span>'}</div></div>
        </section>
        <section class="ed-s"><h3>Сайт: HTML, CSS, JS</h3>
          <label class="fl"><span>CSS компонента</span>${area('css', D.css, 8, 'css')}</label>
          <label class="fl"><span>JS (поведение, если нужно)</span>${area('js', D.js, 4, 'js')}</label>
        </section>
        <section class="ed-s"><h3>Flutter: Dart</h3>
          <label class="fl"><span>Dart-файл компонента (один файл, без сторонних пакетов)</span>${area('dart', D.dart, 14, 'dart')}</label>
        </section>
        <section class="ed-s"><h3>Варианты</h3>
          ${D.variants.map((v, i) => `<div class="var${i === sel ? ' on' : ''}" data-vi="${i}">
            <div class="var-h"><input type="text" data-v="name" data-i="${i}" value="${esc(v.name)}" aria-label="Название варианта"><button type="button" class="pill sm" data-vsel="${i}">${i === sel ? 'В превью' : 'Показать'}</button>${D.variants.length > 1 ? `<button type="button" class="icb" data-vdel="${i}" title="Удалить вариант">${ic('x')}</button>` : ''}</div>
            <label class="fl"><span>HTML варианта</span><textarea class="code-in" data-v="html" data-i="${i}" rows="3" spellcheck="false">${esc(v.html)}</textarea></label>
            <label class="fl"><span>Dart: одно выражение-виджет</span><textarea class="code-in" data-v="dart" data-i="${i}" rows="2" spellcheck="false">${esc(v.dart)}</textarea></label>
          </div>`).join('')}
          <button type="button" class="pill" data-vadd="1">${ic('plus')}Вариант</button>
        </section>
        <section class="ed-s ed-save">
          ${S.cat.source.git ? '<label class="chk"><input type="checkbox" id="edpush" checked>Отправить в GitHub (там соберётся Flutter-превью)</label>' : ''}
          <p class="err" id="ederr"></p>
          <div class="row-end">${editing ? `<button type="button" class="pill" data-go="${esc(editing)}">Отмена</button>` : '<button type="button" class="pill" data-edreset="1">Очистить</button>'}<button class="pill acc">${ic('check')}${editing ? 'Сохранить изменения' : 'Сохранить компонент'}</button></div>
        </section>
      </form>
      <aside class="ed-pv">
        <div class="seg" id="edmode"><button type="button" data-mode="html" class="${mode === 'html' ? 'on' : ''}">HTML</button><button type="button" data-mode="dart" class="${mode === 'dart' ? 'on' : ''}">Flutter (DartPad)</button></div>
        <div class="note">Вариант: <b id="edvname">${esc((D.variants[sel] || {}).name || '')}</b></div>
        <div id="edstage"></div>
      </aside>
    </div>`;
    document.getElementById('ttl').textContent = editing ? `Изменить: ${D.title}` : 'Новый компонент';
    paintPreview();
  }

  function paintPreview() {
    const box = document.getElementById('edstage');
    if (!box) return;
    const v = D.variants[sel] || D.variants[0];
    document.getElementById('edvname').textContent = v ? v.name : '';
    if (mode === 'html') {
      const c = draftComp();
      const uses = (id, acc = new Set()) => { const x = S.cat.components.find((y) => y.id === id); if (x) for (const u of x.uses) if (!acc.has(u)) { acc.add(u); uses(u, acc); } return acc; };
      const all = new Set(); D.uses.forEach((u) => { all.add(u); uses(u, all); });
      let css = '', js = '';
      for (const id of all) { const x = S.cat.components.find((y) => y.id === id); if (x) { if (x.web.css) css += '\n' + x.web.css.code; if (x.web.js) js += '\n;' + x.web.js.code; } }
      css += '\n' + D.css; js += '\n;' + D.js;
      let f = box.querySelector('iframe.stage');
      if (!f) { box.innerHTML = '<iframe class="stage" sandbox="allow-scripts" title="Превью" style="height:360px"></iframe>'; f = box.querySelector('iframe'); }
      f.srcdoc = window.studioPreviewDoc(c, v ? v.html : '', S.pv, { css, js });
    } else {
      box.innerHTML = `<div class="dart"><div>DartPad соберёт Dart-код этого варианта вместе с токенами и компонентами из «Использует». Нужен интернет.</div>
        <div><button type="button" class="pill acc" data-compile="1">${ic('play')}Компилировать</button></div></div>`;
    }
  }

  function compile() {
    const box = document.getElementById('edstage');
    box.innerHTML = `<iframe class="dartpad" src="https://dartpad.dev/?embed=true&theme=${S.pv}" title="DartPad"></iframe>
      <div class="hint">${ic('play')}Код вставлен. Нажмите <b>Run</b> справа вверху в DartPad. Ошибки видны там же, внизу (Problems).</div>`;
  }

  window.addEventListener('message', (e) => {
    if (e.origin !== 'https://dartpad.dev' || !e.data || e.data.type !== 'ready' || !D) return;
    const f = document.querySelector('#edstage iframe.dartpad');
    if (!f || f.contentWindow !== e.source) return;
    const c = draftComp();
    const cat = { ...S.cat, components: [...S.cat.components.filter((x) => x.id !== c.id), c] };
    f.contentWindow.postMessage({ type: 'sourceCode', sourceCode: window.dartProgram(cat, c, (D.variants[sel] || D.variants[0]).dart, S.pv) }, 'https://dartpad.dev');
  });

  const later = () => { clearTimeout(timer); timer = setTimeout(() => mode === 'html' && paintPreview(), 250); };

  document.addEventListener('input', (e) => {
    const t = e.target;
    if (!D || !t.closest('#edf')) return;
    if (t.dataset.f) {
      const f = t.dataset.f;
      if (f === 'sectionNew') D.section = t.value.trim() || 'Компоненты';
      else if (f !== 'section') D[f] = t.value;
      if (f === 'id') idTouched = true;
      if (f === 'title' && !editing && !idTouched) {
        D.id = slug(t.value);
        const idIn = document.querySelector('[data-f="id"]');
        if (idIn) idIn.value = D.id;
        // имя класса в шаблоне Dart подстраиваем, пока его не меняли руками
        if (/class MyWidget\b|class \w+ extends StatelessWidget/.test(D.dart) && D.variants.length === 1) { /* оставляем как есть: пользователь правит сам */ }
      }
    } else if (t.dataset.v) {
      D.variants[+t.dataset.i][t.dataset.v] = t.value;
      if (t.dataset.v === 'name' && +t.dataset.i === sel) document.getElementById('edvname').textContent = t.value;
    } else if (t.dataset.use) {
      D.uses = [...document.querySelectorAll('[data-use]:checked')].map((x) => x.dataset.use);
    }
    later();
  });
  document.addEventListener('change', (e) => {
    const t = e.target;
    if (!D || t.dataset.f !== 'section') return;
    const nw = document.getElementById('newsec');
    if (t.value === '__new') { nw.hidden = false; nw.querySelector('input').focus(); }
    else { nw.hidden = true; D.section = t.value; }
  });
  // Tab в поле кода вставляет два пробела
  document.addEventListener('keydown', (e) => {
    const t = e.target;
    if (e.key !== 'Tab' || !t.classList || !t.classList.contains('code-in')) return;
    e.preventDefault();
    const s = t.selectionStart;
    t.setRangeText('  ', s, t.selectionEnd, 'end');
    t.dispatchEvent(new Event('input', { bubbles: true }));
  });

  document.addEventListener('click', (e) => {
    const t = e.target;
    if (!D || !t.closest('.ed')) return;
    let el;
    if ((el = t.closest('[data-mode]'))) { mode = el.dataset.mode; document.querySelectorAll('#edmode button').forEach((b) => b.classList.toggle('on', b === el)); paintPreview(); return; }
    if (t.closest('[data-compile]')) { compile(); return; }
    if ((el = t.closest('[data-vsel]'))) { sel = +el.dataset.vsel; rerender(); return; }
    if ((el = t.closest('[data-vdel]'))) { D.variants.splice(+el.dataset.vdel, 1); sel = Math.min(sel, D.variants.length - 1); rerender(); return; }
    if (t.closest('[data-vadd]')) { const last = D.variants[D.variants.length - 1] || {}; D.variants.push({ name: 'Вариант ' + (D.variants.length + 1), html: last.html || '', dart: last.dart || '' }); sel = D.variants.length - 1; rerender(); return; }
    if (t.closest('[data-edreset]')) { D = null; rerender(); }
  });

  function rerender() { const B = document.getElementById('body'); const y = document.getElementById('main').scrollTop; render(B, S, desk); document.getElementById('main').scrollTop = y; }

  document.addEventListener('submit', async (e) => {
    if (e.target.id !== 'edf') return;
    e.preventDefault();
    const err = document.getElementById('ederr');
    err.textContent = '';
    const id = (D.id || '').trim();
    if (!D.title.trim()) return void (err.textContent = 'Нужно название.');
    if (!/^[a-z0-9][a-z0-9-]*$/.test(id)) return void (err.textContent = 'Имя папки: латинские буквы, цифры и дефис.');
    if (!editing && S.cat.components.some((c) => c.id === id)) return void (err.textContent = 'Компонент с таким именем папки уже есть.');
    if (!D.variants.length || D.variants.some((v) => !v.html.trim() || !v.dart.trim())) return void (err.textContent = 'У каждого варианта нужен и HTML, и Dart.');
    if (!D.dart.trim()) return void (err.textContent = 'Нужен Dart-файл компонента.');
    const btn = e.target.querySelector('.pill.acc');
    btn.disabled = true;
    const push = !!(document.getElementById('edpush') || {}).checked;
    const r = await desk.saveComponent({
      id, title: D.title.trim(), section: D.section, order: D.order, about: D.about.trim(),
      rules: D.rules.split('\n').map((x) => x.trim()).filter(Boolean), uses: D.uses,
      css: D.css, js: D.js, dart: D.dart, variants: D.variants, height: D.height, wide: D.wide,
    }, push);
    btn.disabled = false;
    if (!r.ok) { err.textContent = r.error; return; }
    window.studioToast(r.pushed ? 'Сохранено и отправлено. Flutter-превью соберётся за 2–3 минуты' : r.pushError ? 'Сохранено, но не отправлено: ' + r.pushError : 'Компонент сохранён');
    D = null; editing = null;
    window.studioReload(id);
  });

  return { render, edit };
})();
