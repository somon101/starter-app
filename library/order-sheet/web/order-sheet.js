// Заказ оформлен: значок-печать (успех, ожидание, ошибка), заголовок, таблица деталей и главная кнопка.
// Сам находит <div class="os" data-order="ok|wait|bad|long">. Свои данные: StudioOrder.mount(el, {kind, title, rows: [[подпись, значение]], action, onAction}).
(() => {
  const pts = [];
  for (let i = 0; i < 48; i++) { const a = (i / 48) * Math.PI * 2, r = 26 + 3.2 * Math.cos(a * 8); pts.push((32 + r * Math.cos(a)).toFixed(1) + ' ' + (32 + r * Math.sin(a)).toFixed(1)); }
  const BADGE = '<svg viewBox="0 0 64 64" aria-hidden="true"><path class="sh" d="M' + pts.join(' L') + 'Z" stroke-linejoin="round"/>';
  const MK = { ok: '<path class="mk" d="M22 33l7 7 13-15"/>', wait: '<path class="mk" d="M32 20v13l8 5"/>', bad: '<path class="mk" d="M24 24l16 16M40 24L24 40"/>' };
  const D = {
    ok: { kind: 'ok', title: 'Заказ успешно оформлен', rows: [['Номер заказа', '57625869'], ['Способ оплаты', 'Apple Pay'], ['Дата и время', '01.02.2024 23:46'], ['Сумма', '129 $']], action: 'Перейти в аккаунт', note: 'Открывается личный кабинет' },
    wait: { kind: 'wait', title: 'Заказ ожидает оплаты', rows: [['Номер заказа', '57625870'], ['Способ оплаты', 'Карта •• 4242'], ['Дата и время', '01.02.2024 23:48'], ['Сумма', '129 $']], action: 'Оплатить', note: 'Открывается оплата' },
    bad: { kind: 'bad', title: 'Не удалось оформить заказ', rows: [['Номер заказа', '57625871'], ['Способ оплаты', 'Apple Pay'], ['Причина', 'Недостаточно средств'], ['Сумма', '129 $']], action: 'Попробовать снова', note: 'Повторная попытка' },
    long: { kind: 'ok', title: 'Заказ на оборудование для офиса успешно оформлен', rows: [['Номер заказа', '57625869-ДС-2024-0001'], ['Способ оплаты', 'Банковский перевод по счёту организации'], ['Дата и время', '01.02.2024 23:46'], ['Сумма', '1 294 500 $']], action: 'Перейти в личный аккаунт', note: 'Открывается личный кабинет' },
  };
  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);

  function mount(el, opt = {}) {
    const d = { ...D[opt.preset] || D.ok, ...opt };
    const k = MK[d.kind] ? d.kind : 'ok';
    el.classList.add('os');
    el.classList.remove('os--ok', 'os--wait', 'os--bad');
    el.classList.add('os--' + k);
    el.innerHTML = `<div class="os__gr"></div><div class="os__bd">${BADGE}${MK[k]}</svg></div><h3 class="os__t">${esc(d.title)}</h3>
    <div class="os__tb">${d.rows.map(([a, b]) => `<div class="os__r"><span>${esc(a)}</span><b>${esc(b)}</b></div>`).join('')}</div><button class="os__go">${esc(d.action)}</button>`;
    const go = el.querySelector('.os__go');
    let t;
    go.addEventListener('click', () => {
      if (d.onAction) return d.onAction();
      el.dispatchEvent(new CustomEvent('action', { bubbles: true }));
      if (!d.note) return;
      go.textContent = d.note; clearTimeout(t); t = setTimeout(() => (go.textContent = d.action), 1400);
    });
  }
  window.StudioOrder = { mount };
  document.querySelectorAll('.os[data-order]').forEach((el) => mount(el, { preset: el.dataset.order }));
})();
