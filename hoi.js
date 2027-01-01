// Chỉ đọc trang cảng, in nội dung trả lời. Không gửi gì.
const UA='Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';
const S='https://cangsaky.com.vn/';
(async()=>{
  const t=await (await fetch(S+'cdn-cgi/trace')).text(); console.log('NOI',(t.match(/^(loc|colo)=.*/gm)||[]).join(' '));
  for(let i=0;i<2;i++){
    const p=await fetch(S,{headers:{'user-agent':UA}}); const h=await p.text();
    const ck=p.headers.getSetCookie().map(c=>c.split(';')[0]).join('; ');
    const m=h.match(/fill_lich=1&all_route=([\d,]*)&check_security=(\w+)/)||[];
    const r=await fetch(`${S}index.php?language=vi&nv=muave&op=main&fill_lich=1&all_route=${m[1]}&check_security=${m[2]}`,{method:'POST',headers:{'user-agent':UA,cookie:ck,'x-requested-with':'XMLHttpRequest','content-type':'application/x-www-form-urlencoded'},body:'date=02%2F01%2F2027&route_id=0'});
    const b=await r.text(); let j={};try{j=JSON.parse(b)}catch{}
    const opts=[...h.matchAll(/<option[^>]*value="(\d+)"[^>]*>([^<]*(?:Sa K|Lý S)[^<]*)/g)].map(x=>x[1]+':'+x[2].trim());
    console.log('TRA',p.status,h.length,'tuyen',m[1]||'(trong)',[...new Set(opts)].join('|')||'(khong)','| post',r.status,b.length,'status',j.status,'chuyen',(b.match(/trip-card/g)||[]).length,'chu:',String(j.data??b).replace(/<[^>]+>/g,' ').replace(/\s+/g,' ').slice(0,160));
  }
})().catch(e=>console.log('LOI',e.message));
