// Ключи API: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-api-keys="ok|hide|del|empty">. Вручную: Studio['api-keys'](элемент, 'состояние').
(() => {
const safe=f=>{try{f()}catch(e){console.error(e)}};
const seg=(id,_w,fn)=>{if(id!=='aks')return;const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-api-keys',k);fn(el,k,set)};set(k)};window.Studio=window.Studio||{};window.Studio['api-keys']=mount;document.querySelectorAll('[data-api-keys]').forEach(el=>mount(el,el.getAttribute('data-api-keys')||'ok'))};
/* общее для карточек 15–25 */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),RT=L('<path d="M9 6l6 6-6 6"/>'),LF=L('<path d="M15 6l-6 6 6 6"/>'),UD=L('<path d="M8 9l4-4 4 4M8 15l4 4 4-4"/>'),PL=L('<path d="M12 5v14M5 12h14"/>'),X=L('<path d="M6 6l12 12M18 6L6 18"/>'),OK=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>'),
 SR=L('<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>'),TR=L('<path d="M4 7h16M9 7V5h6v2M6.5 7l1 13h9l1-13M10 11v5M14 11v5"/>'),CP=L('<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3"/>'),
 MORE=L('<path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3"/>'),VMORE=L('<path d="M12 5h.01M12 12h.01M12 19h.01" stroke-width="3"/>'),ED=L('<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>');
const pl=(n,f)=>f[(n%10==1&&n%100!=11)?0:(n%10>=2&&n%10<=4&&(n%100<10||n%100>=20))?1:2];
const ini=n=>n.split(' ').map(w=>w[0]).join('').slice(0,2);
const copy=t=>{try{navigator.clipboard&&navigator.clipboard.writeText(t).catch(()=>{})}catch(e){}};
/* 21. ключи API */
safe(()=>{
const EYE=L('<path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z"/><circle cx="12" cy="12" r="3"/>'),EYEX=L('<path d="M3 3l18 18M10.6 6a9.5 9.5 0 0 1 1.4-.1c6 0 9.5 6.6 9.5 6.6a16 16 0 0 1-2.3 3M6.6 6.7C4 8.4 2.5 12 2.5 12S6 18.5 12 18.5c1.6 0 3-.4 4.2-1.1M9.9 9.9a3 3 0 0 0 4.2 4.2"/>');
const TG={dep:['--ok','Пополнение'],wd:['--bad','Вывод'],view:['--blue','Просмотр']};
const K0=[{n:'Основной ключ',k:'key_demo_51Hx_0000_a8b9c0d1',t:['dep','wd','view'],d:'16 января 2026',s:true},{n:'Только просмотр',k:'key_demo_77Ab_0000_p6q7',t:['view'],d:'15 января 2026',s:false}];
seg('aks','akw',(root,k)=>{let ks=k==='empty'?[]:K0.map(x=>({...x,s:k==='hide'?false:x.s})),del=k==='del'?0:-1,n=0;
 root.innerHTML=`<div class="ak"><div class="ak__hd"><b>Ключи API</b><button class="ak__add">${PL}Ключ</button></div><div class="ak__ls"></div></div>`;
 const ls=root.querySelector('.ak__ls');
 const fmt=(x,long)=>x.s?(long?x.k.slice(0,12)+'…'+x.k.slice(-8):x.k.slice(0,8)+'…'+x.k.slice(-4)):'•'.repeat(long?16:10);
 const draw=()=>{ls.innerHTML=ks.length?ks.map((x,i)=>`<div class="ak__c${x.nw?' new':''}" data-i="${i}"><div class="ak__t"><b>${x.n}</b><button class="xbtn" data-a="del" aria-label="Удалить ключ">${TR}</button></div>
  <div class="ak__k"><span class="ak__f${x.s?'':' hid'}"><span class="lg">${fmt(x,1)}</span><span class="sh">${fmt(x,0)}</span></span><button class="xbtn" data-a="eye" aria-label="${x.s?'Скрыть':'Показать'} ключ" title="${x.s?'Скрыть':'Показать'}">${x.s?EYEX:EYE}</button><button class="xbtn" data-a="cp" aria-label="Скопировать ключ" title="Скопировать">${CP}</button></div>
  ${del===i?`<div class="ak__cf"><span>Удалить ключ? Приложения, которые им пользуются, перестанут работать.</span><div><button data-a="no">Отмена</button><button class="bad" data-a="yes">Удалить</button></div></div>`
   :`<div class="ak__ft"><div class="ak__tg">${x.t.map(t=>`<span style="--c:var(${TG[t][0]})">${TG[t][1]}</span>`).join('')}</div><span class="ak__d">Создан ${x.d}</span></div>`}</div>`).join('')
  :`<div class="ak__em"><b>0 ключей</b>Создайте ключ, чтобы подключить своё приложение</div>`;
  ls.querySelectorAll('[data-a]').forEach(b=>b.onclick=()=>{const i=+b.closest('.ak__c').dataset.i,a=b.dataset.a,x=ks[i];x.nw=false;
   if(a==='eye')x.s=!x.s;if(a==='del')del=i;if(a==='no')del=-1;if(a==='yes'){ks.splice(i,1);del=-1}
   if(a==='cp'){copy(x.k);b.classList.add('ok');b.innerHTML=OK;b.title='Скопировано';setTimeout(()=>{if(b.isConnected){b.classList.remove('ok');b.innerHTML=CP;b.title='Скопировать'}},1500);return}draw()})};
 root.querySelector('.ak__add').onclick=()=>{n++;ks.unshift({n:n>1?`Новый ключ ${n}`:'Новый ключ',k:'key_demo_'+Math.random().toString(36).slice(2,12)+'Q'+Math.random().toString(36).slice(2,12),t:['view'],d:'14 декабря 2026',s:true,nw:true});del=-1;draw();ls.scrollTop=0};
 draw()});
});
})();
