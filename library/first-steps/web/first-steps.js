// Первые шаги: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-first-steps="start|prog|all|shut">. Вручную: Studio['first-steps'](элемент, 'состояние').
(() => {
const safe=f=>{try{f()}catch(e){console.error(e)}};
const seg=(id,_w,fn)=>{if(id!=='gss')return;const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-first-steps',k);fn(el,k,set)};set(k)};window.Studio=window.Studio||{};window.Studio['first-steps']=mount;document.querySelectorAll('[data-first-steps]').forEach(el=>mount(el,el.getAttribute('data-first-steps')||'start'))};
/* общее для карточек 15–25 */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),RT=L('<path d="M9 6l6 6-6 6"/>'),LF=L('<path d="M15 6l-6 6 6 6"/>'),UD=L('<path d="M8 9l4-4 4 4M8 15l4 4 4-4"/>'),PL=L('<path d="M12 5v14M5 12h14"/>'),X=L('<path d="M6 6l12 12M18 6L6 18"/>'),OK=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>'),
 SR=L('<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>'),TR=L('<path d="M4 7h16M9 7V5h6v2M6.5 7l1 13h9l1-13M10 11v5M14 11v5"/>'),CP=L('<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3"/>'),
 MORE=L('<path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3"/>'),VMORE=L('<path d="M12 5h.01M12 12h.01M12 19h.01" stroke-width="3"/>'),ED=L('<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>');
const pl=(n,f)=>f[(n%10==1&&n%100!=11)?0:(n%10>=2&&n%10<=4&&(n%100<10||n%100>=20))?1:2];
const ini=n=>n.split(' ').map(w=>w[0]).join('').slice(0,2);
const copy=t=>{try{navigator.clipboard&&navigator.clipboard.writeText(t).catch(()=>{})}catch(e){}};
/* 17. первые шаги */
safe(()=>{
const ST=['Профиль заполнен','Создайте первый макет','Подключите проект','Возьмите первый компонент','Посмотрите идеи дня'];
const GS={start:{d:[0],w:null,o:true},prog:{d:[0,3],w:2,o:true},all:{d:[0,1,2,3,4],w:null,o:true},shut:{d:[0,3],w:null,o:false}};
seg('gss','gsw',(root,k)=>{const s={d:new Set(GS[k].d),w:GS[k].w,o:GS[k].o};
 root.innerHTML=`<div class="gs"><div class="gs__c"><button class="gs__hd"><span></span>${DN}</button><div class="gs__ls"></div></div><div class="gs__rg" role="img"><svg viewBox="0 0 38 38"><circle class="rb" cx="19" cy="19" r="16"/><circle class="ar" cx="19" cy="19" r="16" pathLength="100" stroke-dasharray="0 100"/></svg><b></b></div></div>`;
 const el=root.querySelector('.gs'),c=el.querySelector('.gs__c'),ls=el.querySelector('.gs__ls'),hd=el.querySelector('.gs__hd'),rg=el.querySelector('.gs__rg');
 const draw=()=>{const n=s.d.size,all=n===ST.length;hd.querySelector('span').textContent=all?'Всё готово':'Первые шаги';hd.setAttribute('aria-expanded',s.o);c.classList.toggle('shut',!s.o);
  ls.innerHTML=ST.map((t,i)=>{const dn=s.d.has(i),wk=s.w===i;return `<button class="gs__r${dn?' dn':''}" data-i="${i}"${dn?' aria-disabled="true"':''}><i class="gs__s ${dn?'ok':wk?'wk':'td'}">${dn?OK:''}</i><span>${t}</span>${RT}</button>`}).join('');
  ls.querySelectorAll('.gs__r').forEach(b=>b.onclick=()=>{const i=+b.dataset.i;if(s.d.has(i))return;s.d.add(i);if(s.w===i)s.w=null;draw()});
  rg.querySelector('.ar').setAttribute('stroke-dasharray',`${n/ST.length*100} 100`);rg.classList.toggle('all',all);rg.querySelector('b').innerHTML=all?`<span style="color:var(--ok)">${OK}</span>`:`${n}/${ST.length}`;rg.setAttribute('aria-label',`Готово ${n} из ${ST.length}`);
  const ic=rg.querySelector('b svg');if(ic){ic.style.width='18px';ic.style.height='18px';ic.style.strokeWidth='2.6'}};
 hd.onclick=()=>{s.o=!s.o;draw()};draw()});
});
})();
