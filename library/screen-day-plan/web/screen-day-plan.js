// Экран «План дня»: <div data-dayplan></div>. День недели, неделя полосой (листается, привязка к понедельникам),
// дела со значками: нажатие — готово (уезжает вниз), удержание или «…» — правка; «+» — новое дело, дата сверху — календарь.
// Звуки из «Звуков»: щелчок при листании и выборе. Нужны icons.js (набор «План дня») и sounds.js, button.css, field.css.
(() => {
const ic = (n, s) => (window.sIcon ? sIcon(n, s || 20, false) : '');
const snd = (k) => { if (window.sSound) sSound(k); };
const out=(...e)=>{e.forEach(x=>{x.classList.add('out');setTimeout(()=>x.remove(),260)})};
const tk=()=>{const n=performance.now();if(n-(tk.t||0)>55){tk.t=n;snd('tick')}};
const ICOL=n=>{const m=((window.SIconsColor||{})[n]||'').match(/var\(--(\w+)\)/);return m?m[1]:'ok'};
const HS=['—'].concat([...Array(24)].map((_,i)=>String(i).padStart(2,'0'))),MN=[...Array(60)].map((_,i)=>String(i).padStart(2,'0')),TODAY='2024-12-09',MSS=['янв','фев','мар','апр','мая','июн','июл','авг','сен','окт','ноя','дек'];
const PLN=['box','asterisk','sun','moon','event','habit'],nm=n=>PLN.includes(n)?'plan-'+n:n;
const WDU=['ПН','ВТ','СР','ЧТ','ПТ','СБ','ВС'],WDS=['Пн','Вт','Ср','Чт','Пт','Сб','Вс'];
const UT=(y,m,d)=>new Date(Date.UTC(y,m,d)),iso=d=>d.toISOString().slice(0,10),wdOf=d=>(d.getUTCDay()+10)%7;
const fmtD=d=>new Intl.DateTimeFormat('ru',{day:'numeric',month:'long',timeZone:'UTC'}).format(d);
const fmtM=d=>{const m=new Intl.DateTimeFormat('ru',{month:'long',timeZone:'UTC'}).format(d);return m[0].toUpperCase()+m.slice(1)+' '+d.getUTCFullYear()};
const FRI=[['asterisk','red','20-летие Дарьи',''],['sun','sun','Подъём','09:00'],['event','','Дизайн-ревью','10:00'],['event','','Стрижка с Винсентом','13:00'],['box','','Сварить пасту',''],['habit','soft','Отжимания ×100','',1],['moon','moon','Отбой','21:00']];
const LSTD={};Object.entries(LSTX()).forEach(([k,v])=>LSTD[iso(UT(2024,11,5+ +k))]=v);
function LSTX(){return {4:FRI,0:[['sun','sun','Подъём','08:30'],['event','','Планёрка','11:00'],['box','','Написать отчёт','']],1:[['box','','Сходить в магазин','']],2:[],3:[['event','','Звонок с мамой','19:00'],['moon','moon','Отбой','22:00']],5:[['laptop','','Разобрать почту',''],['sun','sun','Подъём','07:30'],['cup','','Кофе с Анной','08:15'],['cart','','Купить продукты','10:00'],['car','','Заехать на мойку','11:30'],['briefcase','','Закончить отчёт','13:00'],['call','','Позвонить маме','15:00'],['graduation','','Урок английского','16:30'],['gift','','Подарок для Дарьи','17:45'],['ball','','Футбол','19:00'],['wallet','','Оплатить счета','20:00'],['moon','moon','Отбой','22:30']],6:[['box','','Уборка','']]}}
function plan(ph){
 const s={date:UT(2024,11,9),w0:new Date(UT(2024,11,9).getTime()-(wdOf(UT(2024,11,9))+196)*864e5),list:JSON.parse(JSON.stringify(LSTD)),off:0,n:0};
 const cl=()=>s.list[iso(s.date)]||(s.list[iso(s.date)]=[]),L=cl;
 let uid=0;const draw=(anim)=>{const prev={};ph.querySelectorAll('.dpl__r').forEach(r=>prev[r.dataset.id]=r.getBoundingClientRect().top);const o=ph.querySelector('.dpl__sc'),st=o?o.scrollTop:0;const LL=cl(),D=s.date,wd=wdOf(D),mark={asterisk:'dpl__ic--red',sun:'dpl__ic--sun',moon:'dpl__ic--moon'};
  const W0=s.w0,week=[...Array(399)].map((_,i)=>new Date(W0.getTime()+i*864e5)),ow=ph.querySelector('.dpl__wk'),owx=ow?ow.scrollLeft:null;
  ph.innerHTML=`<div class="dpl"><div class="dpl__sc"><div class="dpl__top"><div class="dpl__hd"><div class="dpl__d">${WDS[wd]}<i></i></div>${iso(D)!==TODAY?'<button class="dpl__td" data-a="today">Сегодня</button>':''}<button class="dpl__cv" data-a="cal" aria-label="Открыть календарь"><div class="dpl__dt">${fmtD(D)}<br>${D.getUTCFullYear()}</div>${ic('chevron-down',16)}</button></div>
   <div class="dpl__wk">${week.map((d,i)=>`<button class="dpl__w${iso(d)===TODAY?' td':''}${i%7===0?' mon':''}${iso(d)===iso(D)?' on':''}" data-d="${iso(d)}" aria-label="${fmtD(d)}"><b>${d.getUTCDate()}</b><small>${WDU[i%7]}</small></button>`).join('')}</div>
   <div class="dpl__hr"></div></div>
   <div class="dpl__ls">${LL.length?LL.map((x,i)=>`<div role="button" tabindex="0" class="dpl__r${x[4]?' dn':''}" data-i="${i}" data-id="${x[5]||(x[5]=++uid)}" style="animation-delay:${anim?i*40:0}ms${anim?'':';animation:none'}"><span class="dpl__ic ${x[4]===2?'dpl__ic--ok':x[4]?'dpl__ic--soft':mark[x[0]]||''}">${x[4]===2?ic('check',14):ic(nm(x[4]?'habit':x[0]),x[0]==='asterisk'||x[0]==='sun'||x[0]==='moon'?20:22)}</span><span class="t">${x[2]}</span>${x[3]?`<span class="tm">${x[3]}</span>`:''}<button class="dpl__mo" data-mo aria-label="Изменить">${ic('more',18)}</button></div>`).join(''):`<div class="dpl__e"><b>0</b><strong>Дел нет</strong><span>Нажмите «+», чтобы добавить</span></div>`}</div></div>
   <div class="dpl__bar"><button class="dpl__bt dpl__bt--p" aria-label="Добавить" title="Добавить" data-a="add">${ic('plan-plus',24)}</button></div></div>`;
  const n=ph.querySelector('.dpl__sc'),tp=n.querySelector('.dpl__top'),H=()=>tp.offsetHeight;let last=st,sn=0;
  const ap=v=>{tp.style.transform=`translateY(${-v}px)`;tp.style.opacity=Math.max(0,1-v/H()*.85)};
  n.scrollTop=st;ap(s.off);
  if(!anim)n.querySelectorAll('.dpl__r').forEach(r=>{const o=prev[r.dataset.id];if(o===undefined)return;const dy=o-r.getBoundingClientRect().top;if(Math.abs(dy)<1)return;r.style.transition='none';r.style.transform=`translateY(${dy}px)`;requestAnimationFrame(()=>requestAnimationFrame(()=>{r.style.transition='transform .5s cubic-bezier(.22,.8,.3,1)';r.style.transform=''}))});
  {const wk=n.querySelector('.dpl__wk'),sel=wk.querySelector('.on'),cw=wk.scrollWidth/399,tgt=Math.floor(Math.round(sel.offsetLeft/cw)/7)*7*cw;
   if(owx!==null&&!s.align)wk.scrollLeft=owx;else if(owx!==null){wk.scrollLeft=owx;wk.scrollTo({left:tgt,behavior:'smooth'})}else wk.scrollLeft=tgt;s.align=false}
  const q0=performance.now()+250;let ls=Math.floor(st/51),lw=-1;{const wk=n.querySelector('.dpl__wk'),cw=wk.scrollWidth/399;lw=Math.round(wk.scrollLeft/cw);wk.onscroll=()=>{const i=Math.round(wk.scrollLeft/cw);if(i!==lw){lw=i;if(performance.now()>q0)tk()}}}
  n.onscroll=()=>{const y=n.scrollTop,sp=Math.floor(y/51);if(sp!==ls){ls=sp;if(performance.now()>q0)tk()}s.off=y<=0?0:Math.min(H(),Math.max(0,s.off+y-last));last=y;tp.style.transition='none';ap(s.off);clearTimeout(sn);
   sn=setTimeout(()=>{const g=y<=0||s.off<H()*.5?0:H();tp.style.transition='transform .45s cubic-bezier(.22,.8,.3,1),opacity .45s ease';s.off=g;ap(g)},120)}};
 ph.onclick=e=>{const d=e.target.closest('[data-d]');if(d){s.date=new Date(d.dataset.d);snd('tick');draw(true);return}
  const r=e.target.closest('[data-i]');if(r){if(s.skip){s.skip=false;return}const x=cl()[+r.dataset.i];if(e.target.closest('[data-mo]'))sheet(+r.dataset.i);else{x[4]=x[4]===2?0:2;(s.mv||(s.mv=new Set)).add(x);snd('tick');draw(false);clearTimeout(s.rt);s.rt=setTimeout(settle,300)}return}
  const b=e.target.closest('[data-a]');if(!b)return;
  if(b.dataset.a==='today'){s.date=UT(2024,11,9);s.align=true;s.off=0;snd('tick');draw(true)}else if(b.dataset.a==='add')sheet(-1);else if(b.dataset.a==='cal')cal();};
 let px=0,py=0,pt=0;
 ph.onpointerdown=e=>{const r=e.target.closest('[data-i]');if(!r||e.target.closest('[data-mo]'))return;px=e.clientX;py=e.clientY;clearTimeout(pt);
  pt=setTimeout(()=>{s.skip=true;sheet(+r.dataset.i)},450)};
 ph.onpointermove=e=>{if(Math.abs(e.clientX-px)>8||Math.abs(e.clientY-py)>8)clearTimeout(pt)};
 ph.onpointerup=()=>clearTimeout(pt);
 ph.onpointercancel=()=>clearTimeout(pt);
 const settle=()=>{const LL=cl(),mv=s.mv||new Set;s.mv=new Set;const un=LL.filter(y=>y[4]!==2&&!mv.has(y)),dn=LL.filter(y=>y[4]===2&&!mv.has(y));mv.forEach(y=>{if(!LL.includes(y))return;if(y[4]===2)dn.push(y);else put(un,y)});LL.splice(0,LL.length,...un,...dn);draw(false)};
 const put=(L,x)=>{const T=x[3];if(!T){let k=-1;L.forEach((y,j)=>{if(!y[3])k=j});L.splice(k+1,0,x)}else{let k=L.findIndex(y=>y[3]&&y[3]>T);if(k<0)k=L.length;L.splice(k,0,x)}};
 const sheet=(i)=>{const LL=L(),x=i>=0?LL[i]:null,host=ph.parentElement,ICS=['box','asterisk','sun','moon','event','habit','cart','cup','home','gift','car','call','briefcase','graduation','wallet','bell','star','laptop','flame','leaf','target','video','ball'],mk={asterisk:'dpl__ic--red',sun:'dpl__ic--sun',moon:'dpl__ic--moon'};let cur=x?x[0]:'box',tv=x?x[3]:'';snd('tick');
  const w=document.createElement('div');w.innerHTML=`<div class="dpl__bd"></div><form class="dpl__sh"><i></i><div class="dpl__sht"><h3>${x?'Дело':'Новое дело'}</h3><span class="dpl__chip">${iso(s.date)===TODAY?'Сегодня · ':WDS[wdOf(s.date)]+', '}${s.date.getUTCDate()} ${MSS[s.date.getUTCMonth()]}</span></div><div class="dpl__lb">Значок</div><div class="dpl__ip">${ICS.map(n=>`<button type="button" data-ic="${n}" class="${n===cur?'on':''}" aria-label="${n}"><span class="dpl__ic ${mk[n]||''}">${ic(nm(n),n==='box'||n==='event'||n==='habit'||!PLN.includes(n)?22:20)}</span></button>`).join('')}</div><label class="field"><span>Название</span><input name="t" readonly maxlength="60" autocomplete="off" placeholder="Например, купить хлеб" value="${x?x[2]:''}"></label><div class="field"><span>Время (можно пустым)</span><div class="dpl__tw"><div class="dpl__tp"><div class="dpl__tm" data-h>${HS.map(v=>`<button type="button" data-v="${v}">${v}</button>`).join('')}</div><i></i></div><div class="dpl__tp"><div class="dpl__tm" data-t>${[0,1,2,3,4,5].map(v=>`<button type="button" data-v="${v}">${v}</button>`).join('')}</div><i></i></div><div class="dpl__tp"><div class="dpl__tm" data-u>${[0,1,2,3,4,5,6,7,8,9].map(v=>`<button type="button" data-v="${v}">${v}</button>`).join('')}</div><i></i></div></div></div><button class="btn btn--primary" type="submit">${x?'Сохранить':'Добавить'}</button>${x?'<button class="btn btn--danger" type="button" data-del>Удалить</button>':''}</form>`;
  const bd=w.firstChild,fm=w.lastChild;host.append(bd,fm);const close=()=>out(bd,fm);bd.onclick=close;fm.t.onpointerdown=()=>{fm.t.readOnly=false};fm.querySelectorAll('[data-ic]').forEach(b=>b.onclick=()=>{cur=b.dataset.ic;fm.querySelectorAll('[data-ic]').forEach(y=>y.classList.toggle('on',y===b));snd('tick')});
  fm.onsubmit=e=>{e.preventDefault();const v=fm.t.value.trim();if(!v){fm.t.focus();return}const m=tv;
   if(x){const y=[cur,'',v,m,x[4]];if(m===x[3])LL[i]=y;else{LL.splice(i,1);put(LL,y)}}else put(LL,[cur,'',v,m]);
   close();snd('tick');draw(false)};
  const d=fm.querySelector('[data-del]');if(d)d.onclick=()=>{LL.splice(i,1);close();snd('tick');draw(false)};
  {const W=40,hs=fm.querySelector('[data-h]'),ts=fm.querySelector('[data-t]'),us=fm.querySelector('[data-u]'),hb=[...hs.children],tb=[...ts.children],ub=[...us.children];let hi=-1,ti=-1,ui=-1,q=performance.now()+400;
   const upd=()=>{tv=hi<=0?'':HS[hi]+':'+Math.max(ti,0)+Math.max(ui,0);ts.classList.toggle('off',hi<=0);us.classList.toggle('off',hi<=0)};
   const pick=(sc,bs,get,set)=>{const sel=i=>{i=Math.max(0,Math.min(bs.length-1,i));if(i===get())return;set(i);bs.forEach((b,j)=>b.classList.toggle('on',j===i));upd();if(performance.now()>q)tk()};
    sc.onscroll=()=>sel(Math.round(sc.scrollLeft/W));bs.forEach((b,j)=>b.onclick=()=>sc.scrollTo({left:j*W,behavior:'smooth'}));return sel};
   const sh=pick(hs,hb,()=>hi,v=>hi=v),st=pick(ts,tb,()=>ti,v=>ti=v),su=pick(us,ub,()=>ui,v=>ui=v);
   const T=x?x[3]:'',h0=T?+T.slice(0,2)+1:0,t0=T?+T[3]:0,u0=T?+T[4]:0;
   requestAnimationFrame(()=>{hs.scrollLeft=h0*W;ts.scrollLeft=t0*W;us.scrollLeft=u0*W;sh(h0);st(t0);su(u0)})}
  {const on=fm.querySelector('.dpl__ip .on');if(on&&on.offsetLeft>240)fm.querySelector('.dpl__ip').scrollLeft=on.offsetLeft-120}};
 const MS=['Янв','Фев','Мар','Апр','Май','Июн','Июл','Авг','Сен','Окт','Ноя','Дек'];
 const cal=()=>{const host=ph.parentElement,old=host.querySelector('.dplc');if(old){out(old);snd('tick');return}snd('tick');
  const e0=s.w0,e1=new Date(s.w0.getTime()+398*864e5),ms=[];for(let y=e0.getUTCFullYear(),m=e0.getUTCMonth();y*12+m<=e1.getUTCFullYear()*12+e1.getUTCMonth();m++){if(m>11){m=0;y++}ms.push([y,m])}
  const pad=n=>String(n).padStart(2,'0'),cur=s.date.getUTCFullYear()*12+s.date.getUTCMonth();
  const page=([y,m])=>{const n=new Date(Date.UTC(y,m+1,0)).getUTCDate(),o=(wdOf(UT(y,m,1))+1)%7;let cnt=0;
   const cells=[...Array(o)].map(()=>'<div class="dpls__d v"></div>').concat([...Array(n)].map((_,i)=>{const k=iso(UT(y,m,i+1)),l=s.list[k]||[];cnt+=l.length;const f=l[0],on=k===iso(s.date);
    return `<button class="dpls__d${l.length?' has':''}${on?' on':''}${k===TODAY?' td':''}" data-k="${k}" aria-label="${i+1}">${f?`${sIcon(nm(f[0]),20,true)}<u style="background:var(--${ICOL(nm(f[0]))})"></u>`:''}<b>${pad(i+1)}</b></button>`}));
   while(cells.length%7)cells.push('<div class="dpls__d v"></div>');
   return `<section class="dplc__p"><div class="dpls__hd"><div class="dpls__m">${MS[m]}<span>${y}</span></div><button class="dpl__td" data-today>Сегодня</button><div class="dpls__s"><small>Дел за месяц</small><b>${cnt}</b></div></div><div class="dpls__g">${['ВС','ПН','ВТ','СР','ЧТ','ПТ','СБ'].map(x=>`<small>${x}</small>`).join('')}${cells.join('')}</div></section>`};
  const w=document.createElement('div');w.className='dplc';w.innerHTML=`<button class="dpl__bt dpl__bt--c dplc__x" data-x aria-label="Закрыть">${ic('close',16)}</button><div class="dplc__s">${ms.map(page).join('')}</div>`;host.append(w);
  const sc=w.querySelector('.dplc__s'),pw=sc.clientWidth;sc.scrollLeft=pw*ms.findIndex(([y,m])=>y*12+m===cur);let li=Math.round(sc.scrollLeft/pw),q=performance.now()+200;
  sc.onscroll=()=>{const i=Math.round(sc.scrollLeft/pw);if(i!==li){li=i;if(performance.now()>q)tk()}};
  w.querySelector('[data-x]').onclick=()=>{out(w);snd('tick')};sc.onclick=e=>{if(e.target.closest('[data-today]')){s.date=UT(2024,11,9);s.align=true;out(w);snd('tick');s.off=0;draw(true);return}const b=e.target.closest('[data-k]');if(!b)return;s.date=new Date(b.dataset.k);s.align=true;out(w);snd('tick');s.off=0;draw(true)}};
 draw(true);}

const go = () => document.querySelectorAll('[data-dayplan]').forEach((x) => { if (!x.dataset.on) { x.dataset.on = 1; x.style.height = '100vh'; x.style.position = 'relative'; x.style.overflow = 'hidden'; const h = document.createElement('div'); h.style.cssText = 'height:100%'; x.append(h); plan(h); } });
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', go); else go();
})();
