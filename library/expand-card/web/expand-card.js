// Раскрывающаяся карточка: <div data-expandcard></div>, с файлом — data-media="адрес" и data-kind="img" (фото) или "vid" (видео).
// Свёрнута: кадр заполняет карточку; раскрыта: кадр целиком, приближение двумя пальцами, двойным нажатием или колесом.
// Круг при раскрытии поднимается в верхний правый угол. Нужны icons.js и sounds.js.
// раскрывающаяся карточка: нажатие на круг раскрывает на весь экран и сворачивает
function lvCloud(){let r=7;const R=()=>(r=(r*9301+49297)%233280)/233280;let sh='',hi='',hz='';
 for(let i=0;i<30;i++)hz+=`<ellipse cx="${(R()*400-10).toFixed(0)}" cy="${(226+R()*12).toFixed(0)}" rx="${(16+R()*30).toFixed(0)}" ry="${(5+R()*6).toFixed(0)}"/>`;
 for(let row=0;row<11;row++){const y=244+row*50,k=1+row*.14;for(let i=0;i<8;i++){const x=i*54-24+R()*40,rx=(26+R()*30)*k,ry=(14+R()*12)*k,yy=y+R()*24;
  sh+=`<ellipse cx="${x.toFixed(0)}" cy="${(yy+ry*.45).toFixed(0)}" rx="${(rx*1.05).toFixed(0)}" ry="${(ry*.9).toFixed(0)}"/>`;
  hi+=`<ellipse cx="${(x-rx*.1).toFixed(0)}" cy="${(yy-ry*.15).toFixed(0)}" rx="${(rx*.85).toFixed(0)}" ry="${(ry*.8).toFixed(0)}"/>`}}
 return `<svg viewBox="0 0 378 750" preserveAspectRatio="none" aria-hidden="true"><defs><filter id="lvF1" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur stdDeviation="6"/></filter><filter id="lvF2" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur stdDeviation="3.5"/></filter></defs><g filter="url(#lvF2)" style="fill:var(--livCloud);opacity:.9">${hz}</g><g filter="url(#lvF1)" style="fill:var(--livShade)">${sh}</g><g filter="url(#lvF2)" style="fill:var(--livCloud)">${hi}</g></svg>`}
