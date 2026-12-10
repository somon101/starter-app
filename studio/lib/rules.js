// Правила (AGENTS.md, RULES.md проекта) <-> список для редактора. Работает и в Node, и в окне Студии.
// Формат: «## Раздел», «1. **Заголовок.** Пояснение», подпункты «   - текст».
(function (root) {
  function parseRules(md) {
    const lines = String(md || '').replace(/\r/g, '').split('\n');
    const doc = { preamble: [], sections: [] };
    let sec = null, rule = null;
    for (const l of lines) {
      let m;
      if ((m = l.match(/^##\s+(.*)$/))) { sec = { name: m[1].trim(), intro: [], rules: [] }; doc.sections.push(sec); rule = null; continue; }
      if (!sec) { doc.preamble.push(l); continue; }
      if ((m = l.match(/^\d+\.\s+\*\*(.+?)\*\*\s*(.*)$/))) {
        rule = { t: m[1].trim().replace(/\.$/, ''), x: m[2].trim(), s: [] };
        sec.rules.push(rule);
        continue;
      }
      if (rule && (m = l.match(/^\s+[-*]\s+(.*)$/))) { rule.s.push(m[1].trim()); continue; }
      if (!l.trim()) continue;
      if (rule && /^\s+/.test(l)) { rule.x = (rule.x + ' ' + l.trim()).trim(); continue; }
      if (!rule) sec.intro.push(l.trim());
      else rule.x = (rule.x + ' ' + l.trim()).trim(); // текст без отступа после правила тоже считаем пояснением
    }
    doc.preamble = doc.preamble.join('\n').trim();
    return doc;
  }

  function serializeRules(doc) {
    const out = [doc.preamble.trim(), ''];
    for (const s of doc.sections) {
      out.push(`## ${s.name}`, '');
      if (s.intro && s.intro.length) out.push(s.intro.join(' '), '');
      s.rules.forEach((r, i) => {
        const t = r.t.trim(), end = /[.!?:…]$/.test(t) ? '' : '.';
        out.push(`${i + 1}. **${t}${end}**${r.x.trim() ? ' ' + r.x.trim().replace(/\n+/g, ' ') : ''}`);
        for (const x of r.s) if (x.trim()) out.push(`   - ${x.trim().replace(/\n+/g, ' ')}`);
      });
      if (s.rules.length) out.push('');
    }
    return out.join('\n').replace(/\n{3,}/g, '\n\n').trimEnd() + '\n';
  }

  const api = { parseRules, serializeRules };
  if (typeof module !== 'undefined' && module.exports) module.exports = api;
  else Object.assign(root, api);
})(typeof window !== 'undefined' ? window : globalThis);
