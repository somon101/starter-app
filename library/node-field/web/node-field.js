// Поле узлов: <div data-nodefield></div>. «+ Блок»: название пишете сами, внутри «Просто блок» или «Код».
// Блок с кодом по нажатию открывает плавающее окно-терминал (правка, запуск: input — что пришло по связям, log() — вывод).
// Связь тянется от порта к порту, нажатие на линию убирает её; дважды нажать на блок — переименовать или удалить.
// Нужны icons.js и sounds.js, стили button.css и field.css.
(() => {
let seq=0;
function nodeField(root){const pid='ncdots'+(++seq);
const snd=k=>{if(window.sSound)sSound(k)};
const W=600,H=440,CW=204;
const Z0={actor:5,tool:2,knowledge:3,memory:4};
const T0=[
 {id:'actor',x:356,y:32,t:'Исполнитель',ic:'user',rows:[['knowledge','Знания',''],['memory','Память','actions|Действия'],['tools','Инструменты','messages|Сообщения']]},
 {id:'tool',x:256,y:110,t:'Инструмент',ic:'wrench',rows:[['in','Вход','output|Выход']]},
 {id:'knowledge',x:20,y:187,t:'Знания',ic:'book-open',rows:[['in','Вход','output|Выход']]},
 {id:'memory',x:336,y:283,t:'Память',ic:'brain',rows:[['in','Вход','output|Выход']]}];
const L0=[['knowledge.output','actor.tools']];
let N,L,z=10,cnt=0;
root.innerHTML=`<div class="nc"><svg class="nc__bg" aria-hidden="true"><defs><pattern id="${pid}" width="32.5" height="32.5" patternUnits="userSpaceOnUse" x="-1" y="-3.5"><circle cx="2.5" cy="2.5" r="1.1" fill="currentColor"/></pattern></defs><rect width="100%" height="100%" fill="url(#${pid})"/></svg><div class="nc__sc"><div class="nc__st"></div></div><button class="nc__add" type="button">${sIcon('plus',16)}Блок</button></div>`;
const nc=root.querySelector('.nc'),sc=root.querySelector('.nc__sc'),st=root.querySelector('.nc__st');
const E=s=>{const d=document.createElement('div');d.innerHTML=s;return d.firstElementChild};
const esc=t=>String(t).replace(/&/g,'&amp;').replace(/</g,'&lt;');
const first=c=>(c.split('\n').find(l=>l.trim()&&!l.trim().startsWith('//'))||c.split('\n')[0]||'').trim();
function nodeEl(n){const el=E(`<div class="nd" data-n="${n.id}" style="left:${n.x}px;top:${n.y}px;z-index:${n.z}"><div class="nd__h"><b>${esc(n.t)}</b><i>${sIcon(n.ic,16)}</i></div><div class="nd__b">${n.rows.map(r=>`<div class="nd__p nd__p--in" ${r[0]?`data-n="${n.id}" data-p="${r[0]}" data-k="in"`:'style="pointer-events:none"'}>${r[1]}</div>${r[2]?`<div class="nd__p nd__p--out" data-n="${n.id}" data-p="${r[2].split('|')[0]}" data-k="out">${r[2].split('|')[1]}</div>`:'<div></div>'}`).join('')}${n.code!=null?`<div class="nd__pv" title="Открыть код">${esc(first(n.code))||'// пусто'}</div>`:''}</div></div>`);
 n.el=el;st.append(el)}
function build(){N=JSON.parse(JSON.stringify(T0));N.forEach(n=>n.z=Z0[n.id]);L=JSON.parse(JSON.stringify(L0));cnt=0;st.innerHTML='';N.forEach(nodeEl);st.append(E(`<svg class="nc__ln"></svg>`));draw()}
const port=(ref,k)=>{const [n,p]=ref.split('.');return st.querySelector(`.nd__p[data-n="${n}"][data-p="${p}"][data-k="${k}"]`)};
const sx=()=>st.getBoundingClientRect().width/W;
const anchor=(el,k)=>{const s=sx(),a=st.getBoundingClientRect(),r=el.getBoundingClientRect(),nd=el.closest('.nd').getBoundingClientRect();return [((k==='out'?nd.right:nd.left)-a.left)/s,((r.top+r.bottom)/2-a.top)/s]};
function path(a,b){const R=14;let pts;
 if(b[0]-a[0]>=48){const m=(a[0]+b[0])/2;pts=[a,[m,a[1]],[m,b[1]],b]}
 else{const ym=Math.abs(a[1]-b[1])<30?Math.max(a[1],b[1])+40:(a[1]+b[1])/2;pts=[a,[a[0]+24,a[1]],[a[0]+24,ym],[b[0]-24,ym],[b[0]-24,b[1]],b]}
 let d=`M${pts[0][0]},${pts[0][1]}`;
 for(let i=1;i<pts.length-1;i++){const p=pts[i-1],c=pts[i],n=pts[i+1];const l1=Math.hypot(c[0]-p[0],c[1]-p[1]),l2=Math.hypot(n[0]-c[0],n[1]-c[1]),r=Math.min(R,l1/2,l2/2);if(!l1||!l2)continue;
  const A=[c[0]-(c[0]-p[0])/l1*r,c[1]-(c[1]-p[1])/l1*r],B=[c[0]+(n[0]-c[0])/l2*r,c[1]+(n[1]-c[1])/l2*r];d+=`L${A[0]},${A[1]}Q${c[0]},${c[1]} ${B[0]},${B[1]}`}
 return d+`L${pts[pts.length-1][0]},${pts[pts.length-1][1]}`}
function draw(tmp){const svg=st.querySelector('.nc__ln');if(!svg)return;let h='';
 st.querySelectorAll('.nd__p.hit').forEach(x=>x.classList.remove('hit'));
 L.forEach((l,i)=>{const o=port(l[0],'out'),t=port(l[1],'in');if(!o||!t)return;o.classList.add('hit');t.classList.add('hit');const a=anchor(o,'out'),b=anchor(t,'in'),d=path(a,b);
  h+=`<g data-i="${i}"><path d="${d}"/><path class="hit" d="${d}"><title>Нажмите, чтобы убрать связь</title></path><path class="mk" d="M${a[0]},${a[1]-5}v10"/><path class="mk" d="M${b[0]},${b[1]-5}v10"/></g>`});
 if(tmp)h+=`<path class="tmp" d="${tmp}"/>`;svg.innerHTML=h}
const nm=id=>(N.find(n=>n.id===id)||{t:id}).t;
const pl=ref=>{const [n,p]=ref.split('.');const el=st.querySelector(`.nd__p[data-n="${n}"][data-p="${p}"]`);return nm(n).toLowerCase()+'.'+(el?el.textContent.toLowerCase():p)};

// ---------- плавающее окно-терминал ----------
let tw=null;
function closeTw(){if(!tw)return;const w=tw.el;tw=null;w.classList.add('out');setTimeout(()=>w.remove(),180);st.querySelectorAll('.nd.sel').forEach(x=>x.classList.remove('sel'))}
function openTw(id){const n=N.find(x=>x.id===id);if(!n)return;
 if(tw&&tw.id===id){tw.el.querySelector('textarea').focus({preventScroll:true});return}
 if(tw){tw.el.remove();tw=null}
 st.querySelectorAll('.nd').forEach(x=>x.classList.toggle('sel',x.dataset.n===id));snd('tick');
 const el=E(`<div class="tw" role="dialog" aria-label="Код блока"><div class="tw__h"><b>${sIcon('terminal',16)}Код · ${esc(n.t)}</b><button data-t="run" aria-label="Запуск" title="Запуск">${sIcon('play',14)}</button><button data-t="del" aria-label="Удалить блок" title="Удалить блок">${sIcon('trash',14)}</button><button data-t="x" aria-label="Закрыть" title="Закрыть">${sIcon('close',14)}</button></div><div class="tw__ed"><pre class="tw__ln"></pre><textarea spellcheck="false" autocomplete="off" aria-label="Код"></textarea></div><div class="tw__o"></div></div>`);
 const dock=nc.clientWidth<520;if(dock){el.classList.add('tw--dock');nc.after(el)}else nc.append(el);tw={id,el};
 // где встать: справа от блока, если помещается; на узком — внизу во всю ширину
 if(!dock){const R=nc.getBoundingClientRect(),b=n.el.getBoundingClientRect(),ww=Math.min(360,R.width-20);
 let x=b.right-R.left+12,y=b.top-R.top;if(x+ww>R.width-10)x=b.left-R.left-ww-12;if(x<10)x=(R.width-ww)/2;
 y=Math.max(10,Math.min(y,R.height-el.offsetHeight-10));el.style.left=Math.max(10,x)+'px';el.style.top=Math.max(10,y)+'px';}
 const ta=el.querySelector('textarea'),ln=el.querySelector('.tw__ln'),o=el.querySelector('.tw__o');
 const fit=()=>{ln.textContent=ta.value.split('\n').map((_,i)=>i+1).join('\n');ta.style.height='auto';ta.style.height=ta.scrollHeight+'px'};
 ta.value=n.code;fit();
 tw.place=()=>{if(dock)return;const R=nc.getBoundingClientRect();el.style.top=Math.max(10,Math.min(el.offsetTop,R.height-el.offsetHeight-10))+'px'};requestAnimationFrame(tw.place);
 ta.oninput=()=>{n.code=ta.value;fit();const pv=n.el.querySelector('.nd__pv');if(pv)pv.textContent=first(n.code)};
 ta.onkeydown=e=>{if(e.key==='Tab'){e.preventDefault();const s=ta.selectionStart;ta.setRangeText('  ',s,ta.selectionEnd,'end');ta.oninput()}if(e.key==='Enter'&&(e.ctrlKey||e.metaKey)){e.preventDefault();run(id)}};
 out(o,'mu','Ctrl+Enter или кнопка запуска. input — что пришло по связям, log() — вывод сюда');
 el.querySelector('[data-t=run]').onclick=()=>run(id);
 el.querySelector('[data-t=x]').onclick=()=>{snd('tick');closeTw()};
 el.querySelector('[data-t=del]').onclick=()=>{snd('tick');N=N.filter(x=>x.id!==id);L=L.filter(l=>!l[0].startsWith(id+'.')&&!l[1].startsWith(id+'.'));n.el.remove();closeTw();draw()};
 // окно двигается за шапку
 const h=el.querySelector('.tw__h');h.onpointerdown=e=>{if(e.target.closest('button')||dock)return;const r=nc.getBoundingClientRect(),x0=e.clientX-el.offsetLeft,y0=e.clientY-el.offsetTop;h.setPointerCapture(e.pointerId);
  h.onpointermove=ev=>{el.style.left=Math.max(0,Math.min(r.width-el.offsetWidth,ev.clientX-x0))+'px';el.style.top=Math.max(0,Math.min(r.height-41,ev.clientY-y0))+'px'};
  h.onpointerup=h.onpointercancel=()=>{h.onpointermove=null}}}
function out(o,c,t){const d=document.createElement('div');d.className=c;d.textContent=t;o.append(d);o.scrollTop=o.scrollHeight;if(tw&&tw.place)tw.place()}
const show=v=>{try{return typeof v==='string'?v:JSON.stringify(v)}catch(e){return String(v)}};
// запуск: сначала блоки слева по связям, их результат — во входы этого блока
function run(id){const o=tw&&tw.el.querySelector('.tw__o');if(!o)return;o.innerHTML='';const t0=performance.now(),memo={},used=[];
 out(o,'c','запуск '+nm(id).toLowerCase());st.querySelectorAll('.nd.run,.nd.err').forEach(x=>x.classList.remove('run','err'));
 const calc=(nid,stack)=>{if(nid in memo)return memo[nid];if(stack.includes(nid))throw new Error('связи идут по кругу: '+stack.concat(nid).map(nm).join(' → '));
  const n=N.find(x=>x.id===nid),input={};
  L.forEach((l,i)=>{if(!l[1].startsWith(nid+'.'))return;const v=calc(l[0].split('.')[0],stack.concat(nid)),p=port(l[1],'in'),key=p?p.textContent.toLowerCase():l[1].split('.')[1];used.push(i);
   if(key in input)input[key]=[].concat(input[key],v);else input[key]=v});
  const log=(...a)=>out(o,'',(nid!==id?nm(nid)+': ':'')+a.map(show).join(' '));
  let r;try{r=new Function('input','log',n.code)(input,log)}catch(e){n.el.classList.add('err');throw new Error(nm(nid)+': '+e.message)}
  n.el.classList.add('run');return memo[nid]=r};
 try{const r=calc(id,[]);used.forEach(i=>{const g=st.querySelector(`svg.nc__ln g[data-i="${i}"]`);if(g)g.classList.add('run')});
  out(o,'ok','= '+show(r));out(o,'mu',`готово за ${Math.max(1,Math.round(performance.now()-t0))} мс`);snd('tick')}
 catch(e){out(o,'er','ошибка: '+e.message);snd('tick')}
 setTimeout(()=>{st.querySelectorAll('.nd.run').forEach(x=>x.classList.remove('run'));st.querySelectorAll('svg.nc__ln g.run').forEach(x=>x.classList.remove('run'))},1600)}

// ---------- двигаем блоки и тянем связи ----------
let drag=null,lk=null;
const pick=(e,k)=>{const t=document.elementFromPoint(e.clientX,e.clientY);return t&&t.closest&&t.closest(`.nd__p[data-k="${k}"]`)};
st.addEventListener('pointerdown',e=>{
 const p=e.target.closest('.nd__p[data-k]');
 if(p){e.preventDefault();const k=p.dataset.k;lk={k,ref:p.dataset.n+'.'+p.dataset.p,a:anchor(p,k)};st.setPointerCapture(e.pointerId);return}
 const h=e.target.closest('.nd__h,.nd__pv');if(!h)return;const n=h.closest('.nd'),s=sx(),r=st.getBoundingClientRect();
 drag={n,x0:e.clientX,y0:e.clientY,dx:(e.clientX-r.left)/s-n.offsetLeft,dy:(e.clientY-r.top)/s-n.offsetTop};n.style.zIndex=++z;n.classList.add('drag');st.setPointerCapture(e.pointerId)});
st.addEventListener('pointermove',e=>{const s=sx(),r=st.getBoundingClientRect(),x=(e.clientX-r.left)/s,y=(e.clientY-r.top)/s;
 if(drag){const n=drag.n;n.style.left=Math.max(0,Math.min(W-CW,x-drag.dx))+'px';n.style.top=Math.max(0,Math.min(H-n.offsetHeight,y-drag.dy))+'px';const m=N.find(q=>q.id===n.dataset.n);if(m){m.x=n.offsetLeft;m.y=n.offsetTop}draw()}
 else if(lk){const want=lk.k==='out'?'in':'out',q=pick(e,want);st.querySelectorAll('.nd__p.tgt').forEach(z=>z.classList.remove('tgt'));
  const ok=q&&q.dataset.n!==lk.ref.split('.')[0];if(ok)q.classList.add('tgt');const b=ok?anchor(q,want):[x,y];draw(lk.k==='out'?path(lk.a,b):path(b,lk.a))}});
const end=e=>{if(drag){drag.n.classList.remove('drag');if(Math.hypot(e.clientX-drag.x0,e.clientY-drag.y0)<4)tap(drag.n.dataset.n);drag=null}
 if(lk){const want=lk.k==='out'?'in':'out',q=pick(e,want);st.querySelectorAll('.nd__p.tgt').forEach(z=>z.classList.remove('tgt'));
  if(q&&q.dataset.n!==lk.ref.split('.')[0]){const other=q.dataset.n+'.'+q.dataset.p,from=lk.k==='out'?lk.ref:other,to=lk.k==='out'?other:lk.ref;
   if(!L.some(l=>l[0]===from&&l[1]===to)){L.push([from,to]);snd('tick')}}
  lk=null;draw()}};
st.addEventListener('pointerup',end);st.addEventListener('pointercancel',end);
st.addEventListener('click',e=>{const g=e.target.closest('svg.nc__ln g');if(!g)return;L.splice(+g.dataset.i,1);snd('tick');draw()});
// нажатие на блок: с кодом — терминал, без кода — выделить
let lastTap={id:null,t:0};
function tap(id){const n=N.find(x=>x.id===id);const now=performance.now(),dbl=lastTap.id===id&&now-lastTap.t<350;lastTap={id,t:now};
 if(dbl){closeTw();dialog(n);return}
 if(n.code!=null){openTw(id);return}
 if(tw)closeTw();const on=!n.el.classList.contains('sel');st.querySelectorAll('.nd.sel').forEach(x=>x.classList.remove('sel'));n.el.classList.toggle('sel',on);snd('tick')}
// окно «Новый блок» / «Блок»: название пишете сами, вид — обычный или с кодом
function dialog(n){const edit=!!n;let kind=n&&n.code!=null?'code':'plain';
 const bd=E(`<div class="ndb__bd"><form class="ndb" autocomplete="off"><div class="ndb__h"><h3>${edit?'Блок':'Новый блок'}</h3><button type="button" class="ndb__x" data-x aria-label="Закрыть" title="Закрыть">${sIcon('close',16)}</button></div>
  <label class="field"><span>Название</span><input name="t" maxlength="24" placeholder="Например, Оплата" value="${edit?esc(n.t):''}"></label>
  <div class="ndb__k"><span>Что внутри</span><div class="ndb__sg" data-k><button type="button" data-v="plain">Просто блок</button><button type="button" data-v="code">Код</button></div></div>
  <label class="ndb__k" data-cd><span>Код (нажмёте на блок — откроется в терминале)</span><textarea name="c" spellcheck="false" placeholder="// input — что пришло по связям&#10;return input.вход"></textarea></label>
  <p data-pl>Блок без кода: только название и связи. Код можно добавить позже — дважды нажмите на блок.</p>
  <div class="ndb__f"><button class="btn btn--primary" type="submit">${edit?'Сохранить':'Создать'}</button>${edit?'<button class="btn btn--danger" type="button" data-del>Удалить блок</button>':''}</div></form></div>`);
 bd.dataset.nodefield='';document.body.append(bd);const fm=bd.querySelector('form'),ta=fm.c,cd=fm.querySelector('[data-cd]'),pl=fm.querySelector('[data-pl]');
 ta.value=edit&&n.code!=null?n.code:'';
 const setK=k=>{kind=k;fm.querySelectorAll('[data-k] button').forEach(b=>b.classList.toggle('on',b.dataset.v===k));cd.hidden=k!=='code';pl.hidden=k==='code'};setK(kind);
 fm.querySelectorAll('[data-k] button').forEach(b=>b.onclick=()=>{setK(b.dataset.v);snd('tick')});
 ta.onkeydown=e=>{if(e.key==='Tab'){e.preventDefault();ta.setRangeText('  ',ta.selectionStart,ta.selectionEnd,'end')}};
 const close=()=>{bd.classList.add('out');setTimeout(()=>bd.remove(),160)};
 bd.onclick=e=>{if(e.target===bd)close()};fm.querySelector('[data-x]').onclick=close;
 const del=fm.querySelector('[data-del]');if(del)del.onclick=()=>{N=N.filter(x=>x.id!==n.id);L=L.filter(l=>!l[0].startsWith(n.id+'.')&&!l[1].startsWith(n.id+'.'));n.el.remove();draw();snd('tick');close()};
 fm.onsubmit=e=>{e.preventDefault();const t=fm.t.value.trim();if(!t){fm.querySelector('.field').classList.add('field--err');fm.t.focus();return}
  const code=kind==='code'?ta.value:null;
  if(edit){n.t=t;n.code=code;if(code!=null&&n.ic==='cube')n.ic='code';if(code==null&&n.ic==='code')n.ic='cube';const old=n.el;nodeEl(n);old.replaceWith(n.el);st.append(st.querySelector('.nc__ln'));draw();snd('tick');close();return}
  const id='b'+Date.now().toString(36),spots=[[20,30],[20,290],[90,350],[150,40],[150,300],[170,200]];cnt++;
  const sp=spots.find(([x,y])=>!N.some(q=>Math.abs(q.x-x)<150&&Math.abs(q.y-y)<90))||[20+(cnt*24)%160,30+(cnt*36)%300];
  const nn={id,x:sp[0],y:sp[1],t,ic:code!=null?'code':'cube',z:++z,rows:[['in','Вход','output|Выход']],code};
  N.push(nn);nodeEl(nn);st.append(st.querySelector('.nc__ln'));draw();snd('tick');close();if(code!=null)setTimeout(()=>openTw(id),180)};
 setTimeout(()=>fm.t.focus({preventScroll:true}),60)}
nc.querySelector('.nc__add').onclick=()=>{snd('tick');dialog(null)};
// масштаб под ширину
function fit(){const w=sc.parentElement.clientWidth,s=Math.max(.5,Math.min(1,w/W));st.style.transform=`scale(${s})`;st.style.marginRight=(W*s-W)+'px';sc.style.height=H*s+'px';st.style.width=W+'px';st.style.height=H+'px';st.style.marginLeft=Math.max(0,(w-W*s)/2)+'px';draw()}
new ResizeObserver(fit).observe(sc.parentElement);
build();fit();
return {reset:()=>{closeTw();build();fit()},add:()=>dialog(null)}}

window.nodeField=nodeField;
const go = () => document.querySelectorAll('[data-nodefield]').forEach((x) => { if (!x.dataset.on && !x.classList.contains('ndb__bd')) { x.dataset.on = 1; const h = document.createElement('div'); x.append(h); nodeField(h); } });
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', go); else go();
})();
