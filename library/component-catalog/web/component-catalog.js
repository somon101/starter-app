// Каталог компонентов: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-component-catalog="ok|search|load|empty">. Вручную: Studio['component-catalog'](элемент, 'состояние').
(() => {
const safe=f=>{try{f()}catch(e){console.error(e)}};
const seg=(id,_w,fn)=>{if(id!=='cts')return;const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-component-catalog',k);fn(el,k,set)};set(k)};window.Studio=window.Studio||{};window.Studio['component-catalog']=mount;document.querySelectorAll('[data-component-catalog]').forEach(el=>mount(el,el.getAttribute('data-component-catalog')||'ok'))};
/* общее для карточек 15–25 */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),RT=L('<path d="M9 6l6 6-6 6"/>'),LF=L('<path d="M15 6l-6 6 6 6"/>'),UD=L('<path d="M8 9l4-4 4 4M8 15l4 4 4-4"/>'),PL=L('<path d="M12 5v14M5 12h14"/>'),X=L('<path d="M6 6l12 12M18 6L6 18"/>'),OK=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>'),
 SR=L('<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>'),TR=L('<path d="M4 7h16M9 7V5h6v2M6.5 7l1 13h9l1-13M10 11v5M14 11v5"/>'),CP=L('<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3"/>'),
 MORE=L('<path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3"/>'),VMORE=L('<path d="M12 5h.01M12 12h.01M12 19h.01" stroke-width="3"/>'),ED=L('<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>');
const pl=(n,f)=>f[(n%10==1&&n%100!=11)?0:(n%10>=2&&n%10<=4&&(n%100<10||n%100>=20))?1:2];
const ini=n=>n.split(' ').map(w=>w[0]).join('').slice(0,2);
const copy=t=>{try{navigator.clipboard&&navigator.clipboard.writeText(t).catch(()=>{})}catch(e){}};
/* 15. каталог компонентов */
safe(()=>{
const cur=(x,y,c)=>`<path d="M${x} ${y}l11 4.5-4.6 1.6-1.6 4.6z" style="fill:var(${c})"/>`;
const k=(x,y,w,h,r=6)=>`<rect class="k" x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}"/>`,g=(x,y,w,h=4)=>`<rect class="g" x="${x}" y="${y}" width="${w}" height="${h}" rx="${h/2}"/>`,d=(x,y,c,r=4)=>`<circle cx="${x}" cy="${y}" r="${r}" style="fill:var(${c})"/>`;
const P={acc:k(44,10,72,14,5)+g(52,15,34)+k(32,30,96,36)+g(40,37,58)+g(40,46,72)+g(40,55,40)+k(44,72,72,14,5)+g(52,77,30)+cur(98,56,'--ok'),
 feed:`<g opacity=".55">${k(44,4,72,88,8)}</g>`+k(26,16,100,16,8)+d(35,24,'--orange')+g(44,22,70)+k(50,40,76,16,8)+d(59,48,'--cyan')+g(68,46,50)+k(64,64,46,16,8)+d(73,72,'--plan')+g(82,70,20),
 alert:k(34,8,92,22)+d(45,19,'--bad')+g(55,14,60)+g(55,21,38)+k(34,37,92,22)+d(45,48,'--orange')+g(55,43,60)+g(55,50,38)+k(34,66,92,22)+d(45,77,'--ok')+g(55,72,60)+g(55,79,38),
 ava:`<circle class="k" cx="80" cy="48" r="33"/><circle class="g" cx="80" cy="41" r="11"/><path class="g" d="M58 71c4-9 12-13 22-13s18 4 22 13a33 33 0 0 1-44 0z"/>`,
 badge:k(46,14,70,16,8)+d(56,22,'--orange')+g(64,20,42)+k(38,40,86,16,8)+d(48,48,'--plan')+g(56,46,58)+k(46,66,70,16,8)+d(56,74,'--ok',3)+g(64,72,42),
 ban:`<g opacity=".6">${k(46,10,70,76,7)}${g(54,16,4,3)+g(60,16,4,3)}</g>`+k(28,26,104,18,6)+d(39,35,'--orange')+g(48,33,62)+g(118,33,6)+`<g opacity=".5">${g(54,52,54,28)}</g>`,
 path:k(22,38,116,20,7)+d(33,48,'--plan',3.5)+g(48,46,4,4)+g(58,46,26)+g(90,46,4,4)+g(100,46,28),
 btn:k(42,36,76,22,7)+g(54,45,52)+cur(86,54,'--blue'),
 grp:k(22,36,116,22,7)+g(30,45,22)+`<rect x="64" y="43" width="32" height="8" rx="4" style="fill:var(--orange)"/>`+g(108,45,22)+`<rect class="g" x="58" y="40" width="1" height="14"/><rect class="g" x="101" y="40" width="1" height="14"/>`+cur(90,54,'--mut')};
const CT=[['acc','Аккордеон',6],['feed','Лента событий',15],['alert','Уведомления',60],['ava','Аватар',674],['badge','Метки',316],['ban','Баннер',20],['path','Путь',18],['btn','Кнопка',540],['grp','Группа кнопок',48]];
seg('cts','ctw',(root,k)=>{const q0=k==='search'?'кноп':k==='empty'?'таблица':'';
 root.innerHTML=`<div class="cct"><div class="cct__hd"><b>Компоненты</b><span></span></div><label class="cct__sr">${SR}<input placeholder="Поиск компонентов" aria-label="Поиск компонентов"><button class="xbtn" aria-label="Очистить поиск" hidden>${X}</button></label><div class="cct__ls"></div></div>`;
 const el=root.querySelector('.cct'),inp=el.querySelector('input'),cl=el.querySelector('.xbtn'),ls=el.querySelector('.cct__ls'),cnt=el.querySelector('.cct__hd span');let sel=null;inp.value=q0;
 const fade=()=>{ls.classList.toggle('ft',ls.scrollHeight>ls.clientHeight+1);ls.classList.toggle('end',ls.scrollTop+ls.clientHeight>=ls.scrollHeight-2)};ls.onscroll=fade;
 function draw(){cl.hidden=!inp.value;
  if(k==='load'){cnt.textContent='Загружаем…';ls.innerHTML=Array.from({length:6},()=>`<div class="cct__t sk"><div class="cct__pv"></div><b>.</b><span>.</span></div>`).join('');fade();return}
  const q=inp.value.trim().toLowerCase(),f=CT.filter(c=>c[1].toLowerCase().includes(q));cnt.textContent=`${f.length} ${pl(f.length,['компонент','компонента','компонентов'])}`;
  ls.innerHTML=f.length?f.map(([id,n,v])=>`<button class="cct__t${sel===id?' sel':''}" data-id="${id}"><div class="cct__pv"><svg viewBox="0 0 160 96">${P[id]}</svg></div><b>${n}</b><span>${v} ${pl(v,['вариант','варианта','вариантов'])}</span></button>`).join('')
   :`<div class="cct__em"><b>0 компонентов</b>Проверьте написание или очистите поиск<button class="ghost">Очистить поиск</button></div>`;
  ls.querySelectorAll('.cct__t').forEach(b=>b.onclick=()=>{sel=sel===b.dataset.id?null:b.dataset.id;draw()});
  const eb=ls.querySelector('.cct__em .ghost');if(eb)eb.onclick=()=>{inp.value='';draw();inp.focus()};fade()}
 inp.oninput=()=>{if(k==='load')k='ok';draw()};cl.onclick=e=>{e.preventDefault();inp.value='';draw();inp.focus()};
 draw();new ResizeObserver(fade).observe(ls)});
});
})();
