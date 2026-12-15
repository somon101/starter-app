// Чеки на возврат: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-refund-receipts="ok|soon|load|empty">. Вручную: Studio['refund-receipts'](элемент, 'состояние').
(() => {
const safe=f=>{try{f()}catch(e){console.error(e)}};
const seg=(id,_w,fn)=>{if(id!=='dcs')return;const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-refund-receipts',k);fn(el,k,set)};set(k)};window.Studio=window.Studio||{};window.Studio['refund-receipts']=mount;document.querySelectorAll('[data-refund-receipts]').forEach(el=>mount(el,el.getAttribute('data-refund-receipts')||'ok'))};
/* общее для карточек 6–14 */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),RT=L('<path d="M9 6l6 6-6 6"/>'),PL=L('<path d="M12 5v14M5 12h14"/>'),X=L('<path d="M6 6l12 12M18 6L6 18"/>'),OKI=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>');
// переключатель состояний карточки; возвращает функцию, которая ставит состояние из кода
/* 7. чеки на возврат */
safe(()=>{
const DOC=L('<path d="M14 3H7a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V8z"/><path d="M14 3v5h5M9 13h6M9 17h4"/>'),
 TAG=L('<path d="M20.6 13.4l-7.2 7.2a2 2 0 0 1-2.8 0L3 13V3h10l7.6 7.6a2 2 0 0 1 0 2.8z"/><circle cx="7.5" cy="7.5" r="1.3"/>');
const IT=[['Наушники','4512','24 дек',14],['Кроссовки','3381','20 дек',10],['Кофеварка','2290','18 дек',8],['Рюкзак','1874','16 дек',6],['Настольная лампа','1502','15 дек',5]];
const SOON=[14,2,1,6,0];
const row=([n,no,dt],d,cls='')=>{const c=d===0?'--bad':d<=2?'--orange':'--ok';
 return `<button class="dc__r${d===0?' ex':''}${cls}" style="--c:var(${c})"><i class="dc__ic">${DOC}</i><div class="dc__tx"><b>${n}</b><span>Чек № ${no} · ${d===0?'срок вышел':'до '+dt}</span></div><span class="dc__d">${d===0?'Истёк':d+' дн.'}</span><i class="dc__tg" title="${d===0?'Срок возврата истёк':'На возврат осталось '+d+' дн.'}">${TAG}</i></button>`};
seg('dcs','dcw',(root,k,set)=>{let n=0;
 let body;
 if(k==='load')body=Array.from({length:5},()=>`<div class="dc__r sk"><i class="dc__ic">${DOC}</i><div class="dc__tx"><i></i><i></i></div><i class="dc__tg">${TAG}</i></div>`).join('');
 else if(k==='empty')body=`<div class="dc__em"><b>0 чеков</b><span>Добавьте чек, и мы напомним, когда заканчивается срок возврата</span></div>`;
 else body=IT.map((it,i)=>row(it,k==='soon'?SOON[i]:it[3])).join('');
 root.innerHTML=`<div class="dc"><div class="dc__hd"><b>Чеки на возврат</b><button class="dc__add">${PL}Чек</button></div><div class="dc__ls">${body}</div></div>`;
 const ls=root.querySelector('.dc__ls');
 // список длиннее окна: низ затемняется, пока не долистали
 const fade=()=>{ls.classList.toggle('ft',ls.scrollHeight>ls.clientHeight+1);ls.classList.toggle('end',ls.scrollTop+ls.clientHeight>=ls.scrollHeight-2)};ls.onscroll=fade;new ResizeObserver(fade).observe(ls);
 const bind=()=>ls.querySelectorAll('button.dc__r').forEach(b=>b.onclick=()=>{const was=b.classList.contains('sel');ls.querySelectorAll('.dc__r').forEach(x=>x.classList.remove('sel'));if(!was)b.classList.add('sel')});
 bind();
 root.querySelector('.dc__add').onclick=()=>{if(k==='empty'||k==='load'){set('ok');return}n++;ls.insertAdjacentHTML('afterbegin',row(['Новая покупка',String(5000+n),'28 дек'],14,' new'));ls.scrollTop=0;bind();fade()};
});
});
})();
