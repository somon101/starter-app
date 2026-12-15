// Новый пользователь: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-new-user="empty|fill|err|saved">. Вручную: Studio['new-user'](элемент, 'состояние').
(() => {
const safe=f=>{try{f()}catch(e){console.error(e)}};
const seg=(id,_w,fn)=>{if(id!=='uss')return;const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-new-user',k);fn(el,k,set)};set(k)};window.Studio=window.Studio||{};window.Studio['new-user']=mount;document.querySelectorAll('[data-new-user]').forEach(el=>mount(el,el.getAttribute('data-new-user')||'empty'))};
/* общее для карточек 15–25 */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),RT=L('<path d="M9 6l6 6-6 6"/>'),LF=L('<path d="M15 6l-6 6 6 6"/>'),UD=L('<path d="M8 9l4-4 4 4M8 15l4 4 4-4"/>'),PL=L('<path d="M12 5v14M5 12h14"/>'),X=L('<path d="M6 6l12 12M18 6L6 18"/>'),OK=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>'),
 SR=L('<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>'),TR=L('<path d="M4 7h16M9 7V5h6v2M6.5 7l1 13h9l1-13M10 11v5M14 11v5"/>'),CP=L('<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3"/>'),
 MORE=L('<path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3"/>'),VMORE=L('<path d="M12 5h.01M12 12h.01M12 19h.01" stroke-width="3"/>'),ED=L('<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>');
const pl=(n,f)=>f[(n%10==1&&n%100!=11)?0:(n%10>=2&&n%10<=4&&(n%100<10||n%100>=20))?1:2];
const ini=n=>n.split(' ').map(w=>w[0]).join('').slice(0,2);
const copy=t=>{try{navigator.clipboard&&navigator.clipboard.writeText(t).catch(()=>{})}catch(e){}};
/* 16. новый пользователь */
safe(()=>{
const CAM=L('<path d="M4 8h3l2-2.5h6L17 8h3v11H4z"/><circle cx="12" cy="13" r="3.2"/>'),PERS=`<svg viewBox="0 0 24 24"><circle cx="12" cy="8" r="4.2"/><path d="M3.5 21c1-5 4.6-7.5 8.5-7.5s7.5 2.5 8.5 7.5z"/></svg>`;
const US={empty:['',''],fill:['Андрей Ким','Дизайнер интерфейсов'],err:['','Дизайнер интерфейсов'],saved:['Андрей Ким','Дизайнер интерфейсов']};
seg('uss','usw',(root,k,set)=>{const[n0,t0]=US[k];let saved=k==='saved';
 root.innerHTML=`<div class="us"><div class="us__hd"><b>Новый пользователь</b><button class="xbtn" aria-label="Закрыть">${X}</button></div><div class="us__bd">
 <div class="us__ph"><label class="us__av" title="Выбрать фото"><span class="us__img">${PERS}</span><i class="us__cam">${CAM}</i><input type="file" accept="image/*" aria-label="Фото"></label><b>Загрузить фото</b><span class="us__hn">До 2 МБ</span><button class="ghost us__pk">Выбрать фото</button></div>
 <div class="us__fm"><label class="us__f" data-f="n"><span>Имя <i title="Так человека увидят в проектах">?</i></span><input value="${n0}" placeholder="Например, Анна Ким"></label>
 <label class="us__f" data-f="t"><span>Должность <i title="Необязательно">?</i></span><input value="${t0}" placeholder="Например, дизайнер"></label><div class="us__er"></div><button class="us__go"></button></div></div></div>`;
 const el=root.querySelector('.us'),img=el.querySelector('.us__img'),fi=el.querySelector('input[type=file]'),hn=el.querySelector('.us__hn'),nm=el.querySelector('[data-f=n] input'),er=el.querySelector('.us__er'),go=el.querySelector('.us__go');
 let photo=false;
 const face=()=>{if(photo)return;const v=nm.value.trim();img.style.background='';if(v){img.innerHTML=ini(v);img.style.background='linear-gradient(150deg,color-mix(in srgb,var(--blue) 70%,white),var(--blue))'}else img.innerHTML=PERS};
 const draw=()=>{go.className='us__go'+(saved?' ok':'');go.disabled=saved;go.innerHTML=saved?OK+'Сохранено':'Сохранить';face()};
 const bad=m=>{el.querySelector('[data-f=n]').classList.toggle('bad',!!m);er.textContent=m||''};
 if(k==='err')bad('Введите имя');
 el.querySelectorAll('.us__f input').forEach(i=>i.oninput=()=>{saved=false;if(nm.value.trim())bad('');draw()});
 go.onclick=()=>{if(!nm.value.trim()){bad('Введите имя');nm.focus();return}go.disabled=true;go.innerHTML='<span class="spin"></span>Сохраняем…';setTimeout(()=>{if(el.isConnected){saved=true;draw()}},800)};
 el.querySelector('.us__pk').onclick=()=>fi.click();
 fi.onchange=()=>{const f=fi.files[0];if(!f)return;if(f.size>2*1024*1024){hn.textContent='Файл больше 2 МБ';hn.classList.add('bad');return}hn.textContent=f.name.length>18?'Фото выбрано':f.name;hn.classList.remove('bad');photo=true;img.innerHTML='';img.style.background=`center/cover url(${URL.createObjectURL(f)})`;saved=false;draw()};
 el.querySelector('.us__hd .xbtn').onclick=()=>{root.innerHTML=`<div class="us__cl">Окно закрыто<button class="ghost">Открыть</button></div>`;root.querySelector('button').onclick=()=>set('empty')};
 draw()});
});
})();
