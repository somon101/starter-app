// Звуки Студии: sSound('tick') — щелчок выбора, sSound('done') — успех, sSound('count') — счёт суммы.
// Звуки рисуются в коде по одному рецепту с Dart (sounds.dart), без файлов и интернета. sSoundOn(false) — выключить все.
(() => {
  const SR = 44100;
  // рецепт: [вид, начало с, ...] tone: f, f2 (0 — без скольжения), волна, атака, пик, спад; noise: длина, пик, частота, Q
  const SOUNDS = {
    tick: { name: 'Щелчок выбора', when: 'Смена счёта, выбор из списка', parts: [['tone', 0, 2900, 0, 'square', 0.001, 0.12, 0.018], ['noise', 0, 0.012, 0.1, 4000, 2]] },
    done: { name: 'Успех', when: 'Платёж прошёл: глухой удар и колокольчик', parts: [
      ['tone', 0, 115, 60, 'sine', 0.003, 0.6, 0.35], ['noise', 0, 0.05, 0.15, 900, 0.7],
      ...[[293.7, 0.16, 1.6], [440, 0.1, 1.4], [587.3, 0.12, 1.8], [740, 0.12, 2]].flatMap(([f, v, d]) => [['tone', 0.01, f, 0, 'sine', 0.004, v, d], ['tone', 0.01, f * 2.76, 0, 'sine', 0.002, v * 0.25, d * 0.35]]),
    ] },
    count: { name: 'Счёт суммы', when: 'Тихие щелчки, пока сумма докручивается', parts: (() => { const p = []; let t = 0; for (let i = 0; i < 14; i++) { p.push(['tone', t, 1400 + i * 30, 0, 'sine', 0.001, 0.05, 0.02]); t += (70 + i * 6) / 1000; } return p; })() },
  };
  const envAt = (x, a, peak, d) => (x < 0 ? 0 : x < a ? 0.0001 + (peak - 0.0001) * (x / a) : x < a + d ? peak * Math.pow(0.0001 / peak, (x - a) / d) : 0);
  function render(name) {
    const parts = SOUNDS[name].parts;
    let len = 0;
    for (const p of parts) len = Math.max(len, p[0] === 'tone' ? p[1] + p[5] + p[7] : p[1] + 0.004 + p[2]);
    const n = Math.ceil((len + 0.02) * SR), out = new Float64Array(n);
    let seed = 1;
    for (const p of parts) {
      const s0 = Math.floor(p[1] * SR);
      if (p[0] === 'tone') {
        const [, , f, f2, wave, a, peak, d] = p;
        let ph = 0;
        for (let i = s0; i < n; i++) {
          const x = (i - s0) / SR; if (x > a + d) break;
          const fr = f2 ? f * Math.pow(f2 / f, x / (a + d)) : f;
          ph += fr / SR; ph -= Math.floor(ph);
          const w = wave === 'square' ? (ph < 0.5 ? 1 : -1) : wave === 'triangle' ? 1 - 4 * Math.abs(ph - 0.5) : Math.sin(2 * Math.PI * ph);
          out[i] += w * envAt(x, a, peak, d);
        }
      } else {
        const [, , dur, peak, f, q] = p;
        const w0 = 2 * Math.PI * f / SR, al = Math.sin(w0) / (2 * q), a0 = 1 + al;
        const b0 = al / a0, b2 = -al / a0, a1 = -2 * Math.cos(w0) / a0, a2 = (1 - al) / a0;
        let x1 = 0, x2 = 0, y1 = 0, y2 = 0;
        for (let i = s0; i < n; i++) {
          const x = (i - s0) / SR; if (x > 0.004 + dur) break;
          seed = (seed * 16807) % 2147483647;
          const v = seed / 1073741823.5 - 1, y = b0 * v + b2 * x2 - a1 * y1 - a2 * y2;
          x2 = x1; x1 = v; y2 = y1; y1 = y;
          out[i] += y * envAt(x, 0.004, peak, dur);
        }
      }
    }
    for (let i = 0; i < n; i++) out[i] = Math.max(-1, Math.min(1, out[i]));
    return out;
  }
  let ac, on = true;
  const cache = {};
  function sSound(name) {
    if (!on || !SOUNDS[name]) return;
    ac = ac || new (window.AudioContext || window.webkitAudioContext)();
    if (ac.state === 'suspended') ac.resume();
    if (!cache[name]) { const d = render(name), b = ac.createBuffer(1, d.length, SR); b.getChannelData(0).set(d); cache[name] = b; }
    const s = ac.createBufferSource(); s.buffer = cache[name]; s.connect(ac.destination); s.start();
  }
  window.SSounds = SOUNDS;
  window.sSound = sSound;
  window.sSoundRender = render;
  window.sSoundOn = (v) => { on = !!v; };

  // карточка «Звуки»: <div class="sndl" data-sounds></div> — список звуков с кнопкой «послушать»
  const ic = (n, s) => (window.sIcon ? sIcon(n, s) : '');
  function mount(el) {
    el.innerHTML = Object.entries(SOUNDS).map(([k, s]) => `<div class="sndl__r"><button class="sndl__p" data-snd="${k}" aria-label="Послушать: ${s.name}" title="Послушать">${ic('play', 18)}</button><span class="sndl__m"><b>${s.name}</b><span>${s.when}</span></span><code>${k}</code></div>`).join('');
    el.addEventListener('click', (e) => {
      const b = e.target.closest('[data-snd]'); if (!b) return;
      sSound(b.dataset.snd); b.classList.add('on'); setTimeout(() => b.classList.remove('on'), b.dataset.snd === 'tick' ? 300 : 1400);
    });
  }
  const go = () => document.querySelectorAll('[data-sounds]').forEach((x) => { if (!x.dataset.on) { x.dataset.on = 1; mount(x); } });
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', go); else go();
})();
