// Окно «Код подтверждения»: <div data-codeverify></div>. Клетки кода (клавиатура только по нажатию), «Создать код заново»,
// «Продолжить» включается при 6 цифрах. Нужны icons.js и sounds.js.
(() => {
const ic = (n, s) => (window.sIcon ? sIcon(n, s || 20, false) : '');
const snd = (k) => { if (window.sSound) sSound(k); };
const out=(...e)=>{e.forEach(x=>{x.classList.add('out');setTimeout(()=>x.remove(),260)})};
const tk=()=>{const n=performance.now();if(n-(tk.t||0)>55){tk.t=n;snd('tick')}};
const toast_=(host,t)=>{if(window.toast)toast(t)};
// ---------- код подтверждения ----------
function code(ph){
 const s={d:'10348'.split(''),busy:false,ok:false,open:true};
 const draw=()=>{ph.innerHTML=`<div class="cdv"><div class="cdv__m${s.open?'':' out'}"><div class="cdv__hd"><button class="cdv__c" data-a="help" aria-label="Справка">${ic('help',16)}</button><b>Код подтверждения</b><button class="cdv__c" data-a="x" aria-label="Закрыть">${ic('close',16)}</button></div>
  <p class="cdv__p">Мы создали код для вашего приложения-аутентификатора с почтой: <b>xchylerdrenth@gmail.com</b></p>
  <button class="cdv__l" data-a="open"><span>${sIcon('key',18,true)}</span>Открыть приложение<i>${ic('external',14)}</i></button>
  <div class="cdv__bx" data-a="focus">${[0,1,2,3,4,5].map(i=>`<div class="${s.d[i]?'':(i===s.d.length?'cur':'')}">${s.d[i]||''}${i===s.d.length&&!s.busy?'<u></u>':''}</div>`).join('')}</div>
  <button class="cdv__r" data-a="regen">${ic('refresh',14)}Создать код заново</button>
  <button class="cdv__go${s.d.length===6?' on':''}${s.ok?' ok':''}" data-a="go"${s.d.length<6||s.busy?' disabled':''}>${s.busy?'<i class="cdv__sp"></i>':s.ok?ic('check',20)+'Готово':'Продолжить'}</button>
  <input class="cdv__in" inputmode="numeric" maxlength="6" autocomplete="one-time-code" aria-label="Код"></div>${s.open?'':`<button class="cdv__again" data-a="again">Показать окно</button>`}</div>`;
  const inp=ph.querySelector('.cdv__in');inp.oninput=()=>{s.d=inp.value.replace(/\D/g,'').slice(0,6).split('').filter(Boolean);s.ok=false;const f=s.d.length;draw();if(f)tk()};inp.value=s.d.join('')};
 draw();
 ph.onclick=e=>{const a=e.target.closest('[data-a]');if(!a)return;const k=a.dataset.a;
  if(k==='focus'){const i=ph.querySelector('.cdv__in');i.value=s.d.join('');i.focus({preventScroll:true})}
  else if(k==='regen'){snd('tick');a.querySelector('svg').style.transform='rotate(360deg)';s.d=[];s.ok=false;setTimeout(draw,350)}
  else if(k==='go'&&s.d.length===6){s.busy=true;snd('tick');draw();setTimeout(()=>{s.busy=false;s.ok=true;draw()},1100)}
  else if(k==='open'){snd('tick');toast_(ph,'Открываем приложение…')}
  else if(k==='help'){snd('tick');toast_(ph,'Код действует 30 секунд')}
  else if(k==='x'){snd('tick');const m=ph.querySelector('.cdv__m');m.classList.add('out');setTimeout(()=>{s.open=false;draw()},320)}
  else if(k==='again'){s.open=true;s.d='10348'.split('');s.ok=false;snd('tick');draw()}}}

const go = () => document.querySelectorAll('[data-codeverify]').forEach((x) => { if (!x.dataset.on) { x.dataset.on = 1; x.style.height = '100vh'; const h = document.createElement('div'); h.style.cssText = 'height:100%'; x.append(h); code(h); } });
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', go); else go();
})();
