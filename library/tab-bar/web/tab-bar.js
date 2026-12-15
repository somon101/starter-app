// Панель вкладок: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-tab-bar="a|b">. Вручную: Studio['tab-bar'](элемент, 'состояние').
(() => {
const safe=f=>{try{f()}catch(e){console.error(e)}};
const seg=(id,_w,fn)=>{if(id!=='nvs')return;const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-tab-bar',k);fn(el,k,set)};set(k)};window.Studio=window.Studio||{};window.Studio['tab-bar']=mount;document.querySelectorAll('[data-tab-bar]').forEach(el=>mount(el,el.getAttribute('data-tab-bar')||'a'))};
/* общее для карточек 6–14 */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),RT=L('<path d="M9 6l6 6-6 6"/>'),PL=L('<path d="M12 5v14M5 12h14"/>'),X=L('<path d="M6 6l12 12M18 6L6 18"/>'),OKI=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>');
// переключатель состояний карточки; возвращает функцию, которая ставит состояние из кода
/* 10. нижнее меню */
safe(()=>{
const I={home:['M4 11l8-7 8 7v8a1 1 0 0 1-1 1h-4v-6h-6v6H5a1 1 0 0 1-1-1z','<path d="M4 11l8-7 8 7v8a1 1 0 0 1-1 1h-4v-6h-6v6H5a1 1 0 0 1-1-1z"/>'],
 doc:['M7 3h10a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2z','<path d="M7 3h10a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2zM9 8h6M9 12h6M9 16h3"/>'],
 swap:['','<path d="M4 8h15l-3.5-3.5M20 16H5l3.5 3.5"/>'],
 gem:['M7 4h10l4 5-9 11L3 9z','<path d="M7 4h10l4 5-9 11L3 9zM3 9h18M9.5 4L12 9l2.5-5M12 9v11"/>'],
 gear:['M12 2.8l1.7 2.4 2.9-.6.6 2.9 2.4 1.7-1.3 2.8 1.3 2.8-2.4 1.7-.6 2.9-2.9-.6L12 21.2l-1.7-2.4-2.9.6-.6-2.9L4.4 14.8 5.7 12 4.4 9.2l2.4-1.7.6-2.9 2.9.6z','<path d="M12 2.8l1.7 2.4 2.9-.6.6 2.9 2.4 1.7-1.3 2.8 1.3 2.8-2.4 1.7-.6 2.9-2.9-.6L12 21.2l-1.7-2.4-2.9.6-.6-2.9L4.4 14.8 5.7 12 4.4 9.2l2.4-1.7.6-2.9 2.9.6z"/><circle cx="12" cy="12" r="3"/>'],
 heart:['M12 20s-7.5-4.6-7.5-10.2A4.3 4.3 0 0 1 12 7a4.3 4.3 0 0 1 7.5 2.8C19.5 15.4 12 20 12 20z','<path d="M12 20s-7.5-4.6-7.5-10.2A4.3 4.3 0 0 1 12 7a4.3 4.3 0 0 1 7.5 2.8C19.5 15.4 12 20 12 20z"/>'],
 search:['M11 4.5a6.5 6.5 0 1 1 0 13 6.5 6.5 0 0 1 0-13z','<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>'],
 user:['M12 3a9 9 0 1 1 0 18 9 9 0 0 1 0-18z','<circle cx="12" cy="12" r="9"/><circle cx="12" cy="10" r="3"/><path d="M6.6 18.4a6.5 6.5 0 0 1 10.8 0"/>']};
const ico=k=>`<svg viewBox="0 0 24 24">${I[k][0]?`<path class="f" d="${I[k][0]}"/>`:''}${I[k][1]}</svg>`;
const NA=[['home','Главная'],['doc','Файлы'],['swap','Обмен'],['gem','Доход',1],['gear','Настройки']],NB=[['home','Главная'],['heart','Избранное'],['search','Поиск'],['user','Профиль']];
seg('nvs','nvw',(root,k)=>{let on=0;const a=k==='a',list=a?NA:NB;
 root.innerHTML=`<nav class="nv nv--${k}" aria-label="Разделы">${list.map(([ic,t,nw])=>`<button class="nv__i" aria-label="${t}" title="${t}"><span class="nv__ic">${ico(ic)}${nw?'<em class="nv__new" title="Новый раздел">Новое</em>':''}</span><span class="nv__t">${t}</span></button>`).join('')}${a?'':'<i class="nv__dot"></i>'}</nav>`;
 const nav=root.querySelector('.nv'),bs=[...nav.querySelectorAll('.nv__i')],dot=nav.querySelector('.nv__dot');
 // не влезают подписи: остаётся подпись выбранного, у метки «Новое» — точка
 const over=()=>bs.some(b=>b.querySelector('.nv__t').scrollWidth>b.clientWidth),fit=()=>{if(!a)return;nav.classList.remove('nl','sm');if(over()){nav.classList.add('sm');if(over())nav.classList.add('nl')}};
 const draw=()=>{bs.forEach((b,i)=>{b.classList.toggle('on',i===on);b.setAttribute('aria-current',i===on?'page':'false')});fit();
  if(dot){const b=bs[on];dot.style.transform=`translateX(${b.offsetLeft+b.offsetWidth/2-3}px)`}};
 bs.forEach((b,i)=>b.onclick=()=>{on=i;const n=b.querySelector('.nv__new');if(n)n.remove();draw()});
 draw();new ResizeObserver(draw).observe(nav)});
});
})();
