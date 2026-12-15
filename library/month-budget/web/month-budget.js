// Бюджет на месяц: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-month-budget="ok|near|over|empty">. Вручную: Studio['month-budget'](элемент, 'состояние').
(() => {
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;

const CI={food:L('<path class="f" d="M4 10h16l-1.6 8.3a2 2 0 0 1-2 1.7H7.6a2 2 0 0 1-2-1.7z"/><path d="M4 10h16l-1.6 8.3a2 2 0 0 1-2 1.7H7.6a2 2 0 0 1-2-1.7zM3 10h18M8 10l3-6M16 10l-3-6M9 13.5v3M12 13.5v3M15 13.5v3"/>'),
 cafe:L('<path class="f" d="M5 10h11v3.5a5 5 0 0 1-5 5h-1a5 5 0 0 1-5-5z"/><path d="M5 10h11v3.5a5 5 0 0 1-5 5h-1a5 5 0 0 1-5-5zM16 11.5h1.2a2.3 2.3 0 0 1 0 4.6H15.6M4 21h13M8.5 3.5c-.8 1 .8 2 0 3.5M12 3.5c-.8 1 .8 2 0 3.5"/>'),
 car:L('<path class="f" d="M6 4h12a2 2 0 0 1 2 2v5H4V6a2 2 0 0 1 2-2z"/><path d="M6 4h12a2 2 0 0 1 2 2v11a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V6a2 2 0 0 1 2-2zM4 11h16M7 18v2.5M17 18v2.5M9 7h6M7.5 14.5h.01M16.5 14.5h.01"/>'),
 bag:L('<path class="f" d="M6 8h12l1 12H5z"/><path d="M6 8h12l1 12a1 1 0 0 1-1 1H6a1 1 0 0 1-1-1zM9 11V7a3 3 0 0 1 6 0v4"/>')};
const FIRE=L('<path class="f" d="M12 3c1 3 5 5 5 10a5 5 0 0 1-10 0c0-2 1-3.5 2-4.5.3 1.5 1 2.5 2 3 0-3-1-5.5 1-8.5z"/><path d="M12 3c1 3 5 5 5 10a5 5 0 0 1-10 0c0-2 1-3.5 2-4.5.3 1.5 1 2.5 2 3 0-3-1-5.5 1-8.5z"/>'),
 STAR=L('<path class="f" d="M12 3.5l2.6 5.3 5.9.8-4.3 4.1 1 5.8-5.2-2.7-5.2 2.7 1-5.8L3.5 9.6l5.9-.8z"/><path d="M12 3.5l2.6 5.3 5.9.8-4.3 4.1 1 5.8-5.2-2.7-5.2 2.7 1-5.8L3.5 9.6l5.9-.8z"/>'),
 WARN=L('<path class="f" d="M10.3 5a2 2 0 0 1 3.4 0l7 12a2 2 0 0 1-1.7 3H5a2 2 0 0 1-1.7-3z"/><path d="M10.3 5a2 2 0 0 1 3.4 0l7 12a2 2 0 0 1-1.7 3H5a2 2 0 0 1-1.7-3zM12 10v3.5M12 16.5h.01"/>'),
 PLUS=L('<path d="M12 5v14M5 12h14"/>'),
 SIREN=L('<path class="f" d="M6 16v-5a6 6 0 0 1 12 0v5l1.5 2h-15z"/><path d="M6 16v-5a6 6 0 0 1 12 0v5l1.5 2h-15zM10 20.5a2 2 0 0 0 4 0M12 3v2"/>');
const CAT=[['food','Продукты','--ink'],['cafe','Кафе','--ok'],['car','Транспорт','--plan'],['bag','Покупки','--orange']];
const BG={ok:{v:[300,150,120,80],sk:7,m:['--orange',STAR,'Экономия','Траты на 15% ниже среднего']},
 near:{v:[520,310,180,70],sk:12,m:['--run',WARN,'Осталось 120 $','До конца месяца 9 дней']},
 over:{v:[610,390,190,120],sk:0,m:['--bad',WARN,'Превышен на 110&nbsp;$','Лимит предупредил 3 дня назад']},
 empty:{v:[0,0,0,0],sk:0,m:['--mut',PLUS,'0 трат в этом месяце','Добавьте первую трату, и полоса начнёт заполняться']}};
const fmt=n=>n.toLocaleString('ru-RU').replace(/ /g,' ');
function budget(root,k){const d=BG[k],cap=1200,sum=d.v.reduce((a,b)=>a+b,0),sc=Math.max(cap,sum);let pick=null,on=k!=='empty';
 root.innerHTML=`<div class="bg"><div class="bg__in"><div class="bg__hd"><b>Бюджет на месяц</b>${d.sk?`<span class="bg__sk" title="${d.sk} дней подряд в рамках бюджета">${FIRE}${d.sk}<em> дней подряд</em></span>`:''}</div>
 <div class="bg__sum"><b>${fmt(sum)} $</b><span>/ ${fmt(cap)} $</span></div>
 <div class="bg__bar">${CAT.map(([,,c],i)=>`<i style="--c:var(${k==='over'&&i===0?c:c});--w:0%" data-i="${i}"></i>`).join('')}${k==='over'?`<i style="--c:var(--bad);--w:0%" data-x></i>`:''}</div>
 <div class="bg__cs">${CAT.map(([ic,n,c],i)=>`<button class="bg__c" data-i="${i}" style="--c:var(${c})"><i>${CI[ic]}</i><span>${n}</span><b>${fmt(d.v[i])} $</b></button>`).join('')}</div>
 <div class="bg__ms" style="--m:var(${d.m[0]})"><i>${d.m[1]}</i><div><b>${d.m[2]}</b><span>${d.m[3]}</span></div></div></div>
 <div class="bg__ft"><i>${SIREN}</i><div><b>Лимит трат</b><span>Предупредить до превышения</span></div><button class="bg__tg" role="switch" aria-checked="${on}" aria-label="Лимит трат"><i></i></button></div></div>`;
 const bar=root.querySelector('.bg__bar'),seg=[...bar.querySelectorAll('i[data-i]')];
 // полоса: доли от бюджета; при превышении красный хвост — то, что сверх лимита
 const gap=(seg.length-1)*3;
 requestAnimationFrame(()=>requestAnimationFrame(()=>{let used=0;seg.forEach((s,i)=>{let v=d.v[i];if(k==='over'){v=Math.max(0,Math.min(v,cap-used));used+=v}s.style.setProperty('--w',`calc((100% - ${gap+(k==='over'?3:0)}px) * ${v/sc})`)});
  const x=bar.querySelector('[data-x]');if(x)x.style.setProperty('--w',`calc((100% - ${gap+3}px) * ${(sum-cap)/sc})`)}));
 root.querySelectorAll('.bg__c').forEach(b=>b.onclick=()=>{const i=+b.dataset.i;pick=pick===i?null:i;bar.classList.toggle('pick',pick!=null);seg.forEach((s,j)=>s.classList.toggle('on',j===pick));root.querySelectorAll('.bg__c').forEach((c,j)=>c.classList.toggle('on',j===pick))});
 const tg=root.querySelector('.bg__tg');tg.onclick=()=>{on=!on;tg.setAttribute('aria-checked',on)};
}
const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-month-budget',k);budget(el,k)};set(k)};
window.Studio=window.Studio||{};window.Studio['month-budget']=mount;
document.querySelectorAll('[data-month-budget]').forEach(el=>mount(el,el.getAttribute('data-month-budget')||'ok'));
})();
