// Оформление: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-style-panel="link|corner|err|shut">. Вручную: Studio['style-panel'](элемент, 'состояние').
(() => {
/* оформление */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),OK=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>'),
 LK=L('<path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1"/><path d="M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1"/>'),
 UL=L('<path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1"/><path d="M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1"/><path d="M4 4l16 16"/>');
const STY=[['solid','Сплошная','solid'],['dash','Пунктир','dashed'],['dot','Точки','dotted'],['none','Нет','none']];
const AP={link:{bg:'#FFFFFF',bw:1,st:'solid',bc:'#D9D9D9',r:[8,8,8,8],lk:true,op:100},
 corner:{bg:'#FFFFFF',bw:1,st:'dash',bc:'#D9D9D9',r:[24,24,4,4],lk:false,sel:0,op:100},
 err:{bg:'#FFFFF',bw:1,st:'solid',bc:'#D9D9D9',r:[8,8,8,8],lk:true,op:100,bad:true},
 shut:{bg:'#FFFFFF',bw:1,st:'solid',bc:'#D9D9D9',r:[8,8,8,8],lk:true,op:100,shut:true}};
const okHex=v=>/^#?[0-9a-f]{6}$/i.test(v.trim());
const norm=v=>'#'+v.trim().replace('#','').toUpperCase();
function appear(root,k){const d=JSON.parse(JSON.stringify(AP[k]));let sel=d.sel??0,shut=!!d.shut,lastBg=okHex(d.bg)?norm(d.bg):'#FFFFFF';
 const unit={bw:'PX',r:'PX',op:'%'};
 const num=(id,v,u,menu)=>`<div class="ap__f" data-f="${id}"><input inputmode="numeric" value="${v}" aria-label="${id}">${menu?`<button class="ap__u" data-u="${id}">${u}${DN}</button>`:`<span class="ap__u">${u}</span>`}</div>`;
 const col=(id,v,bad)=>`<div class="ap__r"><label class="ap__sw" style="--v:${okHex(v)?norm(v):lastBg}"><i></i><input type="color" value="${okHex(v)?norm(v):lastBg}" data-c="${id}" aria-label="Выбрать цвет"></label><div class="ap__f${bad?' bad':''}" data-f="${id}"><input value="${v}" spellcheck="false" maxlength="7" aria-label="${id}"><span class="ap__u">HEX</span></div></div>`;
 const H=[['tl','l',18,0],['tr','r',82,0],['bl','l',18,1],['br','r',82,1]];
 root.innerHTML=`<div class="ap${shut?' shut':''}"><button class="ap__hd" aria-expanded="${!shut}">${DN}Оформление</button><div class="ap__bd">
 <span class="ap__l st">Фон</span>${col('bg',d.bg,d.bad)}${d.bad?'<span class="ap__er">Нужно 6 знаков: 0–9 и A–F</span>':''}
 <span class="ap__l" data-s="bw">Толщина рамки</span>${num('bw',d.bw,unit.bw,1)}
 <span class="ap__l st">Стиль рамки</span><div class="ap__r"><button class="ap__f ap__sel" data-sel><span></span>${DN}</button></div>
 <span class="ap__l st">Цвет рамки</span>${col('bc',d.bc)}
 <span class="ap__l tp">Скругление</span><div class="ap__rd"><div class="ap__rb"></div>${H.map(([c])=>`<i class="ap__k ${c}"></i>`).join('')}
  ${H.map(([c,s],i)=>`<button class="ap__h ${s}" data-h="${i}" aria-label="Угол ${i+1}" style="left:calc(${i%2?'100% - 36px':'36px'});top:calc(${i<2?'36px':'100% - 36px'})"><b></b></button>`).join('')}
  <button class="ap__lk" aria-label="Связать углы"></button></div>
 <span class="ap__sp">${num('r',d.lk?d.r[0]:d.r[sel],unit.r,1)}</span>
 <span class="ap__l" data-s="op">Прозрачность</span>${num('op',d.op,unit.op,0)}
 </div></div>`;
 const ap=root.querySelector('.ap'),q=s=>ap.querySelector(s);
 const hd=q('.ap__hd');hd.onclick=()=>{shut=!shut;ap.classList.toggle('shut',shut);hd.setAttribute('aria-expanded',!shut)};
 // скругление
 const rb=q('.ap__rb'),ks=[...ap.querySelectorAll('.ap__k')],hs=[...ap.querySelectorAll('.ap__h')],lk=q('.ap__lk'),ri=q('[data-f=r] input');
 const cl=v=>Math.min(v,36)+'px';
 function drawR(){rb.style.borderRadius=d.r.map(cl).join(' ').replace(/^(\S+) (\S+) (\S+) (\S+)$/,'$1 $2 $4 $3');
  ks.forEach((x,i)=>{x.style[['borderTopLeftRadius','borderTopRightRadius','borderBottomLeftRadius','borderBottomRightRadius'][i]]=cl(d.r[i]);x.classList.toggle('on',d.lk||i===sel)});
  hs.forEach((h,i)=>{h.classList.toggle('on',d.lk);h.classList.toggle('sel',!d.lk&&i===sel);h.querySelector('b').textContent=d.lk?'':d.r[i]});
  lk.innerHTML=d.lk?LK:UL;lk.classList.toggle('on',d.lk);lk.title=d.lk?'Углы вместе: нажмите, чтобы задать каждый отдельно':'Углы по отдельности: нажмите, чтобы связать';
  ri.value=d.lk?d.r[0]:d.r[sel]}
 lk.onclick=()=>{d.lk=!d.lk;if(d.lk)d.r=d.r.map(()=>d.r[sel]);drawR()};
 hs.forEach((h,i)=>h.onclick=()=>{if(d.lk){d.lk=false}sel=i;drawR();ri.focus()});
 const setR=v=>{if(d.lk)d.r=d.r.map(()=>v);else d.r[sel]=v;drawR()};
 // числа: ввод, стрелки, протяжка по подписи
 const lim={bw:[0,20],r:[0,200],op:[0,100]};
 const setN=(id,v)=>{const[a,b]=lim[id];v=Math.max(a,Math.min(b,Math.round(v)));if(id==='r')setR(v);else{d[id]=v;q(`[data-f=${id}] input`).value=v}};
 ['bw','r','op'].forEach(id=>{const inp=q(`[data-f=${id}] input`);
  inp.addEventListener('input',()=>{const v=parseInt(inp.value.replace(/\D/g,''),10);inp.value=inp.value.replace(/\D/g,'');if(!isNaN(v)){const[a,b]=lim[id];if(id==='r')(d.lk?d.r=d.r.map(()=>Math.min(v,b)):d.r[sel]=Math.min(v,b)),drawRk();else d[id]=Math.min(v,b)}});
  inp.addEventListener('keydown',e=>{if(e.key==='ArrowUp'||e.key==='ArrowDown'){e.preventDefault();const cur=id==='r'?(d.lk?d.r[0]:d.r[sel]):d[id];setN(id,cur+(e.key==='ArrowUp'?1:-1)*(e.shiftKey?10:1))}});
  inp.addEventListener('blur',()=>{const cur=id==='r'?(d.lk?d.r[0]:d.r[sel]):d[id];setN(id,cur)})});
 function drawRk(){const v=ri.value;drawR();ri.value=v}
 ap.querySelectorAll('.ap__l[data-s]').forEach(l=>l.addEventListener('pointerdown',e=>{const id=l.dataset.s,x0=e.clientX,v0=d[id];l.setPointerCapture(e.pointerId);
  const mv=ev=>setN(id,v0+(ev.clientX-x0)/4);l.addEventListener('pointermove',mv);l.addEventListener('pointerup',()=>l.removeEventListener('pointermove',mv),{once:true})}));
 // меню
 let mn=null;const close=()=>{if(mn){mn.remove();mn=null;document.removeEventListener('pointerdown',out,true)}};
 const out=e=>{if(mn&&!mn.contains(e.target))close()};
 function menu(anchor,items,cur,pick){close();mn=document.createElement('div');mn.className='ap__mn';
  mn.innerHTML=items.map(([v,t,ln])=>`<button data-v="${v}" class="${v===cur?'on':''}">${ln!==undefined?`<i class="ap__ln" style="border-top-style:${ln==='none'?'solid':ln};${ln==='none'?'opacity:.25':''}"></i>`:''}${t}${v===cur?OK:''}</button>`).join('');
  ap.appendChild(mn);const a=anchor.getBoundingClientRect(),p=ap.getBoundingClientRect();
  mn.style.top=(a.bottom-p.top+4)+'px';const w=Math.max(a.width,140);mn.style.minWidth=w+'px';mn.style.left=Math.max(8,Math.min(a.right-p.left-w,p.width-w-8))+'px';
  mn.onclick=e=>{const b=e.target.closest('button');if(!b)return;pick(b.dataset.v);close()};
  setTimeout(()=>document.addEventListener('pointerdown',out,true))}
 const sb=q('[data-sel]');const drawSt=()=>{const s=STY.find(x=>x[0]===d.st);sb.querySelector('span').innerHTML=`<i class="ap__ln" style="border-top-style:${s[2]==='none'?'solid':s[2]};${s[2]==='none'?'opacity:.25':''}"></i>${s[1]}`};drawSt();
 sb.onclick=()=>mn?close():menu(sb,STY,d.st,v=>{d.st=v;drawSt()});
 ap.querySelectorAll('button[data-u]').forEach(b=>b.onclick=e=>{e.stopPropagation();const id=b.dataset.u,opts=id==='bw'?[['PX','PX'],['EM','EM']]:[['PX','PX'],['%','%']];
  mn?close():menu(b,opts,unit[id],v=>{unit[id]=v;b.innerHTML=v+DN})});
 // цвета: поле HEX и образец
 ['bg','bc'].forEach(id=>{const f=q(`[data-f=${id}]`),inp=f.querySelector('input'),sw=f.previousElementSibling,ci=sw.querySelector('input');
  const er=()=>ap.querySelector('.ap__er');
  const chk=()=>{const good=okHex(inp.value);f.classList.toggle('bad',!good);if(good){const v=norm(inp.value);sw.style.setProperty('--v',v);ci.value=v}
   if(id==='bg'){let e=er();if(!good&&!e){e=document.createElement('span');e.className='ap__er';e.textContent='Нужно 6 знаков: 0–9 и A–F';f.parentElement.after(e)}if(good&&e)e.remove()}};
  inp.addEventListener('input',()=>{inp.value=inp.value.replace(/[^#0-9a-f]/gi,'').toUpperCase();chk()});
  inp.addEventListener('blur',()=>{if(okHex(inp.value))inp.value=norm(inp.value)});
  ci.addEventListener('input',()=>{inp.value=ci.value.toUpperCase();chk()})});
 drawR();
}
const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-style-panel',k);appear(el,k)};set(k)};
window.Studio=window.Studio||{};window.Studio['style-panel']=mount;
document.querySelectorAll('[data-style-panel]').forEach(el=>mount(el,el.getAttribute('data-style-panel')||'link'));
})();
