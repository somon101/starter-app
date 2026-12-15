// Уведомления: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-alerts-list="all|live|long|empty">. Вручную: Studio['alerts-list'](элемент, 'состояние').
(() => {
const safe=f=>{try{f()}catch(e){console.error(e)}};
const seg=(id,_w,fn)=>{if(id!=='als')return;const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-alerts-list',k);fn(el,k,set)};set(k)};window.Studio=window.Studio||{};window.Studio['alerts-list']=mount;document.querySelectorAll('[data-alerts-list]').forEach(el=>mount(el,el.getAttribute('data-alerts-list')||'all'))};
/* общее для карточек 6–14 */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),RT=L('<path d="M9 6l6 6-6 6"/>'),PL=L('<path d="M12 5v14M5 12h14"/>'),X=L('<path d="M6 6l12 12M18 6L6 18"/>'),OKI=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>');
// переключатель состояний карточки; возвращает функцию, которая ставит состояние из кода
/* 11. уведомления */
safe(()=>{
const AT={info:['--blue',L('<circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/>')],ok:['--ok',L('<circle cx="12" cy="12" r="9"/><path d="M8 12.5l2.7 2.7L16 10"/>')],
 warn:['--run',L('<path d="M10.3 4.3a2 2 0 0 1 3.4 0l7.3 12.7a2 2 0 0 1-1.7 3H4.7a2 2 0 0 1-1.7-3z"/><path d="M12 10v4M12 17h.01"/>')],err:['--bad',L('<circle cx="12" cy="12" r="9"/><path d="M9.5 9.5l5 5M14.5 9.5l-5 5"/>')]};
const AM=[['info','Доступно обновление','Новая версия Студии готова к установке.'],['ok','Изменения сохранены','Макет отправлен, Студия примет его сама.'],['warn','Мало места на диске','Осталось 2 ГБ, удалите старые сборки.'],['err','Не удалось отправить','Нет связи с GitHub, попробуем ещё раз.']];
const toast=(t,extra='')=>{const[c,ic]=AT[t[0]];return `<div class="al__t" style="--c:var(${c})" role="${t[0]==='err'?'alert':'status'}"><i class="al__ic">${ic}</i><div class="al__x"><b>${t[1]}</b><span>${t[2]}</span>${extra}</div><button class="al__cl" aria-label="Закрыть">${X}</button></div>`};
seg('als','alw',(root,k,set)=>{
 const el=document.createElement('div');el.className='al';root.replaceChildren(el);
 const empty=()=>{el.innerHTML=`<div class="al__em"><b>0 уведомлений</b><span>Здесь появятся сообщения о сохранении, обновлениях и ошибках</span><button>Показать снова</button></div>`;el.querySelector('button').onclick=()=>set('all')};
 const close=n=>{if(n.classList.contains('out'))return;n.style.height=n.offsetHeight+'px';n.offsetHeight;n.classList.add('out');setTimeout(()=>{n.remove();if(k!=='live'&&!el.querySelector('.al__t'))empty()},260)};
 const bind=()=>el.querySelectorAll('.al__t').forEach(n=>n.querySelector('.al__cl').onclick=()=>close(n));
 if(k==='empty'){empty();return}
 if(k==='all'){el.innerHTML=AM.map(t=>toast(t)).join('');bind();return}
 if(k==='long'){el.innerHTML=toast(['err','Не удалось отправить изменения в репозиторий','GitHub не ответил за 30 секунд. Изменения сохранены у вас в папке, ничего не потеряно. Проверьте интернет и нажмите «Повторить».'],'<button class="al__ac">Повторить</button>')+toast(AM[1]);bind();
  el.querySelector('.al__ac').onclick=e=>{const n=e.target.closest('.al__t');n.insertAdjacentHTML('beforebegin',toast(['ok','Изменения отправлены','Студия примет обновление сама.']));const nn=n.previousElementSibling;nn.classList.add('in');n.remove();bind()};return}
 // появление: новое сверху, само закрывается через 5 секунд
 let i=0;const add=()=>{if(!el.isConnected)return;el.insertAdjacentHTML('afterbegin',toast(AM[i++%4]));const n=el.firstElementChild;n.classList.add('in','tm');bind();
  setTimeout(()=>n.isConnected&&close(n),5000);const all=[...el.querySelectorAll('.al__t:not(.out)')];if(all.length>3)close(all[all.length-1]);setTimeout(add,1700)};add()});
});
})();
