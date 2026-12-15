// Настройка с переключателем: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-setting-switch="off|on|busy|dis">. Вручную: Studio['setting-switch'](элемент, 'состояние').
(() => {
const safe=f=>{try{f()}catch(e){console.error(e)}};
const seg=(id,_w,fn)=>{if(id!=='sws')return;const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-setting-switch',k);fn(el,k,set)};set(k)};window.Studio=window.Studio||{};window.Studio['setting-switch']=mount;document.querySelectorAll('[data-setting-switch]').forEach(el=>mount(el,el.getAttribute('data-setting-switch')||'off'))};
/* общее для карточек 6–14 */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),RT=L('<path d="M9 6l6 6-6 6"/>'),PL=L('<path d="M12 5v14M5 12h14"/>'),X=L('<path d="M6 6l12 12M18 6L6 18"/>'),OKI=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>');
// переключатель состояний карточки; возвращает функцию, которая ставит состояние из кода
/* 6. настройка с переключателем */
safe(()=>{
const FACE=L('<path d="M4 8V6a2 2 0 0 1 2-2h2M16 4h2a2 2 0 0 1 2 2v2M20 16v2a2 2 0 0 1-2 2h-2M8 20H6a2 2 0 0 1-2-2v-2"/><path d="M9 9v1.5M15 9v1.5M12 9v4h-1M9.5 15.5a3.6 3.6 0 0 0 5 0"/>'),
 LOCK=L('<rect x="5" y="11" width="14" height="9" rx="2"/><path d="M8 11V8a4 4 0 0 1 8 0v3M12 15v1.5"/>');
const S={off:['Открывать приложение по Face ID',false],on:['Открывать приложение по Face ID',true],busy:['Проверяем лицо…',true],dis:['Сначала настройте Face ID на телефоне',false]};
seg('sws','sww',(root,k)=>{let st=k,tm;
 root.innerHTML=`<div class="sw"><div class="sw__r"><i class="sw__ic">${FACE}</i><div class="sw__tx"><b>Вход по лицу</b><span></span></div><button class="sw__tg" role="switch" aria-label="Вход по лицу"><i></i></button></div>
 <div class="sw__r"><i class="sw__ic">${LOCK}</i><div class="sw__tx"><b>Код-пароль</b><span>Запрашивать при каждом входе</span></div><button class="sw__tg" role="switch" aria-checked="true" aria-label="Код-пароль"><i></i></button></div></div>`;
 const r=root.querySelector('.sw__r'),tg=r.querySelector('.sw__tg'),sp=r.querySelector('span'),t2=root.querySelectorAll('.sw__tg')[1];
 const draw=()=>{const[s,on]=S[st];sp.textContent=s;tg.setAttribute('aria-checked',on);tg.classList.toggle('busy',st==='busy');tg.disabled=st==='dis';r.classList.toggle('dis',st==='dis')};
 tg.onclick=()=>{if(st==='busy'||st==='dis')return;if(st==='off'){st='busy';draw();clearTimeout(tm);tm=setTimeout(()=>{if(st==='busy'&&tg.isConnected){st='on';draw()}},1400)}else{st='off';draw()}};
 t2.onclick=()=>t2.setAttribute('aria-checked',t2.getAttribute('aria-checked')!=='true');
 draw()});
});
})();
