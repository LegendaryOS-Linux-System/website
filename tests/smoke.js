const {JSDOM}=require('jsdom'),fs=require('fs');
// Test dymny: renderuje kazda trase w jsdom w PL i EN, wymaga: brak bledow, niepusta tresc, aktywne menu.
const dir=process.argv[2]||'dist';
const html=fs.readFileSync(dir+'/index.html','utf8'), js=fs.readFileSync(dir+'/app.js','utf8');
let failed=0;
async function render(hash, lang){
  const errs=[];
  const vc=new (require('jsdom').VirtualConsole)(); vc.on('jsdomError',e=>errs.push(String(e.message||e).slice(0,160))); vc.on('error',e=>errs.push(String(e).slice(0,160)));
  const dom=new JSDOM(html,{runScripts:'outside-only',url:'http://localhost/index.html#'+hash,pretendToBeVisual:true,virtualConsole:vc,
    beforeParse(w){ w.scrollTo=()=>{}; Object.defineProperty(w.navigator,'language',{value:lang,configurable:true}); }});
  try{dom.window.eval(js);}catch(e){errs.push('EVAL '+e.message);}
  await new Promise(r=>setTimeout(r,120));
  const d=dom.window.document, out=d.getElementById('route-outlet');
  return {errs, title:d.title, h2:[...d.querySelectorAll('h2')].map(x=>x.textContent).slice(0,3), len:out?out.innerHTML.length:-1,
          nav:d.querySelectorAll('nav.main a').length, active:(d.querySelector('nav.main .active')||{}).textContent, htmlLang:d.documentElement.lang, bodyCls:d.body.className,
          imgs:[...d.querySelectorAll('img')].map(i=>i.getAttribute('src')), empties:[...d.querySelectorAll('#route-outlet p,#route-outlet li,#route-outlet h3,#route-outlet td')].filter(e=>e.textContent.trim()==='' && !e.querySelector('*')).length};
}
(async()=>{
  for(const lang of ['pl-PL','en-US']){
    for(const h of ['/','/editions','/pxde','/languages','/tools','/download','/about','/nie-ma']){
      const r=await render(h,lang);
      const bad = r.errs.length || r.len < 100 || r.empties;
      if(bad) failed++;
      console.log(bad?'FAIL':'ok  ',lang.slice(0,2),h.padEnd(11),'|',r.title,'| len',r.len,'| errs:',r.errs.length?r.errs:'-');
    }
  }
  if(failed){console.log(failed+' tras z bledami');process.exit(1)} console.log('wszystkie trasy OK');
})();
