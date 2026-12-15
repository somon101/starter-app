// Голосовое сообщение: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-voice-message="pause|play|mark|err">. Вручную: Studio['voice-message'](элемент, 'состояние').
(() => {
const safe=f=>{try{f()}catch(e){console.error(e)}};
const seg=(id,_w,fn)=>{if(id!=='vms')return;const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-voice-message',k);fn(el,k,set)};set(k)};window.Studio=window.Studio||{};window.Studio['voice-message']=mount;document.querySelectorAll('[data-voice-message]').forEach(el=>mount(el,el.getAttribute('data-voice-message')||'pause'))};
/* общее для карточек 6–14 */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),RT=L('<path d="M9 6l6 6-6 6"/>'),PL=L('<path d="M12 5v14M5 12h14"/>'),X=L('<path d="M6 6l12 12M18 6L6 18"/>'),OKI=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>');
// переключатель состояний карточки; возвращает функцию, которая ставит состояние из кода
/* 9. голосовое сообщение */
safe(()=>{
const PLAY=L('<path class="fi" d="M8 5.8v12.4c0 .9 1 1.4 1.7.9l8.9-6.2a1.1 1.1 0 0 0 0-1.8L9.7 4.9C9 4.4 8 4.9 8 5.8z"/>'),PAUSE=L('<path d="M8.5 5v14M15.5 5v14" stroke-width="2.6"/>'),BM=L('<path d="M6.5 4h11v16.5L12 16.8l-5.5 3.7z"/>'),RETRY=L('<path d="M4.5 12a7.5 7.5 0 1 0 2.2-5.3M4.5 4v4h4"/>');
const D=42,fmt=t=>Math.floor(t/60)+':'+String(Math.floor(t%60)).padStart(2,'0');
seg('vms','vmw',(root,k)=>{let p=k==='play'?.35:k==='mark'?.6:0,playing=k==='play',mark=k==='mark',err=k==='err',last=0,bars=[];
 root.innerHTML=`<div class="vm${err?' err':''}"><div class="vm__hd"><span>Нина Смирнова</span><b>Блок ABCD-1234 не заряжается</b></div><div class="vm__rw"><div class="vm__wv" role="slider" tabindex="0" aria-label="Перемотка" aria-valuemin="0" aria-valuemax="100"></div><span class="vm__tm"></span><button class="vm__bm">${BM}</button><button class="vm__pl"></button></div></div>`;
 const el=root.querySelector('.vm'),wv=el.querySelector('.vm__wv'),tm=el.querySelector('.vm__tm'),pl=el.querySelector('.vm__pl'),bm=el.querySelector('.vm__bm');
 const build=()=>{const n=Math.max(12,Math.floor((wv.clientWidth+2)/4));if(n===bars.length)return;
  wv.innerHTML=Array.from({length:n},(_,i)=>{const x=i/n,r=Math.abs(Math.sin(i*12.9898+4.1)*43758.5453)%1,env=.3+.7*Math.abs(Math.sin(x*Math.PI*2.6+.5));const h=err?.16:Math.max(.14,Math.min(1,(.3+r*.7)*env));return `<i style="height:${Math.round(h*100)}%"></i>`}).join('');bars=[...wv.children];paint()};
 function paint(){const c=Math.round(p*bars.length);bars.forEach((b,i)=>b.classList.toggle('on',!err&&i<c));tm.textContent=err?'Не загрузилось':fmt(D*(1-p));
  wv.setAttribute('aria-valuenow',Math.round(p*100));pl.innerHTML=err?RETRY:playing?PAUSE:PLAY;pl.setAttribute('aria-label',err?'Загрузить снова':playing?'Пауза':'Слушать');
  bm.classList.toggle('on',mark);bm.setAttribute('aria-label',mark?'Убрать из закладок':'В закладки')}
 const tick=t=>{if(!playing||!el.isConnected)return;if(last)p+=(t-last)/1000/D;last=t;if(p>=1){p=0;playing=false;last=0;paint();return}paint();requestAnimationFrame(tick)};
 const start=()=>{playing=true;last=0;paint();requestAnimationFrame(tick)};
 pl.onclick=()=>{if(err){err=false;el.classList.remove('err');bars=[];build();return}if(playing){playing=false;paint()}else start()};
 bm.onclick=()=>{mark=!mark;paint()};
 wv.onpointerdown=e=>{if(err)return;wv.setPointerCapture(e.pointerId);const mv=ev=>{const r=wv.getBoundingClientRect();p=Math.max(0,Math.min(.999,(ev.clientX-r.left)/r.width));paint()};mv(e);wv.onpointermove=mv;wv.onpointerup=()=>wv.onpointermove=null};
 wv.onkeydown=e=>{if(e.key==='ArrowRight'||e.key==='ArrowLeft'){e.preventDefault();p=Math.max(0,Math.min(.999,p+(e.key==='ArrowRight'?.05:-.05)));paint()}};
 build();new ResizeObserver(build).observe(wv);if(playing)start()});
});
})();
