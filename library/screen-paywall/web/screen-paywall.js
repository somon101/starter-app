// Экран подписки: <div data-pay="0|1|2"></div> — 0 выбран «Год», 1 «Навсегда», 2 оформлено. Нужны icons.js и toast.js.
(() => {
const ic = (n, s, c) => (window.sIcon ? sIcon(n, s, !!c) : '');
const SL=[['bell','Напомним о каждой цели','Напомним в нужный момент, чтобы вы не сбились с пути.'],['target','Цели без ограничений','Ставьте сколько угодно целей и делите их на шаги.'],['chart','Подробная статистика','Смотрите, как растёт прогресс по неделям и месяцам.'],['sparkles','Умные подсказки','Подскажем, какой шаг сделать сегодня.'],['star','Темы и значки','Оформите цели так, как нравится вам.'],['gift','Новое — первыми','Новые возможности приходят к вам раньше всех.']];
const PL=[['w','Неделя','Чтобы попробовать','249 ₽','','в неделю'],['y','Год','166 ₽ в месяц','1 990 ₽','<span class="chip chip--ok">−85%</span>','в год'],['l','Навсегда','Без подписки','5 990 ₽','<span class="chip chip--run">Один раз</span>','']];
const CHK='<i><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7.5"/></svg></i>';
function pay(ph,state){
 const s={plan:state===1?'l':'y',slide:0,sheet:false,done:state===2};let tm;
 const toast=t=>{if(window.toast)window.toast(t)};
 const draw=()=>{clearInterval(tm);const P=PL.find(p=>p[0]===s.plan);
  if(s.done){ph.innerHTML=`<div class="pw"><div class="pw__hd"><span class="pw__lg">${ic('target',24,1)}</span><span class="pw__nm"><b>Цели PRO</b><span>Подписка включена</span></span><button class="circ" aria-label="Закрыть" title="Закрыть" data-a="x">${ic('close',20)}</button></div>
   <div class="pw__ok"><span class="pw__hero">${ic('check-circle',48,1)}</span><h2>PRO включён</h2><p>Тариф «${P[1]}» оформлен. Все возможности уже доступны.</p></div><div class="pw__sp"></div><button class="btn btn--primary btn--wide" data-a="x">Продолжить</button></div>`;return}
  ph.innerHTML=`<div class="pw">
   <div class="pw__hd"><span class="pw__lg">${ic('target',24,1)}</span><span class="pw__nm"><b>Цели PRO</b><span>Все возможности</span></span><button class="circ" aria-label="Закрыть" title="Закрыть" data-a="x">${ic('close',20)}</button></div>
   <div class="pw__cr">${SL.map(x=>`<div class="pw__sl"><span class="pw__hero">${ic(x[0],36,1)}</span><h2>${x[1]}</h2><p>${x[2]}</p></div>`).join('')}</div>
   <div class="pw__dots">${SL.map((x,i)=>`<button class="${i===s.slide?'on':''}" data-d="${i}" aria-label="Слайд ${i+1}"></button>`).join('')}</div>
   <div class="opts">${PL.map(p=>`<div class="opt${p[0]===s.plan?' opt--on':''}" data-p="${p[0]}" role="radio" aria-checked="${p[0]===s.plan}"><span class="pw__pm"><b>${p[1]}${p[4]}</b><small>${p[2]}</small></span><span class="pw__pr"><b>${p[3]}</b>${p[5]?`<small>${p[5]}</small>`:''}</span>${CHK}</div>`).join('')}</div>
   <div class="pw__sp"></div>
   <button class="btn btn--primary btn--wide" data-a="buy">Оформить за ${P[3]}</button>
   <div class="pw__ft"><button data-a="rest">Восстановить</button>·<button data-a="promo">Промокод</button>·<button data-a="terms">Условия</button></div>
  </div>`+(s.sheet?`<div class="sheet-bg" data-a="close"></div><div class="sheet"><h3>Промокод</h3><p>Введите код, скидка применится к выбранному тарифу.</p><label class="field"><input placeholder="Например, GOAL2027" aria-label="Промокод"></label><button class="btn btn--primary btn--wide" data-a="apply">Применить</button></div>`:'');
  const cr=ph.querySelector('.pw__cr');cr.scrollLeft=s.slide*(cr.clientWidth);
  cr.onscroll=()=>{const i=Math.round(cr.scrollLeft/(cr.scrollWidth/SL.length));if(i!==s.slide){s.slide=i;ph.querySelectorAll('.pw__dots button').forEach((b,k)=>b.classList.toggle('on',k===i))}};
  const go=i=>{const w=cr.scrollWidth/SL.length;cr.scrollTo({left:i*w,behavior:'smooth'})};
  ph._go=go;
  tm=setInterval(()=>{if(!ph.isConnected||s.sheet)return;go((s.slide+1)%SL.length)},3500);
  cr.onpointerdown=()=>clearInterval(tm);};
 ph.onclick=e=>{const d=e.target.closest('[data-d]');if(d){clearInterval(tm);ph._go(+d.dataset.d);return}
  const p=e.target.closest('[data-p]');if(p){s.plan=p.dataset.p;draw();return}
  const b=e.target.closest('[data-a]');if(!b)return;const a=b.dataset.a;
  if(a==='buy'){s.done=true;draw()}else if(a==='x'){toast(s.done?'Закрыто':'Закрыто без покупки')}
  else if(a==='rest')toast('Покупок не найдено');else if(a==='terms')toast('Откроются условия');
  else if(a==='promo'){s.sheet=true;draw();ph.querySelector('.sheet input').focus({preventScroll:true})}
  else if(a==='close'){s.sheet=false;draw()}
  else if(a==='apply'){const v=ph.querySelector('.sheet input').value.trim();s.sheet=false;draw();toast(v?'Промокод применён':'Введите промокод')}};
 draw();}
const go = () => document.querySelectorAll('[data-pay]').forEach((x) => { if (!x.dataset.on) { x.dataset.on = 1; pay(x, +x.dataset.pay || 0); } });
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', go); else go();
})();
