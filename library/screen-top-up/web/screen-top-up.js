// Экран пополнения: <div data-topup="0|1|2"></div> — 0 ввод суммы, 1 обработка, 2 пополнено.
// Звуки из «Звуков»: щелчок при смене счёта, успех и счёт суммы. Нужны icons.js и sounds.js.
(() => {
const ic = (n, s, c) => (window.sIcon ? sIcon(n, s, !!c) : '');
const snd = (k) => { if (window.sSound) sSound(k); };
const ACC=[['Основной','4821','47 800 ₽'],['Поездки','9910','8 640 ₽'],['Накопления','1164','120 000 ₽']];
const fmt=v=>v.replace(/\B(?=(\d{3})+(?!\d))/g,' ');
function topup(ph,state){
 const s={v:state>0?'100':'0',acc:0,phase:state===1?'wait':state===2?'ok':'in'};let timers=[];
 const later=(f,ms)=>timers.push(setTimeout(f,ms));timers.forEach(clearTimeout);
 const sumText=()=>fmt(s.v)+' ₽';
 ph.innerHTML=`<div class="tu"><div class="tu__glow"></div><div class="tu__in">
   <div class="tu__hd"><button class="circ" aria-label="Назад" title="Назад">${ic('chevron-left',20)}</button><b>Пополнение</b><span></span></div>
   <div class="tu__sum"><b></b><small>рубли · без комиссии</small></div>
   <button class="tu__acc" title="Сменить счёт"></button>
   <div class="pinpad"><div class="pinpad__keys">${[1,2,3,4,5,6,7,8,9].map(n=>`<button data-k="${n}">${n}</button>`).join('')}<button class="nb" data-k="00" aria-label="Два нуля">00</button><button data-k="0">0</button><button class="nb" data-k="del" aria-label="Стереть" title="Стереть">${ic('backspace',24)}</button></div></div>
   <div class="tu__sw"><div class="fill"></div><div class="lbl"></div><div class="knob">${ic('arrow-right',20)}</div></div>
  </div><div class="tu__st"><i></i>Пополняем счёт</div>
  <div class="tu__ok"><span class="chip chip--ok">${ic('check-circle',16)}Пополнено</span>
   <div class="tu__card"><div class="tu__cd"><div class="lt"></div><div class="top"><span class="chipc"></span>${ic('wallet',18)}<b></b></div><div class="bt">${ic('card',20)}Кошелёк<span></span></div></div></div>
   <div class="tu__got">0,00 ₽</div><div class="tu__bal">Баланс <b></b></div>
   <button class="btn btn--primary btn--wide" disabled>Готово</button></div></div>`;
 const R=ph.querySelector('.tu'),B=R.querySelector('.tu__sum b'),A=R.querySelector('.tu__acc'),SW=R.querySelector('.tu__sw'),K=SW.querySelector('.knob'),FL=SW.querySelector('.fill'),L=SW.querySelector('.lbl');
 const drawSum=(pop)=>{B.textContent=sumText();B.classList.toggle('z',s.v==='0');B.style.fontSize=s.v.length>5?'42px':'';if(pop){B.classList.remove('pop');void B.offsetWidth;B.classList.add('pop')}
  L.textContent=s.v==='0'?'Введите сумму':`Пополнить на ${sumText()}`;SW.classList.toggle('off',s.v==='0')};
 const drawAcc=()=>{const a=ACC[s.acc];A.innerHTML=`<span class="sw"><span>${a[0]} •• ${a[1]}</span><em>${a[2]}</em></span><i>${ic('sort',16)}</i>`};
 drawSum();drawAcc();
 R.querySelector('.pinpad__keys').onclick=e=>{const b=e.target.closest('[data-k]');if(!b||s.phase!=='in')return;const k=b.dataset.k;
  if(k==='del')s.v=s.v.length>1?s.v.slice(0,-1):'0';else{const n=(s.v==='0'?'':s.v)+k;if(n.replace(/^0+/,'').length<=7)s.v=n.replace(/^0+(?=\d)/,'')||'0'}drawSum(true)};
 A.onclick=()=>{if(s.phase!=='in')return;s.acc=(s.acc+1)%ACC.length;snd('tick');drawAcc()};
 // свайп
 let drag=null;const maxX=()=>SW.clientWidth-50-4;
 const setX=x=>{K.style.left=(4+x)+'px';FL.style.width=(x+50)+'px';L.style.opacity=1-x/maxX()*1.2};
 K.onpointerdown=e=>{if(s.phase!=='in'||s.v==='0'){if(s.v==='0'){SW.animate([{transform:'translateX(0)'},{transform:'translateX(-6px)'},{transform:'translateX(6px)'},{transform:'translateX(0)'}],{duration:260})}return}
  SW.classList.remove('back');SW.classList.add('drag');drag={x0:e.clientX};K.setPointerCapture(e.pointerId)};
 K.onpointermove=e=>{if(!drag)return;const x=Math.max(0,Math.min(maxX(),e.clientX-drag.x0));drag.x=x;setX(x)};
 K.onpointerup=K.onpointercancel=()=>{if(!drag)return;SW.classList.remove('drag');const x=drag.x||0;drag=null;
  if(x>=maxX()-6){setX(maxX());SW.classList.add('done');later(go,260)}else{SW.classList.add('back');setX(0)}};
 function go(){s.phase='wait';R.classList.add('wait');later(()=>{R.classList.add('flash')},2300);later(fin,2700)}
 function fin(){R.classList.remove('wait');R.classList.add('ok');later(()=>R.classList.remove('flash'),50);s.phase='ok';snd('done');
  const a=ACC[s.acc],amt=+s.v;R.querySelector('.tu__cd .top b').textContent=a[0].toUpperCase();R.querySelector('.tu__cd .bt span').textContent='•• '+a[1];
  const bal=+a[2].replace(/\D/g,'')+amt;R.querySelector('.tu__bal b').textContent=fmt(String(bal))+',00 ₽';
  const G=R.querySelector('.tu__got'),t0=performance.now(),D=1500;later(()=>snd('count'),350);
  const step=t=>{if(!R.isConnected)return;const p=Math.min(1,(t-t0-300)/D),e=1-Math.pow(1-Math.max(0,p),3),v=amt*e;G.textContent=fmt(String(Math.floor(v)))+','+String(Math.round((v%1)*100)).padStart(2,'0').slice(0,2)+' ₽';
   if(p<1)requestAnimationFrame(step);else{G.textContent=fmt(String(amt))+',00 ₽';R.classList.add('fin');R.querySelector('.tu__ok .btn').disabled=false}};requestAnimationFrame(step)}
 // наклон карты за пальцем
 const CD=R.querySelector('.tu__cd'),LT=CD.querySelector('.lt');
 CD.onpointermove=e=>{const r=CD.getBoundingClientRect(),x=(e.clientX-r.left)/r.width,y=(e.clientY-r.top)/r.height;CD.style.transform=`rotateY(${(x-.5)*14}deg) rotateX(${(.5-y)*14}deg)`;LT.style.left=x*100+'%';LT.style.top=y*100+'%';CD.classList.add('on')};
 CD.onpointerleave=()=>{CD.style.transform='';CD.classList.remove('on')};
 R.querySelector('.tu__ok .btn').onclick=()=>topup(ph,0);
 R.querySelector('.tu__hd .circ').onclick=()=>{if(window.toast)toast('Назад')};
 if(s.phase==='wait'){setX(maxX());SW.classList.add('done');R.classList.add('wait')}
 if(s.phase==='ok'){fin()}
}
const go = () => document.querySelectorAll('[data-topup]').forEach((x) => { if (!x.dataset.on) { x.dataset.on = 1; x.style.height = '100vh'; topup(x, +x.dataset.topup || 0); } });
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', go); else go();
})();
