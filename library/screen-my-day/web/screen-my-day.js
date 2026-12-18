// Карточка «Мой день»: <div data-myday></div>. Фильтр «Все дела / Активные / Готовые», кружки справа (отмеченное уезжает вниз),
// «Добавить дело» со шторкой и лентами времени. Нужны icons.js, sounds.js и стили «Экран: план дня» (шторка и ленты).
(() => {
const ic = (n, s) => (window.sIcon ? sIcon(n, s || 20, false) : '');
const snd = (k) => { if (window.sSound) sSound(k); };
const out=(...e)=>{e.forEach(x=>{x.classList.add('out');setTimeout(()=>x.remove(),260)})};
const tk=()=>{const n=performance.now();if(n-(tk.t||0)>55){tk.t=n;snd('tick')}};
const toast_=(host,t)=>{if(window.toast)toast(t)};
const TMSH=(x)=>`<div class="field"><span>Время (можно пустым)</span><div class="dpl__tw"><div class="dpl__tp"><div class="dpl__tm" data-h>${HS.map(v=>`<button type="button" data-v="${v}">${v}</button>`).join('')}</div><i></i></div><div class="dpl__tp"><div class="dpl__tm" data-t>${[0,1,2,3,4,5].map(v=>`<button type="button" data-v="${v}">${v}</button>`).join('')}</div><i></i></div><div class="dpl__tp"><div class="dpl__tm" data-u>${[0,1,2,3,4,5,6,7,8,9].map(v=>`<button type="button" data-v="${v}">${v}</button>`).join('')}</div><i></i></div></div></div>`;
const HS=['—'].concat([...Array(24)].map((_,i)=>String(i).padStart(2,'0')));
function wheels(fm,T){const W=40,hs=fm.querySelector('[data-h]'),ts=fm.querySelector('[data-t]'),us=fm.querySelector('[data-u]');let hi=-1,ti=-1,ui=-1,q=performance.now()+400;const api={v:''};
 const upd=()=>{api.v=hi<=0?'':HS[hi]+':'+Math.max(ti,0)+Math.max(ui,0);ts.classList.toggle('off',hi<=0);us.classList.toggle('off',hi<=0)};
 const pick=(sc,get,set)=>{const bs=[...sc.children];const sel=i=>{i=Math.max(0,Math.min(bs.length-1,i));if(i===get())return;set(i);bs.forEach((b,j)=>b.classList.toggle('on',j===i));upd();if(performance.now()>q)tk()};sc.onscroll=()=>sel(Math.round(sc.scrollLeft/W));bs.forEach((b,j)=>b.onclick=()=>sc.scrollTo({left:j*W,behavior:'smooth'}));return sel};
 const sh=pick(hs,()=>hi,v=>hi=v),st=pick(ts,()=>ti,v=>ti=v),su=pick(us,()=>ui,v=>ui=v);
 const h0=T?+T.slice(0,2)+1:0,t0=T?+T[3]:0,u0=T?+T[4]:0;
 requestAnimationFrame(()=>{hs.scrollLeft=h0*W;ts.scrollLeft=t0*W;us.scrollLeft=u0*W;sh(h0);st(t0);su(u0)});return api}

// ---------- мой день ----------
function day(ph){
 const s={f:0,list:[['Подготовить бриф по маркетингу','20:00',0],['Домашнее задание','17:00',0],['Вынести мусор','07:00',1],['Постирать','18:00',0],['Покормить собак','19:00',0],['Занятие','16:00',0]],id:0};
 s.list.forEach(x=>x[3]=++s.id);
 const FL=['Все дела','Активные','Готовые'],ts=v=>v;
 const draw=(anim)=>{const prev={};ph.querySelectorAll('.dy__r').forEach(r=>prev[r.dataset.id]=r.getBoundingClientRect().top);
  const L=s.list.filter(x=>s.f===0||(s.f===1?!x[2]:x[2]));
  ph.innerHTML=`<div class="dy"><div class="dy__c"><div class="dy__hd"><h2>Мой день</h2><button class="dy__mo" data-a="mo" aria-label="Меню">${ic('more',18)}</button></div>
   <div class="dy__sub"><span>${ic('calendar',16)}Ср, 22 апреля 2026</span><button data-a="f">${ic('sort',16)}${FL[s.f]}</button></div>
   <div class="dy__ls">${L.length?L.map((x,i)=>`<div class="dy__r${x[2]?' dn':''}" data-id="${x[3]}"><div><b>${x[0]}</b><small>${x[1]}</small></div><button class="dy__ck" data-k="${x[3]}" aria-label="${x[2]?'Вернуть':'Выполнить'}">${x[2]?ic('check',18):''}</button></div>`).join(''):'<div class="dy__e"><b>0</b><span>Дел нет</span></div>'}</div>
   <button class="dy__add" data-a="add">${ic('plus',20)}Добавить дело</button></div></div>`;
  if(!anim)ph.querySelectorAll('.dy__r').forEach(r=>{const o=prev[r.dataset.id];if(o===undefined)return;const dy=o-r.getBoundingClientRect().top;if(Math.abs(dy)<1)return;r.style.transition='none';r.style.transform=`translateY(${dy}px)`;requestAnimationFrame(()=>requestAnimationFrame(()=>{r.style.transition='transform .5s cubic-bezier(.22,.8,.3,1)';r.style.transform=''}))})};
 const settle=()=>{const mv=s.mv||new Set;s.mv=new Set;const un=s.list.filter(x=>!x[2]&&!mv.has(x)),dn=s.list.filter(x=>x[2]&&!mv.has(x));mv.forEach(x=>{if(x[2])dn.push(x);else{let k=un.findIndex(y=>y[1]>x[1]);if(k<0)k=un.length;un.splice(k,0,x)}});s.list=[...un,...dn];draw(false)};
 draw(true);
 ph.onclick=e=>{const a=e.target.closest('[data-a]'),k=e.target.closest('[data-k]');
  if(k){const x=s.list.find(y=>y[3]===+k.dataset.k);x[2]=x[2]?0:1;(s.mv||(s.mv=new Set)).add(x);snd('tick');draw(false);clearTimeout(s.rt);s.rt=setTimeout(settle,320);return}
  if(!a)return;const t=a.dataset.a;
  if(t==='f'){s.f=(s.f+1)%3;snd('tick');draw(true)}
  else if(t==='mo'){snd('tick');toast_(ph.parentElement,'Меню')}
  else if(t==='add'){snd('tick');const host=ph.parentElement,w=document.createElement('div');
   w.innerHTML=`<div class="dpl__bd"></div><form class="dpl__sh dysh"><i></i><div class="dpl__sht"><h3>Новое дело</h3></div><label class="field"><span>Название</span><input name="t" readonly maxlength="60" autocomplete="off" placeholder="Например, позвонить врачу"></label>${TMSH()}<button class="btn btn--primary" type="submit">Добавить</button></form>`;
   const bd=w.firstChild,fm=w.lastChild;host.append(bd,fm);bd.onclick=()=>out(bd,fm);fm.t.onpointerdown=()=>{fm.t.readOnly=false};const wh=wheels(fm,'');
   fm.onsubmit=ev=>{ev.preventDefault();const v=fm.t.value.trim();if(!v){fm.t.readOnly=false;fm.t.focus();return}const m=wh.v||'12:00',x=[v,m,0,++s.id];let i=s.list.findIndex(y=>!y[2]&&y[1]>m);if(i<0){i=s.list.findIndex(y=>y[2]);if(i<0)i=s.list.length}s.list.splice(i,0,x);out(bd,fm);snd('tick');draw(false)}}};
}

const go = () => document.querySelectorAll('[data-myday]').forEach((x) => { if (!x.dataset.on) { x.dataset.on = 1; x.style.height = '100vh'; const h = document.createElement('div'); h.style.cssText = 'height:100%'; x.append(h); day(h); } });
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', go); else go();
})();
