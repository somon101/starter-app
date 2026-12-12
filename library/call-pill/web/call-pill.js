// Плашка звонка: трубка, время разговора и волна голоса. Нажатие выключает и включает звук.
// Сам находит <div class="cp" data-call="talk|mute|call|end">. Своё время: StudioCall.mount(el, {state, seconds}).
// Событие "mute" на .cp: detail = true, если звук выключен.
(() => {
  const PH = '<svg class="cp__ic" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><path d="M5 4h3l2 5-2.5 1.5a11 11 0 0 0 5 5L14 13l5 2v3a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2"/></svg>';
  const MIC = '<svg class="cp__mic" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"><rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5.5 11a6.5 6.5 0 0 0 13 0M12 17.5V21M4 4l16 16"/></svg>';
  const H = [8, 14, 20, 12, 24, 16, 26, 18, 22, 10, 16, 12, 8];
  const WAVE = H.map((h, i) => `<i style="--h:${h}px;--d:${(i * -0.17).toFixed(2)}s"></i>`).join('') + '<i class="dot"></i>'.repeat(5);
  const fmt = (s) => Math.floor(s / 60) + ':' + String(Math.floor(s % 60)).padStart(2, '0');

  function mount(cp, opt = {}) {
    const st = { s: opt.state || 'talk', sec: opt.seconds != null ? opt.seconds : opt.state === 'end' ? 42 : 2 };
    cp.setAttribute('role', 'button'); cp.tabIndex = 0; cp.setAttribute('aria-label', 'Звонок');
    cp.innerHTML = `${PH}<span class="cp__t"></span><span class="cp__sp"></span>${MIC}<span class="cp__wv">${WAVE}</span><span class="cp__dots"><i style="--d:0s"></i><i style="--d:.2s"></i><i style="--d:.4s"></i></span>`;
    const t = cp.querySelector('.cp__t');
    const draw = () => {
      cp.className = 'cp' + ({ mute: ' cp--mute', call: ' cp--call', end: ' cp--end' }[st.s] || '');
      t.textContent = st.s === 'call' ? 'Вызов' : st.s === 'end' ? 'Завершён · ' + fmt(st.sec) : fmt(st.sec);
      cp.setAttribute('aria-pressed', st.s === 'mute');
    };
    cp.addEventListener('click', () => {
      if (st.s !== 'talk' && st.s !== 'mute') return;
      st.s = st.s === 'talk' ? 'mute' : 'talk'; draw();
      cp.dispatchEvent(new CustomEvent('mute', { detail: st.s === 'mute', bubbles: true }));
    });
    cp.addEventListener('keydown', (e) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); cp.click(); } });
    const timer = setInterval(() => { if (!cp.isConnected) return clearInterval(timer); if (st.s === 'talk' || st.s === 'mute') { st.sec++; draw(); } }, 1000);
    draw();
  }
  window.StudioCall = { mount };
  document.querySelectorAll('.cp[data-call]').forEach((el) => mount(el, { state: el.dataset.call }));
})();
