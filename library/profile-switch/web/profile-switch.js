// Переключатель профиля: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-profile-switch="open|shut|out">. Вручную: Studio['profile-switch'](элемент, 'состояние').
(() => {
const safe=f=>{try{f()}catch(e){console.error(e)}};
const seg=(id,_w,fn)=>{if(id!=='dps')return;const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-profile-switch',k);fn(el,k,set)};set(k)};window.Studio=window.Studio||{};window.Studio['profile-switch']=mount;document.querySelectorAll('[data-profile-switch]').forEach(el=>mount(el,el.getAttribute('data-profile-switch')||'open'))};
/* общее для карточек 15–25 */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),RT=L('<path d="M9 6l6 6-6 6"/>'),LF=L('<path d="M15 6l-6 6 6 6"/>'),UD=L('<path d="M8 9l4-4 4 4M8 15l4 4 4-4"/>'),PL=L('<path d="M12 5v14M5 12h14"/>'),X=L('<path d="M6 6l12 12M18 6L6 18"/>'),OK=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>'),
 SR=L('<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>'),TR=L('<path d="M4 7h16M9 7V5h6v2M6.5 7l1 13h9l1-13M10 11v5M14 11v5"/>'),CP=L('<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3"/>'),
 MORE=L('<path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3"/>'),VMORE=L('<path d="M12 5h.01M12 12h.01M12 19h.01" stroke-width="3"/>'),ED=L('<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>');
const pl=(n,f)=>f[(n%10==1&&n%100!=11)?0:(n%10>=2&&n%10<=4&&(n%100<10||n%100>=20))?1:2];
const ini=n=>n.split(' ').map(w=>w[0]).join('').slice(0,2);
const copy=t=>{try{navigator.clipboard&&navigator.clipboard.writeText(t).catch(()=>{})}catch(e){}};
/* 20. выпадающее меню */
safe(()=>{
const I={blk:L('<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>'),usr:L('<circle cx="12" cy="12" r="9"/><circle cx="12" cy="10" r="3"/><path d="M6.6 18.4a6.5 6.5 0 0 1 10.8 0"/>'),out:L('<path d="M14 4h5v16h-5M10 8l-4 4 4 4M6 12h10"/>'),
 shd:L('<path d="M12 3l7 3v5c0 4.5-3 8-7 10-4-2-7-5.5-7-10V6z"/>'),wal:L('<path d="M4 7a2 2 0 0 1 2-2h11v4"/><rect x="4" y="7" width="16" height="12" rx="2"/><path d="M16 13h.01"/>'),dep:L('<path d="M12 4v10M8 10l4 4 4-4M5 19h14"/>'),wd:L('<path d="M12 14V4M8 8l4-4 4 4M7 13a6 6 0 1 0 10 0"/>'),doc:L('<path d="M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8z"/><path d="M14 3v5h5"/>')};
const CO=['ООО «Пикселс Студио»','ООО «Северный ветер»','ООО «Тевавой»','ООО «Глобал Инновейтив Солюшнс»','ООО «Ромашка»','АО «Вектор»'];
const CF={del:['Удалить запись?','Это действие нельзя отменить.','Удалить'],out:['Выйти из аккаунта?','Вход понадобится снова.','Выйти']};
const mk=(kind)=>(root,k)=>{let open=k!=='shut'&&k!=='pick',pick=k==='pick'?CO[0]:null,q=k==='find'?'вет':k==='empty'?'Альфа':'',ask=k==='del'?'del':k==='out'?'out':null,zero=k==='zero';
 const draw=()=>{let tr,mn,cls='';
  if(kind==='act'){cls='dots';tr=`<button class="dmp__tr dots" aria-label="Действия" aria-expanded="${open}">${MORE}</button>`;mn=`<button data-v="Изменить">${ED}Изменить</button><button data-v="Заблокировать">${I.blk}Заблокировать</button><button class="bad" data-c="del">${TR}Удалить</button>`}
  if(kind==='prof'){cls='up';tr=`<button class="dmp__tr" aria-expanded="${open}"><i class="dmp__lg"></i><div><b>Пикселс</b><span class="rl">${I.shd}Админ</span></div>${UD}</button>`;mn=`<button data-v="Профиль">${I.usr}Профиль</button><button class="bad" data-c="out">${I.out}Выйти</button>`}
  if(kind==='bal'){tr=`<button class="dmp__tr${open?' open':''}" aria-expanded="${open}"><i class="dmp__wl">${I.wal}</i><div><small>Баланс</small><b>${zero?'0 сум':'5 400 000 сум'}</b></div><span class="cv">${DN}</span></button>`;mn=`<button class="ok" data-v="Пополнить">${I.dep}Пополнить</button><button data-v="Вывести"${zero?' disabled':''}>${I.wd}Вывести</button><button data-v="Реквизиты">${I.doc}Реквизиты</button>${zero?'<p class="dmp__ht">Пополните баланс, чтобы оплачивать заказы</p>':''}`}
  if(kind==='find'){tr=`<button class="dmp__tr" aria-expanded="${open}"><div>${pick?`<b>${pick}</b>`:'<b class="ph">Выберите компанию</b>'}</div>${UD}</button>`;
   const f=CO.filter(c=>c.toLowerCase().includes(q.toLowerCase()));mn=`<label class="dmp__sr">${SR}<input placeholder="Поиск" value="${q}" aria-label="Поиск компании"></label><div class="dmp__sl">${f.length?f.map(c=>`<button class="${c===pick?'on':''}" data-v="${c}">${c}</button>`).join(''):`<p><b>0 компаний</b>Проверьте название или очистите поиск</p>`}</div>`}
  if(ask){const[t,d,y]=CF[ask];mn=`<div class="dmp__cf"><b>${t}</b><span>${d}</span><div><button data-n>Отмена</button><button class="bad" data-y>${y}</button></div></div>`}
  root.innerHTML=`<div class="dmp ${cls}">${tr}${open?`<div class="dmp__mn" role="menu">${mn}</div>`:''}<div class="dmp__rs">${pick&&kind!=='find'?`Выбрано: ${pick}`:''}</div></div>`;
  const el=root.querySelector('.dmp');el.querySelector('.dmp__tr').onclick=()=>{open=!open;ask=null;draw()};
  el.querySelectorAll('.dmp__mn [data-v]').forEach(b=>b.onclick=()=>{pick=b.dataset.v;open=false;draw()});
  el.querySelectorAll('.dmp__mn [data-c]').forEach(b=>b.onclick=()=>{ask=b.dataset.c;draw()});
  const n=el.querySelector('[data-n]');if(n)n.onclick=()=>{ask=null;draw()};
  const y=el.querySelector('[data-y]');if(y)y.onclick=()=>{pick=ask==='del'?'Запись удалена':'Вы вышли';ask=null;open=false;draw()};
  const si=el.querySelector('.dmp__sr input');if(si)si.oninput=()=>{q=si.value;draw();const m=root.querySelector('.dmp__sr input');m.focus();m.setSelectionRange(q.length,q.length)}};
 draw()};
seg('das','daw',mk('act'));seg('dps','dpw',mk('prof'));seg('dbs','dbw',mk('bal'));seg('dfs','dfw',mk('find'));
});
})();
