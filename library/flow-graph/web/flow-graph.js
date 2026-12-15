// Схема сценария: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-flow-graph="ok|fail|run|empty">. Вручную: Studio['flow-graph'](элемент, 'состояние').
(() => {
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const IC={
 cart:L('<path d="M3 4h2l2.2 10.2a1.5 1.5 0 0 0 1.5 1.2h8.6a1.5 1.5 0 0 0 1.5-1.1L20.5 8H6.2"/><circle cx="9.5" cy="19.5" r="1.3"/><circle cx="16.5" cy="19.5" r="1.3"/>'),
 card:L('<rect x="3" y="5.5" width="18" height="13" rx="2.5"/><path d="M3 10h18M7 15h3"/>'),
 split:L('<path d="M6 4v5a4 4 0 0 0 4 4h4a4 4 0 0 1 4 4v3M18 4v5a4 4 0 0 1-4 4"/><path d="M4 6l2-2 2 2M16 6l2-2 2 2"/>'),
 check:L('<rect x="3" y="5.5" width="18" height="13" rx="2.5"/><path d="M8.5 12.3l2.3 2.3 4.7-4.8"/>'),
 wallet:L('<path d="M4 7.5A2.5 2.5 0 0 1 6.5 5H18v3"/><rect x="4" y="8" width="16" height="11" rx="2.5"/><path d="M16 13.5h.01"/>'),
 left:L('<path d="M15 6l-6 6 6 6"/>'),right:L('<path d="M9 6l6 6-6 6"/>')};
const NW=168,NH=62,COL=200,ROW=92,PAD=28;
// узлы: колонка, ряд, тип, название, значок, цвет
const N={
 start:{c:0,r:1,t:'Запуск',n:'Новый заказ',i:IC.cart,k:'--blue',d:'Покупатель нажал «Оплатить»'},
 card:{c:1,r:1,t:'Условие',n:'2 условия',i:IC.card,k:'--cyan',d:'Проверяет валюту и страну карты'},
 ab:{c:2,r:2,t:'A/B тест',n:'50 / 50',i:IC.split,k:'--plan',d:'Делит платежи поровну между шлюзами'},
 ga:{c:3,r:0,t:'Шлюз А',n:'Авторизация',i:'<b>А</b>',k:'--indigo',d:'Платежи в долларах'},
 gb:{c:3,r:1,t:'Шлюз Б',n:'Авторизация',i:'<b>Б</b>',k:'--ok',d:'Половина платежей из Великобритании'},
 gc:{c:3,r:3,t:'Шлюз В',n:'Авторизация',i:'<b>В</b>',k:'--ink',d:'Вторая половина платежей'},
 pay:{c:4,r:2,t:'Проверка',n:'2 условия',i:IC.check,k:'--teal',d:'Смотрит, одобрен ли платёж'},
 gd:{c:5,r:1,t:'Шлюз Г',n:'Повтор',i:'<b>Г</b>',k:'--pink',d:'Запасной: повтор, если шлюз отказал'},
 cap:{c:5,r:3,t:'Действие',n:'Списание',i:IC.wallet,k:'--orange',d:'Деньги списываются с карты'}};
const X=k=>PAD+N[k].c*COL,Y=k=>PAD+N[k].r*ROW;
// связи: откуда, куда, подпись, доля пути до поворота
const E=[
 ['start','card'],['card','ga','Валюта = USD',.5],['card','ab','Страна = GBR'],['ab','gb','50%'],['ab','gc','50%'],
 ['ga','pay'],['gb','pay'],['gc','pay'],['pay','gd','Статус = Отказ'],['pay','cap','Статус = Одобрено'],['gd','cap',null,0,'v']];
const PATH={ok:['start','card','ab','gc','pay','cap'],fail:['start','card','ab','gc','pay','gd','cap']};
const W=PAD*2+5*COL+NW,H=PAD*2+3*ROW+NH;
function geo(e){const [a,b,lb,f=.5,v]=e;
 if(v){const x=X(a)+NW/2,y1=Y(a)+NH,y2=Y(b);return{d:`M${x} ${y1}V${y2}`,p:[[x,y1],[x,y2]],l:[x,(y1+y2)/2]}}
 const x1=X(a)+NW,y1=Y(a)+NH/2,x2=X(b),y2=Y(b)+NH/2,mx=x1+(x2-x1)*f;
 if(Math.abs(y1-y2)<1)return{d:`M${x1} ${y1}H${x2}`,p:[[x1,y1],[x2,y2]],l:[(x1+x2)/2,y1]};
 const s=y2>y1?1:-1,r=Math.min(10,Math.abs(y2-y1)/2,mx-x1,x2-mx);
 return{d:`M${x1} ${y1}H${mx-r}Q${mx} ${y1} ${mx} ${y1+s*r}V${y2-s*r}Q${mx} ${y2} ${mx+r} ${y2}H${x2}`,p:[[x1,y1],[x2,y2]],l:[mx,(y1+y2)/2]}}
function flow(root,mode){
 clearInterval(root._t);root._ro&&root._ro.disconnect();
 if(mode==='empty'){root.innerHTML=`<div class="fg__vp" style="height:${H*.75}px;max-height:340px"><button class="fg__add">+ Блок</button><div class="fg__em"><b>0 блоков</b>Добавьте первый блок — с него начнётся сценарий</div></div><div class="fg__bt"><i style="--s:var(--mut)"></i>Сценарий пустой</div>`;return}
 root.innerHTML=`<div class="fg__vp"><div class="fg__sc"><div class="fg__sz"><div class="fg__cv" style="width:${W}px;height:${H}px"><svg class="fg__ed" viewBox="0 0 ${W} ${H}" width="${W}" height="${H}"></svg></div></div></div>
  <i class="fg__fd l"></i><i class="fg__fd r"></i><button class="fg__ar l" aria-label="Влево">${IC.left}</button><button class="fg__ar r" aria-label="Вправо">${IC.right}</button></div><div class="fg__bt"></div>`;
 const vp=root.querySelector('.fg__vp'),sc=root.querySelector('.fg__sc'),sz=root.querySelector('.fg__sz'),cv=root.querySelector('.fg__cv'),svg=root.querySelector('svg'),bt=root.querySelector('.fg__bt');
 const G=E.map(geo);
 svg.innerHTML=G.map((g,i)=>`<path data-e="${i}" d="${g.d}"/>`).join('')+G.map((g,i)=>g.p.map(([x,y])=>`<circle data-e="${i}" cx="${x}" cy="${y}" r="3.6"/>`).join('')).join('');
 cv.insertAdjacentHTML('beforeend',E.map((e,i)=>e[2]?`<span class="fg__lb" data-e="${i}" style="left:${G[i].l[0]}px;top:${G[i].l[1]}px">${e[2]}</span>`:'').join('')+
  Object.entries(N).map(([k,n])=>`<button class="fg__n" data-n="${k}" style="left:${X(k)}px;top:${Y(k)}px;width:${NW}px;height:${NH}px;--c:var(${n.k})" title="${n.t}: ${n.d}"><span class="fg__ic">${n.i}</span><span class="fg__tx"><small>${n.t}</small><span>${n.n}</span></span>${mode==='fail'&&k==='gc'?'<i class="fg__dt" title="Отказ: недостаточно средств"></i>':''}</button>`).join(''));
 let sel=null;
 // какие блоки и связи на пути
 const paint=(nodes,cur)=>{const on=new Set();for(let i=0;i+1<nodes.length;i++){const j=E.findIndex(e=>e[0]===nodes[i]&&e[1]===nodes[i+1]);if(j>=0)on.add(j)}
  root.querySelectorAll('[data-e]').forEach(el=>el.classList.toggle('on',on.has(+el.dataset.e)));
  // зелёные линии рисуются поверх серых
  [...svg.querySelectorAll('path.on')].forEach(p=>svg.insertBefore(p,svg.querySelector('circle')));
  root.querySelectorAll('.fg__n').forEach(b=>{b.classList.toggle('on',nodes.includes(b.dataset.n));b.classList.toggle('run',b.dataset.n===cur);b.classList.toggle('sel',b.dataset.n===sel)})};
 const say=(s,html)=>bt.innerHTML=`<i style="--s:var(${s})"></i><span>${html}</span>`;
 const base=()=>{if(sel){const n=N[sel];return say(n.k==='--ink'?'--mut':n.k,`<b>${n.t}</b> · ${n.d}`)}
  if(mode==='ok')say('--ok','<b>Оплата прошла</b> · Шлюз В одобрил, деньги списаны · 1,2 с');
  if(mode==='fail')say('--bad','<b>Шлюз В отказал</b> · платёж прошёл через запасной шлюз · 2,8 с')};
 if(mode==='run'){const P=PATH.ok;let k=0;const tick=()=>{if(!root.isConnected)return clearInterval(root._t);const c=Math.min(k,P.length-1);paint(P.slice(0,c+1),k<P.length?P[c]:null);
   if(!sel)say(k<P.length?'--run':'--ok',k<P.length?`<b>Идёт · шаг ${c+1} из ${P.length}</b> · ${N[P[c]].t}`:'<b>Готово</b> · все шаги пройдены');k=k>=P.length+1?0:k+1};
  tick();root._t=setInterval(tick,700)}
 else{paint(PATH[mode]);base()}
 root.querySelectorAll('.fg__n').forEach(b=>b.addEventListener('click',()=>{if(sc._moved)return;sel=sel===b.dataset.n?null:b.dataset.n;root.querySelectorAll('.fg__n').forEach(x=>x.classList.toggle('sel',x.dataset.n===sel));if(mode!=='run'||sel)base()}));
 // вписать по ширине; меньше 62 % не уменьшаем — тогда листается
 const fit=()=>{const aw=sc.clientWidth;const s=Math.max(.62,Math.min(1,aw/W));cv.style.transform=`scale(${s})`;sz.style.width=W*s+'px';sz.style.height=H*s+'px';
  if(W*s<aw){sz.style.marginLeft=(aw-W*s)/2+'px'}else sz.style.marginLeft='0';edges()};
 const edges=()=>{const l=sc.scrollLeft>2,r=sc.scrollLeft+sc.clientWidth<sc.scrollWidth-2;vp.querySelector('.fg__fd.l').classList.toggle('v',l);vp.querySelector('.fg__fd.r').classList.toggle('v',r);vp.querySelector('.fg__ar.l').classList.toggle('v',l);vp.querySelector('.fg__ar.r').classList.toggle('v',r)};
 sc.addEventListener('scroll',edges);
 vp.querySelector('.fg__ar.l').onclick=()=>sc.scrollBy({left:-sc.clientWidth*.7,behavior:'smooth'});
 vp.querySelector('.fg__ar.r').onclick=()=>sc.scrollBy({left:sc.clientWidth*.7,behavior:'smooth'});
 // перетаскивание мышью
 let dx=null;sc.addEventListener('pointerdown',e=>{if(e.pointerType!=='mouse')return;dx={x:e.clientX,s:sc.scrollLeft};sc._moved=false});
 addEventListener('pointermove',e=>{if(!dx)return;const m=e.clientX-dx.x;if(Math.abs(m)>4){sc._moved=true;sc.classList.add('drag')}sc.scrollLeft=dx.s-m});
 addEventListener('pointerup',()=>{dx=null;sc.classList.remove('drag');setTimeout(()=>sc._moved=false)});
 root._ro=new ResizeObserver(fit);root._ro.observe(sc);fit();
}
const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-flow-graph',k);el.classList.add('fg');flow(el,k)};set(k)};
window.Studio=window.Studio||{};window.Studio['flow-graph']=mount;
document.querySelectorAll('[data-flow-graph]').forEach(el=>mount(el,el.getAttribute('data-flow-graph')||'ok'));
})();
