// Карточка специалиста: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-specialist-card="free|busy|off|copied">. Вручную: Studio['specialist-card'](элемент, 'состояние').
(() => {
const safe=f=>{try{f()}catch(e){console.error(e)}};
const seg=(id,_w,fn)=>{if(id!=='pfs')return;const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-specialist-card',k);fn(el,k,set)};set(k)};window.Studio=window.Studio||{};window.Studio['specialist-card']=mount;document.querySelectorAll('[data-specialist-card]').forEach(el=>mount(el,el.getAttribute('data-specialist-card')||'free'))};
/* общее для карточек 15–25 */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),RT=L('<path d="M9 6l6 6-6 6"/>'),LF=L('<path d="M15 6l-6 6 6 6"/>'),UD=L('<path d="M8 9l4-4 4 4M8 15l4 4 4-4"/>'),PL=L('<path d="M12 5v14M5 12h14"/>'),X=L('<path d="M6 6l12 12M18 6L6 18"/>'),OK=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>'),
 SR=L('<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>'),TR=L('<path d="M4 7h16M9 7V5h6v2M6.5 7l1 13h9l1-13M10 11v5M14 11v5"/>'),CP=L('<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3"/>'),
 MORE=L('<path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3"/>'),VMORE=L('<path d="M12 5h.01M12 12h.01M12 19h.01" stroke-width="3"/>'),ED=L('<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>');
const pl=(n,f)=>f[(n%10==1&&n%100!=11)?0:(n%10>=2&&n%10<=4&&(n%100<10||n%100>=20))?1:2];
const ini=n=>n.split(' ').map(w=>w[0]).join('').slice(0,2);
const copy=t=>{try{navigator.clipboard&&navigator.clipboard.writeText(t).catch(()=>{})}catch(e){}};
/* 25. карточка специалиста */
safe(()=>{
const CLK=L('<circle cx="12" cy="13" r="7.5"/><path d="M12 9.5V13l2.5 1.5M5 4.5L3 6.5M19 4.5l2 2"/>'),HIRE=L('<circle cx="12" cy="12" r="9"/><path d="M12 8v8M8 12h8"/>'),BOLT=L('<path d="M13 3L5 13.5h6L10.5 21 19 10.5h-6z"/>');
const PF={free:['--ok','Открыт для работы','Нанять','Сейчас на пике вдохновения'],busy:['--orange','Занят до марта','Записаться','Беру новые заказы с марта'],off:['--mut','Не в сети','Нанять','Отвечает в течение дня'],copied:['--ok','Открыт для работы','Нанять','Сейчас на пике вдохновения']};
seg('pfs','pfw',(root,k)=>{const[c,st,hire,strip]=PF[k];
 root.innerHTML=`<div class="spf" style="--s:var(${c})"><div class="spf__c"><div class="spf__tp"><span><i></i>${st}</span><em title="Время у специалиста">${CLK}<b class="spf__tm"></b></em></div>
 <div class="spf__me"><i class="av" style="--a:var(--orange)">ТА</i><div><b>Тимур Алиев</b><span>Дизайнер продукта</span></div></div>
 <div class="spf__bt"><button data-a="hire">${HIRE}${hire}</button><button data-a="mail">${CP}Скопировать почту</button></div></div></div>`;
 const el=root.querySelector('.spf'),tm=el.querySelector('.spf__tm'),mb=el.querySelector('[data-a=mail]'),hb=el.querySelector('[data-a=hire]');
 const clock=()=>{if(!el.isConnected)return;tm.textContent=new Date().toLocaleTimeString('ru-RU',{hour:'2-digit',minute:'2-digit'});setTimeout(clock,30000)};clock();
 const copied=()=>{copy('timur@example.com');mb.classList.add('ok');mb.innerHTML=OK+'Почта скопирована'};
 if(k==='copied')copied();
 mb.onclick=()=>{copied();setTimeout(()=>{if(mb.isConnected){mb.classList.remove('ok');mb.innerHTML=CP+'Скопировать почту'}},1800)};
 hb.onclick=()=>{hb.innerHTML=OK+(k==='busy'?'Вы в очереди':'Запрос отправлен');hb.classList.add('ok')}});
});
})();
