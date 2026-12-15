// Экранное время: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-screen-time="day|week|lim|empty">. Вручную: Studio['screen-time'](элемент, 'состояние').
(() => {
const safe=f=>{try{f()}catch(e){console.error(e)}};
const seg=(id,_w,fn)=>{if(id!=='aas')return;const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-screen-time',k);fn(el,k,set)};set(k)};window.Studio=window.Studio||{};window.Studio['screen-time']=mount;document.querySelectorAll('[data-screen-time]').forEach(el=>mount(el,el.getAttribute('data-screen-time')||'day'))};
/* общее для карточек 6–14 */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),RT=L('<path d="M9 6l6 6-6 6"/>'),PL=L('<path d="M12 5v14M5 12h14"/>'),X=L('<path d="M6 6l12 12M18 6L6 18"/>'),OKI=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>');
// переключатель состояний карточки; возвращает функцию, которая ставит состояние из кода
/* 12. экранное время */
safe(()=>{
const AC=[['Видео','--bad'],['Мессенджеры','--blue'],['Соцсети','--cyan'],['Игры','--plan'],['Музыка','--ok'],['Другое','--mut']];
const AV={day:['Экранное время',[96,74,52,21,18,15]],week:['В среднем за день',[110,80,60,28,20,14]],lim:['Больше лимита на 1 ч 10 мин',[150,90,70,25,20,15]],empty:['Сегодня пока 0 минут',[0,0,0,0,0,0]]};
const fm=m=>m>=60?`${Math.floor(m/60)} ч ${m%60} мин`:`${m} мин`,p2=n=>String(n).padStart(2,'0');
seg('aas','aaw',(root,k)=>{const[tt,v]=AV[k],tot=v.reduce((a,b)=>a+b,0);let pick=null,shown=0,raf;
 root.innerHTML=`<div class="aa${k==='lim'?' over':''}"><div class="aa__tp"><b class="aa__tt"></b><div class="aa__tm"><span><em class="h">00</em><small>часы</small></span><i>:</i><span><em class="m">00</em><small>минуты</small></span></div><div class="aa__bar">${v.map((x,i)=>`<i style="--c:var(${AC[i][1]})"></i>`).join('')}</div></div>
 ${tot?`<div class="aa__lg">${AC.map(([n,c],i)=>`<button style="--c:var(${c})" title="${n}: ${fm(v[i])}"><i></i>${n}</button>`).join('')}</div>`:`<div class="aa__em">Время появится, когда вы откроете приложения</div>`}</div>`;
 const el=root.querySelector('.aa'),h=el.querySelector('.h'),m=el.querySelector('.m'),bar=el.querySelector('.aa__bar'),seg6=[...bar.children],lg=[...el.querySelectorAll('.aa__lg button')],tl=el.querySelector('.aa__tt');
 const count=to=>{cancelAnimationFrame(raf);const from=shown,t0=performance.now();const st=t=>{const x=Math.min(1,(t-t0)/600),e=1-Math.pow(1-x,3);shown=Math.round(from+(to-from)*e);h.textContent=p2(Math.floor(shown/60));m.textContent=p2(shown%60);if(x<1&&el.isConnected)raf=requestAnimationFrame(st)};raf=requestAnimationFrame(st)};
 const draw=()=>{tl.textContent=pick==null?tt:AC[pick][0];el.classList.toggle('over',k==='lim'&&pick==null);bar.classList.toggle('pick',pick!=null);seg6.forEach((s,i)=>s.classList.toggle('on',i===pick));lg.forEach((b,i)=>b.classList.toggle('on',i===pick));count(pick==null?tot:v[pick])};
 lg.forEach((b,i)=>b.onclick=()=>{pick=pick===i?null:i;draw()});
 requestAnimationFrame(()=>requestAnimationFrame(()=>seg6.forEach((s,i)=>s.style.flexGrow=v[i])));draw()});
});
})();
