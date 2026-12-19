// Окно с выпадающим списком: <div data-selectdialog></div>, data-open — сразу открытый список.
// Нужны icons.js и sounds.js.
// окно с выпадающим списком: список открывается поверх, выбранный пункт встаёт ровно на кнопку
function updMount(host,o={}){
 const items=o.items||['Выключено','Бета 26 для разработчиков','Бета 27 для разработчиков','Бета 27 для тестировщиков','Бета 26 для тестировщиков','Бета 26 для всех'];
 let sel=o.sel??2,hl=sel,open=false;
 const ic=n=>window.sIcon?sIcon(n,12):'';
 host.innerHTML=`<div class="upd" role="dialog" aria-label="${o.title||'Бета-обновления'}"><div class="upd__g"><div class="upd__r"><span>${o.label||'Бета-обновления'}</span><button class="upd__pb" aria-haspopup="listbox" aria-expanded="false"><span></span><i>${ic('chevrons-updown')}</i></button></div></div><p class="upd__d">${o.hint||'Получать бета-версии, чтобы пробовать новое до выхода. Бета-версии могут работать нестабильно.'}</p><div class="upd__g"><div class="upd__r"><span>Аккаунт:</span></div><div class="upd__r"><a class="upd__ln" tabindex="0">Использовать другой аккаунт для бета-обновлений…</a></div></div><div class="upd__f"><button class="upd__ok">${o.done||'Готово'}</button></div><div class="upd__m" role="listbox" tabindex="-1"></div></div>`;
 const el=host.firstChild,pb=el.querySelector('.upd__pb'),pv=pb.querySelector('span'),m=el.querySelector('.upd__m');
 const draw=()=>{pv.textContent=items[sel];m.innerHTML=items.map((t,i)=>`<div class="upd__o${i===hl?' upd__o--hl':''}" role="option" aria-selected="${i===sel}" data-i="${i}">${i===sel?ic('check'):''}${t}</div>`).join('')};
 // список: выбранный пункт поверх кнопки, текст пункта на месте текста кнопки; не выходит за край
 const place=()=>{const E=el.getBoundingClientRect(),B=pb.getBoundingClientRect(),k=E.width/el.offsetWidth||1,lim=(o.bounds?o.bounds():document.documentElement).getBoundingClientRect();
  m.style.minWidth=(B.width/k+10)+'px';m.style.maxWidth=Math.max(160,(lim.width-16)/k)+'px';
  const row=m.children[sel],rTop=row.offsetTop+row.offsetHeight/2;
  let x=(B.left-E.left)/k-11-el.clientLeft-m.clientLeft,y=(B.top-E.top+B.height/2)/k-rTop-el.clientTop-m.clientTop;
  const w=m.offsetWidth,h=m.offsetHeight,minX=(lim.left-E.left)/k+8,maxX=(lim.right-E.left)/k-8-w,minY=(lim.top-E.top)/k+8,maxY=(lim.bottom-E.top)/k-8-h;
  x=Math.min(Math.max(x,minX),Math.max(minX,maxX));y=Math.min(Math.max(y,minY),Math.max(minY,maxY));m.style.left=x+'px';m.style.top=y+'px'};
 const setOpen=v=>{if(v===open)return;open=v;pb.setAttribute('aria-expanded',v);if(v){hl=sel;draw();m.classList.remove('upd__m--out');el.classList.add('upd--open');place();m.focus({preventScroll:true})}
  else{el.classList.remove('upd--open');m.classList.add('upd__m--out');setTimeout(()=>m.classList.remove('upd__m--out'),190);pb.focus({preventScroll:true})}if(o.onOpen)o.onOpen(v)};
 const pick=i=>{sel=i;hl=i;draw();if(window.sSound)sSound('tick');setOpen(false);if(o.onChange)o.onChange(i,items[i])};
 pb.onclick=e=>{e.stopPropagation();setOpen(!open)};
 m.onpointermove=e=>{const r=e.target.closest('.upd__o');if(r&&+r.dataset.i!==hl){hl=+r.dataset.i;[...m.children].forEach((c,i)=>c.classList.toggle('upd__o--hl',i===hl))}};
 m.onclick=e=>{e.stopPropagation();const r=e.target.closest('.upd__o');if(r)pick(+r.dataset.i)};
 m.onkeydown=e=>{if(e.key==='Escape'){e.preventDefault();setOpen(false)}else if(e.key==='ArrowDown'||e.key==='ArrowUp'){e.preventDefault();hl=(hl+(e.key==='ArrowDown'?1:-1)+items.length)%items.length;draw()}else if(e.key==='Enter'||e.key===' '){e.preventDefault();pick(hl)}};
 document.addEventListener('pointerdown',e=>{if(open&&!m.contains(e.target)&&!pb.contains(e.target))setOpen(false)});
 addEventListener('resize',()=>open&&place());
 el.querySelector('.upd__ok').onclick=()=>{if(window.sSound)sSound('tick');if(o.onDone)o.onDone(sel)};
 draw();return {el,setOpen,get open(){return open},get sel(){return sel}}}

(() => {
const go = () => document.querySelectorAll('[data-selectdialog]').forEach((x) => { if (x.dataset.on) return; x.dataset.on = 1;
 const h = document.createElement('div'); h.style.cssText = 'width:100%;display:flex;justify-content:center'; x.append(h);
 const c = updMount(h, { bounds: () => x }); if (x.dataset.open != null) setTimeout(() => c.setOpen(true), 60); });
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', go); else go();
})();
