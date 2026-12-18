// Экран «Проверка заказа»: <div data-orderrev="0|1|2"></div> — 0 обычно, 1 отправка, 2 готово.
// Стрелка меняет монеты местами (щелчок из «Звуков»), «Подтвердить» отправляет (успех). Нужны icons.js и sounds.js.
(() => {
const ic = (n, s) => (window.sIcon ? sIcon(n, s || 20, false) : '');
const snd = (k) => { if (window.sSound) sSound(k); };
function order(ph,state){
 const s={flip:false,anim:false,enter:true,st:state===1?'busy':state===2?'done':'in'};let tm;
 const draw=()=>{clearTimeout(tm);
  if(s.st==='done'){ph.innerHTML=`<div class="ord"><div class="ord__ok"><span class="ord__hero">${ic('check-circle',80).replace(/<(path|circle)/g,'<$1 pathLength="1"')}</span><h2>Заказ отправлен</h2><p>Обмен займёт пару минут. Мы сообщим, когда он завершится.</p></div><div class="ord__sp"></div><button class="btn btn--primary btn--wide ord__bt" data-a="again">Готово</button></div>`;return}
  const A=['Atmos','0,00025 ETH','a'],B=['Ethereum','0,00025 ETH','b'];const [f,t]=s.flip?[B,A]:[A,B];
  const card=(x,k)=>`<div class="ord__c${s.anim?' '+k:''}"><span class="ord__co ord__co--${x[2]}">${ic('hash',18)}</span><span class="ord__m"><b>${x[0]}</b><span>${x[1]}</span></span></div>`;
  ph.innerHTML=`<div class="ord${s.enter?' go':''}"><div class="ord__hd"><button class="ord__bk" aria-label="Назад" title="Назад">${ic('chevron-left',20)}</button><b>Проверка заказа</b><span></span></div>
   <div class="ord__sw">${card(f,'t')}${card(t,'b')}<button class="ord__ar${s.anim?' sp':''}" data-a="flip" aria-label="Поменять местами" title="Поменять местами">${ic('arrow-right',16)}</button></div>
   <div class="ord__ls" style="margin-top:34px"><div class="ord__r"><span>Получите минимум</span><b>0,0017 USDC</b></div><div class="ord__r"><span>Обмен через</span><b>Defiswap</b></div><div class="ord__r"><span>Комиссия включена</span><b>0,0017 USDC</b></div></div>
   <div class="ord__hr"></div>
   <div class="ord__ls"><div class="ord__r"><span>Получите минимум</span><b>0 BTC</b></div><div class="ord__r"><span>Обмен через</span><b>5,42 USDT</b></div></div>
   <div class="ord__sp"></div>
   <button class="btn btn--primary btn--wide" data-a="ok"${s.st==='busy'?' disabled':''}>${s.st==='busy'?'<span class="btn__spin"></span>':''}Подтвердить</button></div>`;
  if(s.st==='busy')tm=setTimeout(()=>{s.st='done';s.enter=false;snd('done');draw()},1300)};
 ph.onclick=e=>{const b=e.target.closest('[data-a]');if(!b||b.disabled)return;const a=b.dataset.a;
  s.anim=false;s.enter=false;if(a==='flip'){s.flip=!s.flip;s.anim=true;snd('tick')}else if(a==='ok')s.st='busy';else if(a==='again'){s.st='in';s.enter=true}draw()};
 draw();}
const go = () => document.querySelectorAll('[data-orderrev]').forEach((x) => { if (!x.dataset.on) { x.dataset.on = 1; x.style.height = '100vh'; order(x, +x.dataset.orderrev || 0); } });
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', go); else go();
})();
