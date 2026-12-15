// Приглашение: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-invite-card="ok|load|done|hide">. Вручную: Studio['invite-card'](элемент, 'состояние').
(() => {
const safe=f=>{try{f()}catch(e){console.error(e)}};
const seg=(id,_w,fn)=>{if(id!=='ivs')return;const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-invite-card',k);fn(el,k,set)};set(k)};window.Studio=window.Studio||{};window.Studio['invite-card']=mount;document.querySelectorAll('[data-invite-card]').forEach(el=>mount(el,el.getAttribute('data-invite-card')||'ok'))};
/* общее для карточек 6–14 */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),RT=L('<path d="M9 6l6 6-6 6"/>'),PL=L('<path d="M12 5v14M5 12h14"/>'),X=L('<path d="M6 6l12 12M18 6L6 18"/>'),OKI=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>');
// переключатель состояний карточки; возвращает функцию, которая ставит состояние из кода
/* 13. приглашение */
safe(()=>{
const CHAT=L('<path d="M3.5 6.5a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2V12a2 2 0 0 1-2 2H9l-3.5 2.8V14a2 2 0 0 1-2-2z"/><path d="M15.5 8.5h3a2 2 0 0 1 2 2V16a2 2 0 0 1-2 2v2.5L15.5 18h-3a2 2 0 0 1-2-2"/>'),SMILE=L('<circle cx="12" cy="12" r="8.5"/><path d="M9 10h.01M15 10h.01M8.8 14a4.3 4.3 0 0 0 6.4 0"/>');
seg('ivs','ivw',(root,k,set)=>{
 if(k==='hide'){root.innerHTML=`<div class="iv__pl">Приглашение скрыто<button>Вернуть</button></div>`;root.querySelector('button').onclick=()=>set('ok');return}
 root.innerHTML=`<div class="iv${k==='done'?' done':''}"><div class="iv__hd"><b>Попробуйте новый голосовой режим</b></div><div class="iv__bd">
 <div class="iv__f"><i>${CHAT}</i><div><b>Живой разговор</b><span>Отвечает сразу, его можно перебивать</span></div></div>
 <div class="iv__f"><i>${SMILE}</i><div><b>Эмоции и тон</b><span>Понимает шутки, иронию и интонацию</span></div></div>
 <hr><p>Голосовой режим может ошибаться. Доступ и лимиты могут меняться. <button class="iv__lm" title="Откроет страницу помощи">Подробнее</button> о голосовом режиме.</p>
 <button class="iv__go">Начать разговор</button><button class="iv__no">Позже</button>
 <div class="iv__dn"><i>${OKI}</i><b>Голосовой режим включён</b><span>Скажите «Привет», чтобы начать</span><button class="iv__no">Закрыть</button></div></div></div>`;
 const el=root.querySelector('.iv'),go=el.querySelector('.iv__go');
 const load=()=>{go.classList.add('ld');go.disabled=true;go.textContent='Подключаем…'};
 if(k==='load')load();
 go.onclick=()=>{load();setTimeout(()=>{if(el.isConnected)el.classList.add('done')},1300)};
 el.querySelectorAll('.iv__no').forEach(b=>b.onclick=()=>set('hide'))});
});
})();
