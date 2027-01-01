// Chỉ đọc trang cảng, in nội dung trả lời. Không gửi gì.
const UA='Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';
const S='https://cangsaky.com.vn/';
(async()=>{
  const t=await (await fetch(S+'cdn-cgi/trace')).text(); console.log('NOI',(t.match(/^(loc|colo)=.*/gm)||[]).join(' '));
  for(let i=0;i<1;i++){
    const p=await fetch(S,{headers:{'user-agent':UA}}); const h=await p.text();
    const ck=p.headers.getSetCookie().map(c=>c.split(';')[0]).join('; ');
    const m=h.match(/fill_lich=1&all_route=([\d,]*)&check_security=(\w+)/)||[];
    const r=await fetch(`${S}index.php?language=vi&nv=muave&op=main&fill_lich=1&all_route=${m[1]}&check_security=${m[2]}`,{method:'POST',headers:{'user-agent':UA,cookie:ck,'x-requested-with':'XMLHttpRequest','content-type':'application/x-www-form-urlencoded'},body:'date=02%2F01%2F2027&route_id=0'});
    const b=await r.text(); let j={};try{j=JSON.parse(b)}catch{}
    const opts=[...h.matchAll(/<option[^>]*value="(\d+)"[^>]*>([^<]*(?:Sa K|Lý S)[^<]*)/g)].map(x=>x[1]+':'+x[2].trim());
    console.log('TRA',p.status,h.length,'tuyen',m[1]||'(trong)',[...new Set(opts)].join('|')||'(khong)','| post',r.status,b.length,'status',j.status,'chuyen',(b.match(/trip-card/g)||[]).length,'chu:',String(j.data??b).replace(/<[^>]+>/g,' ').replace(/\s+/g,' ').slice(0,160));
  }
  await xem();
})().catch(e=>console.log('LOI',e.message));

async function xem(){
  const pw=require('playwright');const b=await pw.chromium.launch({headless:true});
  for(let v=0;v<3;v++){
  const c=await b.newContext({viewport:{width:1200,height:900},locale:'vi-VN',timezoneId:'Asia/Ho_Chi_Minh',userAgent:UA});const page=await c.newPage();
  const in_=async r=>{if(!r.url().includes('fill_lich'))return;const t=await r.text().catch(()=>'?');let j={};try{j=JSON.parse(t)}catch{}
    console.log('DUYET',v,r.status(),'gui',r.request().postData(),'nhan',t.length,j.status,'chuyen',(t.match(/trip-card/g)||[]).length,(t.includes('trip-card')?'':String(j.data??t).replace(/<[^>]+>/g,' ').replace(/\s+/g,' ').slice(0,200)))};
  page.on('response',in_);
  await page.goto(S,{waitUntil:'domcontentloaded',timeout:60000});await page.waitForSelector('span.cal-video-49',{timeout:30000});await page.waitForTimeout(3000);
  for(const d of ['01/01/2027','02/01/2027']){await page.evaluate(d=>document.querySelector(`span.cal-video-49[data-href="${d}"]`)?.click(),d);await page.waitForTimeout(2000)}
  await c.close();}
  await b.close();
}
