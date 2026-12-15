// Тариф: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-pricing-card="year|month|tip|cur">. Вручную: Studio['pricing-card'](элемент, 'состояние').
(() => {
const safe=f=>{try{f()}catch(e){console.error(e)}};
const seg=(id,_w,fn)=>{if(id!=='prs')return;const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-pricing-card',k);fn(el,k,set)};set(k)};window.Studio=window.Studio||{};window.Studio['pricing-card']=mount;document.querySelectorAll('[data-pricing-card]').forEach(el=>mount(el,el.getAttribute('data-pricing-card')||'year'))};
/* общее для карточек 15–25 */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),RT=L('<path d="M9 6l6 6-6 6"/>'),LF=L('<path d="M15 6l-6 6 6 6"/>'),UD=L('<path d="M8 9l4-4 4 4M8 15l4 4 4-4"/>'),PL=L('<path d="M12 5v14M5 12h14"/>'),X=L('<path d="M6 6l12 12M18 6L6 18"/>'),OK=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>'),
 SR=L('<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>'),TR=L('<path d="M4 7h16M9 7V5h6v2M6.5 7l1 13h9l1-13M10 11v5M14 11v5"/>'),CP=L('<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3"/>'),
 MORE=L('<path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3"/>'),VMORE=L('<path d="M12 5h.01M12 12h.01M12 19h.01" stroke-width="3"/>'),ED=L('<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>');
const pl=(n,f)=>f[(n%10==1&&n%100!=11)?0:(n%10>=2&&n%10<=4&&(n%100<10||n%100>=20))?1:2];
const ini=n=>n.split(' ').map(w=>w[0]).join('').slice(0,2);
const copy=t=>{try{navigator.clipboard&&navigator.clipboard.writeText(t).catch(()=>{})}catch(e){}};
/* 24. тариф */
safe(()=>{
const STAR=L('<path d="M12 3.5l2.6 5.3 5.9.8-4.3 4.1 1 5.8-5.2-2.7-5.2 2.7 1-5.8L3.5 9.6l5.9-.8z" fill="currentColor"/>'),INF=L('<circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/>'),AR=L('<path d="M5 12h14M13 6l6 6-6 6"/>');
const FE=['Котировки в реальном времени','Продвинутые графики','Анализ сделок','Доступ по API'];
const PR={year:['Оплата за год','29 $'],month:['Оплата помесячно','35 $'],tip:['Оплата за год','29 $'],cur:['Оплата за год','29 $']};
seg('prs','prw',(root,k)=>{const[per,price]=PR[k];let tip=k==='tip',cur=k==='cur';
 root.innerHTML=`<div class="pr"><div class="pr__c"><div class="pr__hd"><div><b>Бизнес</b><span>${per}</span></div><span class="pr__bd"><i>${STAR}</i>Популярный</span></div>
 <div class="pr__in"><b>Входит</b>${FE.map((f,i)=>`<div class="pr__f"><i>${OK}</i>${i===1?`<button aria-describedby="prtp">${f}</button>`:`<span>${f}</span>`}</div>`).join('')}
 <div class="pr__tp" id="prtp" role="tooltip">${INF}Свои интервалы, технические индикаторы и история данных, чтобы принимать точные решения.</div></div>
 <div class="pr__pr"><b>${price}</b><span>за пользователя в месяц</span></div><button class="pr__go"></button></div></div>`;
 const el=root.querySelector('.pr'),tp=el.querySelector('.pr__tp'),tb=el.querySelector('.pr__f button'),go=el.querySelector('.pr__go');
 const draw=()=>{tp.style.top=(tb.offsetTop+tb.offsetHeight+8)+'px';tp.classList.toggle('on',tip);tb.classList.toggle('on',tip);go.disabled=cur;go.className='pr__go';go.innerHTML=cur?OK+'Ваш тариф':'Перейти на Бизнес'+AR};
 tb.onclick=()=>{tip=!tip;draw()};tb.onmouseenter=()=>{tip=true;draw()};tb.onmouseleave=()=>{if(k!=='tip'){tip=false;draw()}};
 go.onclick=()=>{go.disabled=true;go.classList.add('ld');go.textContent='Подключаем…';setTimeout(()=>{if(el.isConnected){cur=true;draw()}},1000)};
 draw()});
});
})();
