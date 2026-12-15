// Настройки чтения: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-reader-settings="dark|sepia|big|shut">. Вручную: Studio['reader-settings'](элемент, 'состояние').
(() => {
const safe=f=>{try{f()}catch(e){console.error(e)}};
const seg=(id,_w,fn)=>{if(id!=='rds')return;const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-reader-settings',k);fn(el,k,set)};set(k)};window.Studio=window.Studio||{};window.Studio['reader-settings']=mount;document.querySelectorAll('[data-reader-settings]').forEach(el=>mount(el,el.getAttribute('data-reader-settings')||'dark'))};
/* общее для карточек 6–14 */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),RT=L('<path d="M9 6l6 6-6 6"/>'),PL=L('<path d="M12 5v14M5 12h14"/>'),X=L('<path d="M6 6l12 12M18 6L6 18"/>'),OKI=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>');
// переключатель состояний карточки; возвращает функцию, которая ставит состояние из кода
/* 14. настройки чтения */
safe(()=>{
const TH=[['light','Светлая','white','color-mix(in srgb,black 88%,white)'],['sepia','Сепия','color-mix(in srgb,var(--orange) 14%,white)','color-mix(in srgb,var(--orange) 32%,black)'],['gray','Серая','color-mix(in srgb,white 20%,black)','color-mix(in srgb,white 86%,black)'],['dark','Тёмная','black','color-mix(in srgb,white 66%,black)']];
const FS=[14,16,18,21],LH=[1.35,1.55,1.8],TA=['left','center','justify'],FF=[['Системный','Inter,system-ui,sans-serif'],['С засечками','Georgia,"Times New Roman",serif'],['Моноширинный','ui-monospace,Menlo,Consolas,monospace']];
const RP={dark:{th:'dark',z:1,f:0,b:false,sp:1,al:2,br:80,open:true},sepia:{th:'sepia',z:2,f:1,b:false,sp:2,al:0,br:90,open:true},big:{th:'light',z:3,f:0,b:true,sp:2,al:0,br:100,open:true},shut:{th:'dark',z:1,f:0,b:false,sp:1,al:2,br:80,open:false}};
const SUN=r=>L(`<circle cx="12" cy="12" r="${r}"/><path d="M12 2.5v2M12 19.5v2M2.5 12h2M19.5 12h2M5.3 5.3l1.4 1.4M17.3 17.3l1.4 1.4M5.3 18.7l1.4-1.4M17.3 6.7l1.4-1.4"/>`);
const SPI=[[9,12,15],[7,12,17],[5,12,19]].map(y=>L(y.map(v=>`<path d="M5 ${v}h14"/>`).join(''))),ALI=['M4 6h16M4 10h10M4 14h16M4 18h10','M4 6h16M7 10h10M4 14h16M7 18h10','M4 6h16M4 10h16M4 14h16M4 18h16'].map(d=>L(`<path d="${d}"/>`));
const TXT=`<small>Глава 3</small><p>Утро выдалось тихим. Над рекой ещё висел туман, и лодки у причала казались серыми тенями. Анна открыла окно, вдохнула холодный воздух и решила, что сегодня наконец допишет письмо, которое откладывала всю осень.</p><p>Она поставила чайник, достала из ящика старую ручку и села к столу. За стеной соседский мальчик разучивал гаммы, сбивался и начинал заново. В этом было что-то успокаивающее: всё идёт своим чередом, даже если пока не получается.</p><p>Первые строки дались легко. Потом Анна долго смотрела в окно, где туман понемногу поднимался над водой.</p>`;
seg('rds','rdw',(root,k)=>{const s={...RP[k]};
 root.innerHTML=`<div class="rdr"><div class="rdr__pg">${TXT}</div><button class="rdr__op" aria-label="Настройки чтения">Аа</button><div class="rdr__sh">
 <div class="rdr__hd"><span></span><b>Настройки</b><button class="rdr__dn">Готово</button></div>
 <div class="rdr__br">${SUN(3)}<input type="range" min="40" max="100" aria-label="Яркость">${SUN(4)}</div>
 <div class="rdr__r2"><div class="rdr__sz"><button data-z="-1" aria-label="Мельче">A</button><button data-z="1" aria-label="Крупнее">A</button></div><div class="rdr__th">${TH.map(t=>`<button data-t="${t[0]}" title="${t[1]}" aria-label="${t[1]}" style="--pb:${t[2]};--pf:${t[3]}">Аа</button>`).join('')}</div></div>
 <div class="rdr__gp"><button class="rdr__rw" data-font><span><i>Аа</i>Шрифт</span><em></em></button><div class="rdr__rw"><span><i>Ж</i>Жирный текст</span><button class="rdr__tg" role="switch" aria-label="Жирный текст"><i></i></button></div></div>
 <div class="rdr__r3"><div class="rdr__sg" data-g="sp" aria-label="Интервал">${SPI.map((x,i)=>`<button data-i="${i}" title="${['Плотно','Обычно','Свободно'][i]}">${x}</button>`).join('')}</div><div class="rdr__sg" data-g="al" aria-label="Выравнивание">${ALI.map((x,i)=>`<button data-i="${i}" title="${['По левому краю','По центру','По ширине'][i]}">${x}</button>`).join('')}</div></div></div></div>`;
 const rd=root.querySelector('.rdr'),q=c=>rd.querySelector(c),pg=q('.rdr__pg'),rng=q('input'),zb=[...rd.querySelectorAll('.rdr__sz button')],thb=[...rd.querySelectorAll('.rdr__th button')],tg=q('.rdr__tg');
 const draw=()=>{const t=TH.find(x=>x[0]===s.th);rd.style.setProperty('--pb',t[2]);rd.style.setProperty('--pf',t[3]);
  pg.style.setProperty('--fs',FS[s.z]+'px');pg.style.setProperty('--lh',LH[s.sp]);pg.style.setProperty('--ta',TA[s.al]);pg.style.setProperty('--ff',FF[s.f][1]);pg.style.setProperty('--fw',s.b?600:400);pg.style.setProperty('--br',s.br/100);
  rd.classList.toggle('shut',!s.open);rng.value=s.br;rng.style.setProperty('--v',((s.br-40)/60*100)+'%');
  zb[0].disabled=s.z===0;zb[1].disabled=s.z===FS.length-1;thb.forEach(b=>b.classList.toggle('on',b.dataset.t===s.th));
  q('[data-font] em').innerHTML=FF[s.f][0]+RT;tg.setAttribute('aria-checked',s.b);
  rd.querySelectorAll('.rdr__sg').forEach(g=>g.querySelectorAll('button').forEach((b,i)=>b.classList.toggle('on',i===s[g.dataset.g])))};
 rng.oninput=()=>{s.br=+rng.value;draw()};
 zb.forEach(b=>b.onclick=()=>{s.z=Math.max(0,Math.min(FS.length-1,s.z+ +b.dataset.z));draw()});
 thb.forEach(b=>b.onclick=()=>{s.th=b.dataset.t;draw()});
 q('[data-font]').onclick=()=>{s.f=(s.f+1)%FF.length;draw()};
 tg.onclick=()=>{s.b=!s.b;draw()};
 rd.querySelectorAll('.rdr__sg').forEach(g=>g.querySelectorAll('button').forEach((b,i)=>b.onclick=()=>{s[g.dataset.g]=i;draw()}));
 q('.rdr__dn').onclick=()=>{s.open=false;draw()};q('.rdr__op').onclick=()=>{s.open=true;draw()};
 draw()});
});
})();
