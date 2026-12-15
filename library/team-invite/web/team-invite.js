// Пригласить в команду: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-team-invite="ok|empty|err|sent">. Вручную: Studio['team-invite'](элемент, 'состояние').
(() => {
const safe=f=>{try{f()}catch(e){console.error(e)}};
const seg=(id,_w,fn)=>{if(id!=='tms')return;const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-team-invite',k);fn(el,k,set)};set(k)};window.Studio=window.Studio||{};window.Studio['team-invite']=mount;document.querySelectorAll('[data-team-invite]').forEach(el=>mount(el,el.getAttribute('data-team-invite')||'ok'))};
/* общее для карточек 15–25 */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),RT=L('<path d="M9 6l6 6-6 6"/>'),LF=L('<path d="M15 6l-6 6 6 6"/>'),UD=L('<path d="M8 9l4-4 4 4M8 15l4 4 4-4"/>'),PL=L('<path d="M12 5v14M5 12h14"/>'),X=L('<path d="M6 6l12 12M18 6L6 18"/>'),OK=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>'),
 SR=L('<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>'),TR=L('<path d="M4 7h16M9 7V5h6v2M6.5 7l1 13h9l1-13M10 11v5M14 11v5"/>'),CP=L('<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3"/>'),
 MORE=L('<path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3"/>'),VMORE=L('<path d="M12 5h.01M12 12h.01M12 19h.01" stroke-width="3"/>'),ED=L('<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>');
const pl=(n,f)=>f[(n%10==1&&n%100!=11)?0:(n%10>=2&&n%10<=4&&(n%100<10||n%100>=20))?1:2];
const ini=n=>n.split(' ').map(w=>w[0]).join('').slice(0,2);
const copy=t=>{try{navigator.clipboard&&navigator.clipboard.writeText(t).catch(()=>{})}catch(e){}};
/* 18. пригласить в команду */
safe(()=>{
const LNK=L('<path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1"/><path d="M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1"/>'),ERR=L('<circle cx="12" cy="12" r="9"/><path d="M12 8v5M12 16h.01"/>');
const AC=['--blue','--pink','--teal','--orange','--plan','--cyan'];
const MB=[['Арина Фомина','arina@company.ru','on'],['Юлия Ланина','yulia@company.ru','a1'],['Роман Седов','roman@company.ru','a2'],['Фёдор Юрин','fedor@company.ru','off']];
const SS={on:['--ok','В сети'],a1:['--run','Отошла (2 мин)'],a2:['--run','Отошёл (2 дня)'],off:['--bad','Неактивен (1 год)'],inv:['--mut','Приглашён']};
const okMail=v=>!v.includes('@')||/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(v);
seg('tms','tmw',(root,k)=>{
 let chips=k==='ok'?['Ричард Вин']:k==='err'?['tim@mail']:[],mem=MB.map((m,i)=>[...m,AC[i]]);
 if(k==='sent')mem.unshift(['Ричард Вин','richard@company.ru','inv',AC[4]]);
 root.innerHTML=`<div class="tm"><div class="tm__hd"><b>Пригласить в команду</b><button class="xbtn" aria-label="Закрыть">${X}</button></div><div class="tm__bd">
 <div class="tm__ir"><div class="tm__in"><input placeholder="Имя или почта" aria-label="Кого пригласить"></div><button class="tm__go">Пригласить</button></div><div class="tm__nt"></div>
 <div class="tm__lk"><i>${LNK}</i><div><b>Ссылка для доступа готова</b><span>Получите ссылку и поделитесь файлом</span></div><button class="ghost">Получить ссылку</button></div>
 <div class="tm__ls"></div></div></div>`;
 const el=root.querySelector('.tm'),box=el.querySelector('.tm__in'),inp=box.querySelector('input'),go=el.querySelector('.tm__go'),nt=el.querySelector('.tm__nt'),ls=el.querySelector('.tm__ls'),lk=el.querySelector('.tm__lk .ghost');
 if(k==='ok')inp.value='Тим';
 const note=(t,c='')=>{nt.textContent=t;nt.className='tm__nt'+(c?' '+c:'')};
 if(k==='sent')note('Приглашение отправлено: Ричард Вин','ok');
 function drawChips(){box.querySelectorAll('.tm__ch').forEach(c=>c.remove());chips.forEach((n,i)=>{const b=!okMail(n);inp.insertAdjacentHTML('beforebegin',`<span class="tm__ch${b?' bad':''}" data-i="${i}"><i class="av" style="--a:var(${AC[(i+4)%6]})">${b?'!':ini(n)}</i><span>${n}</span><button aria-label="Убрать ${n}">${X}</button></span>`)});
  box.querySelectorAll('.tm__ch button').forEach(b=>b.onclick=e=>{e.stopPropagation();chips.splice(+b.parentElement.dataset.i,1);drawChips()});
  const bad=chips.find(n=>!okMail(n));go.disabled=!chips.length||!!bad;if(bad)note(`Проверьте адрес: ${bad}`,'bad');else if(nt.classList.contains('bad'))note('')}
 function drawList(){ls.innerHTML=mem.length?mem.map(([n,m,s,a],i)=>{const[c,t]=SS[s];return `<div class="tm__m${s==='inv'&&k!=='sent'?' new':''}" data-i="${i}"><i class="av" style="--a:var(${a})">${ini(n)}</i><div><b>${n}</b><span>${m}</span></div><span class="tm__st" style="--c:var(${c})" title="${t}">${s==='off'?ERR:''}<em>${t}</em><i></i></span><button class="tm__mo" aria-label="Действия: ${n}">${VMORE}</button></div>`}).join('')
   :`<div class="tm__em"><b>0 участников</b>Пригласите людей по имени или почте</div>`;
  ls.querySelectorAll('.tm__mo').forEach(b=>b.onclick=e=>{e.stopPropagation();menu(b,+b.closest('.tm__m').dataset.i)})}
 let pop=null;const close=()=>{if(pop){pop.remove();pop=null}};
 function menu(b,i){if(pop){close();return}pop=document.createElement('div');pop.className='pop';pop.innerHTML=`<button data-a="adm">Сделать админом</button><button data-a="re">Отправить ещё раз</button><button class="bad" data-a="rm">${TR}Убрать из команды</button>`;
  el.appendChild(pop);const r=b.getBoundingClientRect(),p=el.getBoundingClientRect();let top=r.bottom-p.top+4;if(top+140>p.height)top=r.top-p.top-140;pop.style.top=top+'px';pop.style.right=(p.right-r.right)+'px';
  pop.onclick=e=>{const a=e.target.closest('button');if(!a)return;close();if(a.dataset.a==='rm'){const row=ls.querySelector(`.tm__m[data-i="${i}"]`);row.classList.add('out');setTimeout(()=>{mem.splice(i,1);drawList()},250)}else note(a.dataset.a==='adm'?`${mem[i][0]} теперь админ`:`Приглашение отправлено ещё раз: ${mem[i][0]}`,'ok')}}
 document.addEventListener('pointerdown',e=>{if(pop&&!pop.contains(e.target)&&!e.target.closest('.tm__mo'))close()},true);
 const add=()=>{const v=inp.value.trim().replace(/,$/,'');if(!v)return;chips.push(v);inp.value='';drawChips()};
 inp.onkeydown=e=>{if(e.key==='Enter'||e.key===','){e.preventDefault();add()}else if(e.key==='Backspace'&&!inp.value&&chips.length){chips.pop();drawChips()}};
 inp.oninput=()=>{if(inp.value.trim()&&!chips.length)go.disabled=false};
 box.onclick=()=>inp.focus();
 go.onclick=()=>{add();if(!chips.length||chips.some(n=>!okMail(n)))return;const sent=chips.splice(0);sent.forEach((n,j)=>mem.unshift([n,n.includes('@')?n:n.split(' ')[0].toLowerCase()+'@company.ru','inv',AC[(j+4)%6]]));drawChips();drawList();ls.scrollTop=0;note(`Приглашение отправлено: ${sent.join(', ')}`,'ok')};
 lk.onclick=()=>{copy('https://studio.example/share/a1b2c3');lk.innerHTML=OK+'Скопировано';setTimeout(()=>{if(lk.isConnected)lk.textContent='Получить ссылку'},1800)};
 el.querySelector('.tm__hd .xbtn').onclick=()=>{chips=[];inp.value='';drawChips();note('')};
 drawChips();drawList();if(k==='ok')go.disabled=false});
});
})();