// раскрывающаяся карточка: свёрнута — кадр заполняет карточку; раскрыта — кадр виден целиком, его можно приблизить (щипок, двойное нажатие, колесо) и двигать
function lvMount(host,o={}){
 host.innerHTML=`<div class="lv"><div class="lv__sb"><span>9:41</span><span></span></div><div class="lv__bg" aria-hidden="true"><i style="width:80px;height:80px"></i><i style="width:150px;height:22px"></i><i style="width:230px;height:16px"></i><i style="width:330px;height:12px;margin-top:14px"></i><i style="width:250px;height:30px;margin-top:14px"></i></div><div class="lv__cd"><div class="lv__art">${lvCloud()}</div><div class="lv__zm"><video class="lv__vid" muted loop playsinline preload="metadata"></video><img class="lv__img" alt="" draggable="false"></div><div class="lv__ms">Файл не найден. Выберите свой кнопкой «Свой файл».</div><button class="lv__ex" aria-label="Раскрыть"></button></div><div class="lv__hm"></div></div>`;
 const el=host.firstChild,cd=el.querySelector('.lv__cd'),zm=el.querySelector('.lv__zm'),ex=el.querySelector('.lv__ex');
 const vid=el.querySelector('.lv__vid'),img=el.querySelector('.lv__img'),bad=()=>el.classList.add('lv--novid'),ok=()=>el.classList.remove('lv--novid');
 const CW=378,CH=240,OH=750;let kind=null,Z={z:1,x:0,y:0},R={l:0,t:0,w:CW,h:OH};
 const isOpen=()=>el.classList.contains('lv--open');
 const cur=()=>kind==='img'?img:vid;
 // кадр: свёрнута — «заполнить», раскрыта — «целиком»
 const lay=()=>{const m=cur(),nw=kind==='img'?img.naturalWidth:vid.videoWidth,nh=kind==='img'?img.naturalHeight:vid.videoHeight;if(!kind||!nw)return;
  const H=isOpen()?OH:CH,k=(isOpen()?Math.min:Math.max)(CW/nw,H/nh),w=nw*k,h=nh*k;R={l:(CW-w)/2,t:(H-h)/2,w,h};
  Object.assign(m.style,{left:R.l+'px',top:R.t+'px',width:w+'px',height:h+'px'})};
 // приближение: края кадра не уходят внутрь, меньший кадр стоит по центру
 const clamp=()=>{const H=OH,ax=(lo,sz,W)=>{const a=Z.z*sz;return a<=W?null:[W-Z.z*(lo+sz),-Z.z*lo]};
  const fx=ax(R.l,R.w,CW),fy=ax(R.t,R.h,H);
  Z.x=fx?Math.min(fx[1],Math.max(fx[0],Z.x)):(CW-Z.z*R.w)/2-Z.z*R.l;Z.y=fy?Math.min(fy[1],Math.max(fy[0],Z.y)):(H-Z.z*R.h)/2-Z.z*R.t};
 const apply=()=>{zm.style.transform=`translate(${Z.x}px,${Z.y}px) scale(${Z.z})`;el.classList.toggle('lv--zoom',Z.z>1.01)};
 const zoomAt=(z2,px,py)=>{z2=Math.min(5,Math.max(1,z2));Z.x=px-(px-Z.x)*z2/Z.z;Z.y=py-(py-Z.y)*z2/Z.z;Z.z=z2;clamp();apply()};
 const reset=()=>{Z={z:1,x:0,y:0};apply()};
 const set=v=>{el.classList.toggle('lv--open',v);reset();lay();ex.innerHTML=window.sIcon?sIcon(v?'collapse':'expand',20):'';ex.setAttribute('aria-label',v?'Свернуть':'Раскрыть');ex.setAttribute('aria-expanded',v);if(o.onChange)o.onChange(v)};
 ex.onclick=()=>{if(window.sSound)sSound('tick');set(!isOpen())};
 // жесты: точки в координатах карточки
 const pt=e=>{const b=cd.getBoundingClientRect(),s=b.width/CW;return [(e.clientX-b.left)/s,(e.clientY-b.top)/s]};
 const P=new Map();let g=null,tap=0,moved=false;
 const live=()=>isOpen()&&kind&&!el.classList.contains('lv--novid');
 cd.addEventListener('pointerdown',e=>{if(!live()||e.target.closest('.lv__ex'))return;cd.setPointerCapture(e.pointerId);P.set(e.pointerId,pt(e));moved=false;el.classList.add('lv--drag');
  const a=[...P.values()];if(a.length===2){const m=[(a[0][0]+a[1][0])/2,(a[0][1]+a[1][1])/2];g={pinch:1,d:Math.hypot(a[0][0]-a[1][0],a[0][1]-a[1][1]),z:Z.z,cx:(m[0]-Z.x)/Z.z,cy:(m[1]-Z.y)/Z.z}}
  else g={p:a[0],x:Z.x,y:Z.y}});
 cd.addEventListener('pointermove',e=>{if(!P.has(e.pointerId)||!g)return;P.set(e.pointerId,pt(e));const a=[...P.values()];
  if(g.pinch&&a.length===2){const m=[(a[0][0]+a[1][0])/2,(a[0][1]+a[1][1])/2],z2=Math.min(5,Math.max(1,g.z*Math.hypot(a[0][0]-a[1][0],a[0][1]-a[1][1])/g.d));Z.z=z2;Z.x=m[0]-g.cx*z2;Z.y=m[1]-g.cy*z2;moved=true;clamp();apply()}
  else if(!g.pinch){const dx=a[0][0]-g.p[0],dy=a[0][1]-g.p[1];if(Math.hypot(dx,dy)>4)moved=true;if(Z.z>1.01){Z.x=g.x+dx;Z.y=g.y+dy;clamp();apply()}}});
 const up=e=>{if(!P.has(e.pointerId))return;const p=P.get(e.pointerId);P.delete(e.pointerId);
  if(!P.size){el.classList.remove('lv--drag');if(!moved&&!g.pinch){const t=performance.now();if(t-tap<300){tap=0;Z.z>1.01?(Z={z:1,x:0,y:0},clamp(),apply()):zoomAt(2.5,p[0],p[1])}else tap=t}g=null}
  else{const a=[...P.values()];g={p:a[0],x:Z.x,y:Z.y}}};
 cd.addEventListener('pointerup',up);cd.addEventListener('pointercancel',up);
 cd.addEventListener('wheel',e=>{if(!live())return;e.preventDefault();el.classList.add('lv--drag');const [x,y]=pt(e);zoomAt(Z.z*Math.exp(-e.deltaY*.0025),x,y);clearTimeout(cd._w);cd._w=setTimeout(()=>el.classList.remove('lv--drag'),120)},{passive:false});
 vid.onerror=img.onerror=bad;vid.onloadeddata=()=>{ok();lay()};img.onload=()=>{ok();lay()};vid.onloadedmetadata=lay;
 const media=(src,k)=>{kind=src?(k==='img'?'img':'vid'):null;el.classList.toggle('lv--vid',kind==='vid');el.classList.toggle('lv--img',kind==='img');ok();reset();
  if(kind==='img'){vid.pause();if(img.getAttribute('src')!==src)img.src=src;else if(img.complete&&!img.naturalWidth)bad();else lay()}
  else if(kind){if(vid.getAttribute('src')!==src)vid.src=src;else if(vid.error)bad();else lay();vid.play().catch(()=>{})}else vid.pause()};
 if(o.media)media(o.media,o.kind);
 set(!!o.open);return {el,set,media,get open(){return isOpen()}}}

(() => {
const go = () => document.querySelectorAll('[data-expandcard]').forEach((x) => { if (x.dataset.on) return; x.dataset.on = 1; x.style.height = '100vh';
 const h = document.createElement('div'); x.append(h); const c = lvMount(h, { media: x.dataset.media, kind: x.dataset.kind, open: x.dataset.open != null });
 const fit = () => { const s = Math.min(x.clientWidth / 390, x.clientHeight / 852) || 1; c.el.style.transform = `scale(${s})`; h.style.width = 390 * s + 'px'; h.style.height = 852 * s + 'px'; };
 new ResizeObserver(fit).observe(x); fit(); });
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', go); else go();
})();
