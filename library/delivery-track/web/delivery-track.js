// Доставка: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-delivery-track="go|near|late|done">. Вручную: Studio['delivery-track'](элемент, 'состояние').
(() => {
/* доставка */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const CHAT=L('<path d="M4 5h16v11H9l-5 4z"/><path d="M8 9.5h8M8 12.5h5"/>'),OK=L('<circle cx="12" cy="12" r="9"/><path d="M8 12.5l2.8 2.8L16 10"/>');
const TRUCK=`<svg viewBox="0 0 124 72"><g class="bd"><rect class="bx" x="0" y="2" width="78" height="50" rx="4"/><rect class="sh" x="0" y="46" width="78" height="6" rx="2"/>
<path class="bx" d="M81 18h20q5 0 8 5l9 15q2 3 2 7v11H81z"/><path class="gl" d="M87 23h13l8 13H87z"/><rect class="sh" x="81" y="50" width="39" height="6" rx="2"/><rect class="lt" x="116" y="44" width="4" height="4" rx="1"/></g>
<g class="wl"><circle class="wh" cx="22" cy="60" r="10"/><circle class="hb" cx="22" cy="60" r="4"/><rect class="hb" x="21" y="52" width="2" height="4"/></g>
<g class="wl"><circle class="wh" cx="102" cy="60" r="10"/><circle class="hb" cx="102" cy="60" r="4"/><rect class="hb" x="101" y="52" width="2" height="4"/></g></svg>`;
const DL={go:{h:'Заказ в пути',t:['2ч','24м'],el:'Примерное время прибытия',p:.22,ms:'Выехал со склада в 11:40'},
 near:{h:'Курьер рядом',t:['8','мин'],el:'Примерное время прибытия',p:.86,ms:'Осталось 1,2 км'},
 late:{h:'Опаздывает',t:['3ч','10м'],el:'Новое время прибытия',p:.4,s:'--run',ms:'Задержка 45 мин: пробка на дороге'},
 done:{h:'Доставлено',ok:1,el:'Доставлено сегодня в 14:32',p:1,ms:'Оцените доставку в чате с курьером'}};
function deliv(root,k){const d=DL[k];
 root.innerHTML=`<div class="dl${d.ok?'':' dl--go'}" style="${d.s?`--s:var(${d.s})`:''}"><h3 class="dl__h">${d.h}</h3>
 <div class="dl__row"><div class="dl__eta"><span class="dl__t">${d.ok?OK:`<b>${d.t[0]}</b><small>${d.t[1]}</small>`}</span><span class="dl__el">${d.el}</span></div>
 <div class="dl__who"><span class="dl__av">БА</span><span class="dl__nm"><b>Борис Алиев</b><span>Курьер</span></span><button class="dl__ch" title="Написать курьеру" aria-label="Написать курьеру">${CHAT}</button></div></div>
 <div class="dl__rd"><div class="dl__tr">${TRUCK}</div><div class="dl__bar"><i></i></div></div><div class="dl__ms">${d.ms}</div></div>`;
 const dl=root.querySelector('.dl'),ms=root.querySelector('.dl__ms');
 requestAnimationFrame(()=>requestAnimationFrame(()=>dl.style.setProperty('--p',d.p)));
 if(!d.ok)setTimeout(()=>dl.isConnected&&dl.classList.remove('dl--go'),1300);
 let t;root.querySelector('.dl__ch').onclick=()=>{ms.textContent='Открывается чат с курьером';clearTimeout(t);t=setTimeout(()=>ms.textContent=d.ms,1500)};
}
const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-delivery-track',k);deliv(el,k)};set(k)};
window.Studio=window.Studio||{};window.Studio['delivery-track']=mount;
document.querySelectorAll('[data-delivery-track]').forEach(el=>mount(el,el.getAttribute('data-delivery-track')||'go'));
})();
