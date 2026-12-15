// Обмен: перенесено из одобренного макета «Новые компоненты 2».
// Сам находит <div data-currency-swap="ok|low|calc|empty">. Вручную: Studio['currency-swap'](элемент, 'состояние').
(() => {
const safe=f=>{try{f()}catch(e){console.error(e)}};
const seg=(id,_w,fn)=>{if(id!=='sps')return;const mount=(el,k)=>{if(!el.lang)el.lang='ru';const set=k=>{el.setAttribute('data-currency-swap',k);fn(el,k,set)};set(k)};window.Studio=window.Studio||{};window.Studio['currency-swap']=mount;document.querySelectorAll('[data-currency-swap]').forEach(el=>mount(el,el.getAttribute('data-currency-swap')||'ok'))};
/* общее для карточек 6–14 */
const L=d=>`<svg viewBox="0 0 24 24">${d}</svg>`;
const DN=L('<path d="M6 9l6 6 6-6"/>'),RT=L('<path d="M9 6l6 6-6 6"/>'),PL=L('<path d="M12 5v14M5 12h14"/>'),X=L('<path d="M6 6l12 12M18 6L6 18"/>'),OKI=L('<path d="M5 12.5l4.5 4.5L19 7.5"/>');
// переключатель состояний карточки; возвращает функцию, которая ставит состояние из кода
/* 8. обмен */
safe(()=>{
const TK={ETH:['--indigo',3840.92,52.32,'E'],AAVE:['--plan',259,3.1,'A'],USDT:['--ok',1,1200,'T'],BTC:['--orange',97040,0.42,'B']};
const nf=(n,d=2)=>n.toLocaleString('ru-RU',{minimumFractionDigits:d,maximumFractionDigits:d});
const M={swap:['Обмен','Отдаёте','Получаете','Обменять'],send:['Перевод','Сумма','Получатель','Отправить'],buy:['Купить','Платите','Получаете','Купить']};
seg('sps','spw',(root,k)=>{
 const s={a:'ETH',b:'AAVE',m:'swap',calc:k==='calc'};let tm;
 root.innerHTML=`<div class="sp"><div class="sp__tabs">${Object.entries(M).map(([m,v])=>`<button data-m="${m}" class="${m==='swap'?'on':''}">${v[0]}</button>`).join('')}</div>
 <div class="sp__bx a"><small></small><div class="sp__rw"><input class="sp__am" inputmode="decimal" placeholder="0" aria-label="Сумма"><button class="sp__tk" data-s="a"></button></div><div class="sp__ft"><span class="u1"></span><span class="sp__bal"></span></div></div>
 <div class="sp__mid"><button class="sp__fl" aria-label="Поменять местами">${DN}</button></div>
 <div class="sp__bx b"><small></small><div class="sp__rw"><b class="sp__out"></b><input class="sp__to" placeholder="Адрес или имя" aria-label="Получатель"><button class="sp__tk" data-s="b"></button></div><div class="sp__ft"><span class="u2"></span></div></div>
 <button class="sp__go"></button><div class="sp__rt"></div></div>`;
 const sp=root.querySelector('.sp'),q=c=>sp.querySelector(c),am=q('.sp__am'),out=q('.sp__out'),to=q('.sp__to'),go=q('.sp__go'),fl=q('.sp__fl');
 am.value=k==='low'?'60':k==='empty'?'':'10';
 const chip=side=>{const t=side==='a'&&s.m==='buy'?'USD':s[side],c=t==='USD'?'--ok':TK[t][0],l=t==='USD'?'$':TK[t][3];return `<i style="--c:var(${c})">${l}</i>${t}${t==='USD'?'':DN}`};
 function draw(){const[,m1,m2,btn]=M[s.m];q('.a small').textContent=m1;q('.b small').textContent=m2;
  const buy=s.m==='buy',send=s.m==='send',A=buy?{p:1,bal:Infinity}:{p:TK[s.a][1],bal:TK[s.a][2]},B=TK[s.b];
  const v=parseFloat((am.value||'0').replace(',','.'))||0,ov=buy?v/B[1]*.99:v*A.p/B[1]*.996;
  const ta=q('.sp__tk[data-s=a]');ta.innerHTML=chip('a');ta.disabled=buy;q('.sp__tk[data-s=b]').innerHTML=chip('b');
  sp.classList.toggle('send',send);
  q('.u1').textContent=nf(v*A.p)+' $';
  q('.sp__bal').innerHTML=buy?'Карта •• 4821':`${nf(A.bal)} ${s.a}<button class="sp__max">Макс</button>`;
  out.classList.toggle('sk',s.calc&&!send);out.textContent=s.calc?'':(v?nf(ov,3):'0');
  q('.u2').textContent=send?'Кошелёк или имя пользователя':s.calc?'Считаем курс…':nf(ov*B[1])+' $';
  const low=v>A.bal,noTo=send&&!to.value.trim();am.classList.toggle('bad',low);
  go.disabled=!v||low||(s.calc&&!send)||noTo;
  go.textContent=s.calc&&!send?'Считаем курс…':!v?'Введите сумму':low?`Недостаточно ${s.a}`:noTo?'Укажите получателя':btn;
  q('.sp__rt').innerHTML=send?`<span>Комиссия сети <b>1,20 $</b></span>`:`<span>1 ${s.b} = ${buy?nf(B[1])+' $':nf(B[1]/A.p,4)+' '+s.a}</span>${buy?'':`<s>(${nf(B[1])} $)</s>`}<i></i><span title="Комиссия сети и обмена">Комиссия <b>${nf(v?Math.max(.5,v*A.p*.0002):0)} $</b></span>`;
  const mx=q('.sp__max');if(mx)mx.onclick=()=>{am.value=String(A.bal).replace('.',',');recalc()};fit()}
 // длинная сумма: шрифт меньше, пока не влезет
 const fit=()=>[am,out].forEach(e=>{e.style.fontSize='';let f=parseFloat(getComputedStyle(e).fontSize);while(f>18&&e.scrollWidth>e.clientWidth+1){f-=2;e.style.fontSize=f+'px'}});
 new ResizeObserver(fit).observe(sp);
 const recalc=()=>{s.calc=true;draw();clearTimeout(tm);tm=setTimeout(()=>{s.calc=false;if(sp.isConnected)draw()},650)};
 am.addEventListener('input',()=>{let t=am.value.replace(/[^0-9.,]/g,'').replace('.',',');const i=t.indexOf(',');if(i>=0)t=t.slice(0,i+1)+t.slice(i+1).replace(/,/g,'');am.value=t;recalc()});
 to.addEventListener('input',draw);
 fl.onclick=()=>{[s.a,s.b]=[s.b,s.a];fl.classList.toggle('turn');recalc()};
 sp.querySelectorAll('.sp__tabs button').forEach(b=>b.onclick=()=>{s.m=b.dataset.m;sp.querySelectorAll('.sp__tabs button').forEach(x=>x.classList.toggle('on',x===b));close();draw()});
 // список монет
 let mn=null;const close=()=>{if(mn){mn.remove();mn=null;document.removeEventListener('pointerdown',outside,true)}},outside=e=>{if(mn&&!mn.contains(e.target)&&!e.target.closest('.sp__tk'))close()};
 sp.querySelectorAll('.sp__tk').forEach(b=>b.onclick=()=>{if(mn){close();return}const side=b.dataset.s;mn=document.createElement('div');mn.className='sp__mn';
  mn.innerHTML=Object.entries(TK).map(([t,[c,,bal,l]])=>`<button data-t="${t}"><i style="--c:var(${c})">${l}</i>${t}<span>${nf(bal)}</span></button>`).join('');
  sp.appendChild(mn);const a=b.getBoundingClientRect(),p=sp.getBoundingClientRect();mn.style.top=(a.bottom-p.top+6)+'px';mn.style.right=(p.right-a.right)+'px';
  mn.onclick=e=>{const x=e.target.closest('button');if(!x)return;const t=x.dataset.t,o=side==='a'?'b':'a';if(s[o]===t)s[o]=s[side];s[side]=t;close();recalc()};
  setTimeout(()=>document.addEventListener('pointerdown',outside,true))});
 draw()});
});
})();
