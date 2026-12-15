// Таймер: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-countdown="run|pause|low|done">. Вручную: Studio['countdown'](элемент, 'состояние').
(() => {
const safe=f=>{try{f()}catch(e){console.error(e)}};
const seg=(id,_w,fn)=>{if(id!=='trs')return;const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-countdown',k);fn(el,k,set)};set(k)};window.Studio=window.Studio||{};window.Studio['countdown']=mount;document.querySelectorAll('[data-countdown]').forEach(el=>mount(el,el.getAttribute('data-countdown')||'run'))};
/* общее для карточек 15–25 */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),RT=L('<path d="M9 6l6 6-6 6"/>'),LF=L('<path d="M15 6l-6 6 6 6"/>'),UD=L('<path d="M8 9l4-4 4 4M8 15l4 4 4-4"/>'),PL=L('<path d="M12 5v14M5 12h14"/>'),X=L('<path d="M6 6l12 12M18 6L6 18"/>'),OK=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>'),
 SR=L('<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>'),TR=L('<path d="M4 7h16M9 7V5h6v2M6.5 7l1 13h9l1-13M10 11v5M14 11v5"/>'),CP=L('<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3"/>'),
 MORE=L('<path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3"/>'),VMORE=L('<path d="M12 5h.01M12 12h.01M12 19h.01" stroke-width="3"/>'),ED=L('<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>');
const pl=(n,f)=>f[(n%10==1&&n%100!=11)?0:(n%10>=2&&n%10<=4&&(n%100<10||n%100>=20))?1:2];
const ini=n=>n.split(' ').map(w=>w[0]).join('').slice(0,2);
const copy=t=>{try{navigator.clipboard&&navigator.clipboard.writeText(t).catch(()=>{})}catch(e){}};
/* 23. таймер */
safe(()=>{
const PA=L('<path d="M9 5v14M15 5v14"/>'),GO=L('<path d="M8 5.5v13l10-6.5z"/>'),RE=L('<path d="M4.5 12a7.5 7.5 0 1 0 2.2-5.3M4.5 4v4h4"/>');
const T0=20,TS={run:[20,true],pause:[12,false],low:[5,true],done:[0,false]};
seg('trs','trw',(root,k)=>{let[t,on]=TS[k],tm;
 root.innerHTML=`<div class="tmr"><button class="tr__p" aria-label="Таймер"><svg aria-hidden="true"><path class="tk"/><path class="pg" pathLength="100"/></svg><span class="tr__n"><b></b><span></span></span></button><div class="tr__bt"></div></div>`;
 const el=root.querySelector('.tmr'),p=el.querySelector('.tr__p'),tk=p.querySelector('.tk'),pg=p.querySelector('.pg'),bt=el.querySelector('.tr__bt');
 const shape=()=>{const w=p.clientWidth,h=p.clientHeight,s=6+8,r=(h-2*s)/2,y1=s,y2=h-s,x1=s+r,x2=w-s-r,cx=w/2;
  const d=`M${cx} ${y2}H${x1}A${r} ${r} 0 0 1 ${x1} ${y1}H${x2}A${r} ${r} 0 0 1 ${x2} ${y2}Z`;tk.setAttribute('d',d);pg.setAttribute('d',d)};
 const draw=()=>{const f=t/T0;pg.setAttribute('stroke-dasharray',`${f*100} 100`);pg.style.opacity=t?1:0;el.querySelector('.tr__n b').textContent=t;el.querySelector('.tr__n span').textContent=t?pl(t,['секунда','секунды','секунд']):'время вышло';
  el.classList.toggle('low',on&&t<=5&&t>0);el.classList.toggle('pause',!on&&t>0);p.setAttribute('aria-label',`Осталось ${t} ${pl(t,['секунда','секунды','секунд'])}${on?'':', пауза'}`);
  bt.innerHTML=t?`<button class="ghost" data-a="tg">${on?PA+'Пауза':GO+'Продолжить'}</button><button class="ghost" data-a="re">${RE}Сначала</button>`:`<button class="ghost" data-a="re">${RE}Ещё раз</button>`;
  bt.querySelectorAll('button').forEach(b=>b.onclick=()=>b.dataset.a==='tg'?toggle():restart())};
 const tick=()=>{clearTimeout(tm);if(!on||!el.isConnected)return;tm=setTimeout(()=>{if(!on||!el.isConnected)return;t=Math.max(0,t-1);if(!t)on=false;draw();tick()},1000)};
 const toggle=()=>{if(!t)return restart();on=!on;draw();tick()},restart=()=>{t=T0;on=true;draw();tick()};
 p.onclick=toggle;shape();new ResizeObserver(shape).observe(p);draw();tick()});
});
})();
