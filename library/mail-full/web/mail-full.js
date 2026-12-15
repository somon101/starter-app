// Почта заполнена: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-mail-full="full|near|clean|done">. Вручную: Studio['mail-full'](элемент, 'состояние').
(() => {
const safe=f=>{try{f()}catch(e){console.error(e)}};
const seg=(id,_w,fn)=>{if(id!=='mfs')return;const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-mail-full',k);fn(el,k,set)};set(k)};window.Studio=window.Studio||{};window.Studio['mail-full']=mount;document.querySelectorAll('[data-mail-full]').forEach(el=>mount(el,el.getAttribute('data-mail-full')||'full'))};
/* общее для карточек 15–25 */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),RT=L('<path d="M9 6l6 6-6 6"/>'),LF=L('<path d="M15 6l-6 6 6 6"/>'),UD=L('<path d="M8 9l4-4 4 4M8 15l4 4 4-4"/>'),PL=L('<path d="M12 5v14M5 12h14"/>'),X=L('<path d="M6 6l12 12M18 6L6 18"/>'),OK=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>'),
 SR=L('<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>'),TR=L('<path d="M4 7h16M9 7V5h6v2M6.5 7l1 13h9l1-13M10 11v5M14 11v5"/>'),CP=L('<rect x="8" y="8" width="12" height="12" rx="2"/><path d="M16 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v10a1 1 0 0 0 1 1h3"/>'),
 MORE=L('<path d="M5 12h.01M12 12h.01M19 12h.01" stroke-width="3"/>'),VMORE=L('<path d="M12 5h.01M12 12h.01M12 19h.01" stroke-width="3"/>'),ED=L('<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>');
const pl=(n,f)=>f[(n%10==1&&n%100!=11)?0:(n%10>=2&&n%10<=4&&(n%100<10||n%100>=20))?1:2];
const ini=n=>n.split(' ').map(w=>w[0]).join('').slice(0,2);
const copy=t=>{try{navigator.clipboard&&navigator.clipboard.writeText(t).catch(()=>{})}catch(e){}};
/* 22. почта заполнена */
safe(()=>{
const UPM=L('<path d="M20 12V6a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v12a1 1 0 0 0 1 1h8"/><path d="M4 6.5l8 6 8-6M18 21v-6M15.5 17.5L18 15l2.5 2.5"/>'),BRM=L('<path d="M14.5 3.5l-4 7M7 11l6.5 3.5-1.5 6.5c-3-.5-6-2.6-7.6-5.4z"/><path d="M9 16.5l-1.5 2.5M12 17l-.5 2.5"/>'),INB=L('<path d="M4 13h4l1.5 2.5h5L16 13h4M5 13l2-7h10l2 7v5H5z"/>');
const MF={full:['--mut','!!!','Почта заполнена','Ящик переполнен, новые письма не приходят. Удалите лишнее или увеличьте место.'],near:['--orange','!','Почта почти заполнена','Занято 92 % места. Скоро новые письма перестанут приходить.'],clean:['--blue','','Освобождаем место…','Удаляем старые вложения и корзину. Письма не трогаем.'],done:['--ok','ok','Место освобождено','Удалили 1,2 ГБ старых вложений. Свободно 38 % места.']};
seg('mfs','mfw',(root,k,set)=>{const[b,bb,t,p]=MF[k];
 root.innerHTML=`<div class="mf ${k}" style="--b:var(${b})"><div class="mf__il"><svg viewBox="0 0 150 118"><path class="e1" d="M20 52L75 14l55 38v52a8 8 0 0 1-8 8H28a8 8 0 0 1-8-8z"/><g class="mf__lt"><rect class="e3" x="36" y="26" width="78" height="62" rx="5"/><rect class="e1" x="46" y="38" width="44" height="5" rx="2.5"/><rect class="e1" x="46" y="49" width="58" height="5" rx="2.5"/><rect class="e1" x="46" y="60" width="34" height="5" rx="2.5"/></g><path class="e2" d="M20 56l55 34 55-34v48a8 8 0 0 1-8 8H28a8 8 0 0 1-8-8z"/><path class="eo" d="M20 52L75 14l55 38v52a8 8 0 0 1-8 8H28a8 8 0 0 1-8-8z"/><path class="eo" d="M22 108l40-30M128 108L88 78"/></svg>
 <span class="mf__bb">${bb==='ok'?OK:bb===''?'<span class="spin"></span>':bb}</span></div><b class="t">${t}</b><p>${p}</p><div class="mf__pb"><i></i></div>
 <div class="mf__bt">${k==='done'?`<button class="cl" data-a="back">${INB}К письмам</button>`:`<button class="up">${UPM}Увеличить место</button><button class="cl" data-a="clean"${k==='clean'?' disabled':''}>${BRM}Освободить место</button>`}</div></div>`;
 const el=root.querySelector('.mf'),pb=el.querySelector('.mf__pb i');
 if(k==='near')pb.style.setProperty('--p','92%');
 if(k==='clean'){let v=0;const tick=()=>{if(!el.isConnected)return;v=Math.min(100,v+7);pb.style.setProperty('--p',v+'%');if(v<100)setTimeout(tick,180);else setTimeout(()=>el.isConnected&&set('done'),400)};setTimeout(tick,200)}
 el.querySelectorAll('[data-a]').forEach(b=>b.onclick=()=>set(b.dataset.a==='clean'?'clean':'full'));
 const up=el.querySelector('.up');if(up)up.onclick=()=>{up.innerHTML=OK+'Тариф выбран';up.disabled=true}});
});
})();
