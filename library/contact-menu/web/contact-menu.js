// Меню контакта: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-contact-menu="open|sub|del|shut">. Вручную: Studio['contact-menu'](элемент, 'состояние').
(() => {
const safe=f=>{try{f()}catch(e){console.error(e)}};
const seg=(id,_w,fn)=>{if(id!=='cms')return;const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-contact-menu',k);fn(el,k,set)};set(k)};window.Studio=window.Studio||{};window.Studio['contact-menu']=mount;document.querySelectorAll('[data-contact-menu]').forEach(el=>mount(el,el.getAttribute('data-contact-menu')||'open'))};
/* общее для карточек 15–25 */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),RT=L('<path d="M9 6l6 6-6 6"/>'),LF=L('<path d="M15 6l-6 6 6 6"/>'),UD=L('<path d="M8 9l4-4 4 4M8 15l4 4 4-4"/>'),PL=L('<path d="M12 5v14M5 12h14"/>'),X=L('<path d="M6 6l12 12M18 6L6 18"/>'),OK=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>'),
 SR=L('<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>'),TR=L('<path d="M4 7h16M9 7V5h6v2M6.5 7l1 13h9l1-13M10 11v5M14 11v5"/>'),CP=L('<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3"/>'),
 MORE=L('<path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3"/>'),VMORE=L('<path d="M12 5h.01M12 12h.01M12 19h.01" stroke-width="3"/>'),ED=L('<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>');
const pl=(n,f)=>f[(n%10==1&&n%100!=11)?0:(n%10>=2&&n%10<=4&&(n%100<10||n%100>=20))?1:2];
const ini=n=>n.split(' ').map(w=>w[0]).join('').slice(0,2);
const copy=t=>{try{navigator.clipboard&&navigator.clipboard.writeText(t).catch(()=>{})}catch(e){}};
/* 19. меню контакта */
safe(()=>{
const I={msg:L('<path d="M4 12a8 8 0 1 1 3.2 6.4L4 19.5l1.1-3.2A8 8 0 0 1 4 12z"/>'),call:L('<path d="M5 4h3.5l1.5 4-2 1.5a11 11 0 0 0 6.5 6.5L16 14l4 1.5V19a1 1 0 0 1-1 1A15 15 0 0 1 4 5a1 1 0 0 1 1-1z"/>'),open:L('<path d="M14 4h6v6M20 4l-9 9M18 14v5a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V7a1 1 0 0 1 1-1h5"/>'),
 st:L('<rect x="4" y="4" width="16" height="16" rx="3"/><path d="M8.5 12.2l2.4 2.4 4.6-5"/>'),mv:L('<path d="M4 4v13a2 2 0 0 0 2 2h3M4 9h5"/><rect x="12" y="5" width="8" height="6" rx="1.5"/><rect x="12" y="14" width="8" height="6" rx="1.5"/>'),sh:L('<circle cx="6" cy="12" r="2.5"/><circle cx="17" cy="6" r="2.5"/><circle cx="17" cy="18" r="2.5"/><path d="M8.2 10.8l6.6-3.6M8.2 13.2l6.6 3.6"/>')};
const STS=[['--ok','В сети'],['--bad','Не беспокоить'],['--run','Нет на месте'],['--mut','Невидимка']];
seg('cms','cmw',(root,k,set)=>{let st=0,view=k==='sub'?'sub':k==='del'?'del':'main',open=k!=='shut';
 const draw=()=>{const s=STS[st];
  root.innerHTML=`<div class="cm" style="--s:var(${s[0]})"><button class="cm__ch" aria-expanded="${open}"><i class="av" style="--a:var(--orange)">КЗ</i><div><b>Кира Зуева</b><span>@kira98</span></div></button>${open?`<div class="cm__mn" role="menu">${
   view==='sub'?`<button class="cm__it" data-a="back">${LF}<span>Статус</span></button><div class="cm__hr"></div>${STS.map(([c,t],i)=>`<button class="cm__it" data-st="${i}" style="--s:var(${c})"><i class="dt"></i><span>${t}</span>${i===st?`<i class="ck">${OK}</i>`:''}</button>`).join('')}`
   :`<div class="cm__qk"><button title="Написать" aria-label="Написать">${I.msg}</button><button title="Позвонить" aria-label="Позвонить">${I.call}</button><button title="Открыть профиль" aria-label="Открыть профиль">${I.open}</button></div>
   <button class="cm__it" data-a="sub">${I.st}<span>Статус</span><em><i></i>${s[1]}${RT}</em></button><button class="cm__it">${I.mv}<span>Переместить</span></button><button class="cm__it">${ED}<span>Изменить</span></button><button class="cm__it">${I.sh}<span>Поделиться</span></button><div class="cm__hr"></div>
   ${view==='del'?`<div class="cm__cf"><b>Удалить контакт?</b><span>Переписка останется, контакт пропадёт из списка.</span><div><button data-a="no">Отмена</button><button class="bad" data-a="yes">Удалить</button></div></div>`:`<button class="cm__it bad" data-a="del">${TR}<span>Удалить</span></button>`}`}</div>`:''}</div>`;
  const el=root.querySelector('.cm');el.querySelector('.cm__ch').onclick=()=>{open=!open;view='main';draw()};
  el.querySelectorAll('[data-a]').forEach(b=>b.onclick=()=>{const a=b.dataset.a;if(a==='sub')view='sub';else if(a==='back'||a==='no')view='main';else if(a==='del')view='del';else if(a==='yes'){root.innerHTML=`<div class="cm__gn">Контакт удалён<button class="ghost">Вернуть</button></div>`;root.querySelector('button').onclick=()=>set('open');return}draw()});
  el.querySelectorAll('[data-st]').forEach(b=>b.onclick=()=>{st=+b.dataset.st;view='main';draw()})};
 draw()});
});
})();
