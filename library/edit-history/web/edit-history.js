// История правок: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-edit-history="br|open|clean|empty">. Вручную: Studio['edit-history'](элемент, 'состояние').
(() => {
/* история правок */
const R=46,X=28,BX=50;
const MSG=['Поправил поиск по названию','Кнопка «Сохранить» в шапке','Новые цвета для тёмной темы','Ускорил открытие макетов','Список проектов: фильтр','Исправил отступы в меню','Значки в карточках','Тексты подсказок','Проверка ссылок','Обновил правила','Настройки: папка репозитория','Первая версия Студии'];
const T=['только что','12 минут назад','1 час назад','2 часа назад','3 часа назад','вчера','вчера','2 дня назад','3 дня назад','4 дня назад','5 дней назад','неделю назад'];
const hash=i=>((i*2654435761)>>>0).toString(16).padStart(8,'0').slice(0,7);
function rows(k){
 if(k==='empty')return[];
 const r=[];if(k!=='clean')r.push({k:'u',t:'Несохранённые правки',d:'3 файла изменены'});
 r.push({k:'h',t:'Текущая версия',d:'Слияние ветки streaming-responses'},{k:'c',t:'Слияние',d:'Ветка streaming-responses влита'},{k:'b',t:'Правка в ветке',br:['streaming-responses','--orange'],d:'Ответы приходят по частям'},{k:'c',t:'Начало ветки',d:'Отсюда начата streaming-responses'},
  {k:'c',t:'Слияние',d:'Ветка hybrid-search влита'},{k:'b',t:'Правка в ветке',br:['hybrid-search','--bad'],d:'Поиск по словам и смыслу'},{k:'c',t:'Начало ветки',d:'Отсюда начата hybrid-search'});
 if(k==='open')MSG.forEach((m,i)=>r.push({k:'c',t:m,d:m}));else r.push({k:'m',t:'Ещё 12 правок',n:12,d:'Нажмите, чтобы раскрыть'});
 r.push({k:'e',t:'Ранняя история',d:'Начало репозитория'});
 return r.map((x,i)=>Object.assign(x,{when:x.when||T[Math.min(i,T.length-1)],id:hash(i+3)}));}
function hist(root,k,onexp){const rs=rows(k);let sel=rs.findIndex(r=>r.k==='h');
 if(!rs.length){root.innerHTML=`<div class="gh"><div class="gh__em"><i></i><b>0 правок</b>Сохраните первую версию, и здесь появится история</div></div>`;return}
 const H=rs.length*R,y=i=>i*R+R/2;const hi='var(--blue)';let g='';
 const first=rs.findIndex(r=>r.k==='h'),last=rs.length-1;
 g+=`<defs><linearGradient id="ghf" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="currentColor"/><stop offset="1" stop-color="currentColor" stop-opacity="0"/></linearGradient></defs>`;
 if(rs[0].k==='u')g+=`<path class="ud" d="M${X} ${y(0)+9}V${y(1)-11}" stroke="${hi}" stroke-width="2" stroke-dasharray="2 3" fill="none"/>`;
 g+=`<path d="M${X} ${y(first)}V${y(last-1)}" stroke="${hi}" stroke-width="2" fill="none"/>`;
 g+=`<path d="M${X} ${y(last-1)}V${y(last)+R*.45}" stroke="url(#ghf)" style="color:var(--blue)" stroke-width="2" fill="none"/>`;
 rs.forEach((r,i)=>{if(r.k!=='b')return;const c=`var(${r.br[1]})`,ym=y(i-1),yb=y(i),yp=y(i+1);
  g+=`<path d="M${X} ${ym+8}C${X} ${ym+26} ${BX} ${ym+18} ${BX} ${yb-6}V${yb+6}C${BX} ${yp-18} ${X} ${yp-26} ${X} ${yp-8}" stroke="${c}" stroke-width="2" fill="none"/>`});
 rs.forEach((r,i)=>{const yy=y(i);
  if(r.k==='u')g+=`<circle class="ud" cx="${X}" cy="${yy}" r="9" fill="var(--bg)" stroke="${hi}" stroke-width="1.6" stroke-dasharray="2.4 2.6"/>`;
  else if(r.k==='h')g+=`<circle cx="${X}" cy="${yy}" r="10" fill="var(--bg)" stroke="${hi}" stroke-width="4"/>`;
  else if(r.k==='c')g+=`<circle cx="${X}" cy="${yy}" r="10" fill="color-mix(in srgb,var(--blue) 26%,var(--bg))"/><circle cx="${X}" cy="${yy}" r="5" fill="${hi}"/>`;
  else if(r.k==='b')g+=`<circle cx="${BX}" cy="${yy}" r="8" fill="color-mix(in srgb,var(${r.br[1]}) 22%,var(--bg))"/><circle cx="${BX}" cy="${yy}" r="4.5" fill="var(${r.br[1]})"/>`;
  else if(r.k==='m')g+=`<circle cx="${X}" cy="${yy}" r="11" fill="color-mix(in srgb,var(--blue) 26%,var(--bg))"/><text x="${X}" y="${yy+3.8}" text-anchor="middle" font-size="10.5" font-weight="600" fill="var(--ink)" font-family="Inter,system-ui,sans-serif">${r.n}</text>`});
 root.innerHTML=`<div class="gh"><div class="gh__sc"><div class="gh__in" style="height:${H}px"><svg height="${H}" viewBox="0 0 72 ${H}">${g}</svg>
  ${rs.map((r,i)=>`<button class="gh__r${r.k==='u'||r.k==='e'?' mu':''}${r.k==='b'?' br':''}" data-i="${i}"${r.k==='b'?` title="${r.t}: ${r.br[0]}"`:''}><span class="gh__t">${r.t}</span>${r.br?`<span class="gh__tg" style="--c:var(${r.br[1]})">${r.br[0]}</span>`:''}</button>`).join('')}</div></div>
  <div class="gh__bt"></div></div>`;
 const sc=root.querySelector('.gh__sc'),bt=root.querySelector('.gh__bt'),bs=[...root.querySelectorAll('.gh__r')];
 const draw=()=>{bs.forEach((b,i)=>b.classList.toggle('sel',i===sel));const r=rs[sel];bt.innerHTML=r?`<b>${r.d}</b><span>· ${r.k==='u'?'сейчас':r.when}</span>${r.k!=='u'&&r.k!=='m'&&r.k!=='e'?`<code>${r.id}</code>`:''}`:''};
 bs.forEach((b,i)=>b.onclick=()=>{if(rs[i].k==='m'){onexp();return}sel=i;draw()});
 const fade=()=>{const can=sc.scrollHeight>sc.clientHeight+1;sc.classList.toggle('ft',can);sc.classList.toggle('t0',sc.scrollTop<2)};sc.onscroll=fade;fade();draw();
 // не влезает: у ветки остаётся метка, длинный текст мельче и в две строки
 const fit=()=>bs.forEach(b=>{b.classList.remove('nt','sm');if(b.scrollWidth>b.clientWidth+1)b.classList.add(b.classList.contains('br')?'nt':'sm')});
 fit();new ResizeObserver(fit).observe(sc);document.fonts&&document.fonts.ready.then(fit);}
const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-edit-history',k);hist(el,k,()=>set('open'))};set(k)};
window.Studio=window.Studio||{};window.Studio['edit-history']=mount;
document.querySelectorAll('[data-edit-history]').forEach(el=>mount(el,el.getAttribute('data-edit-history')||'br'));
})();
