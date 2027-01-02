import {spawn} from 'child_process'; import fs from 'fs';
// see tools/live.sh
const [,,chrome,dir,url,home]=process.argv, sl=ms=>new Promise(r=>setTimeout(r,ms));
const c=spawn(chrome,['--headless=new','--remote-debugging-port=9377','--user-data-dir='+home,'--window-size=1280,960','--use-angle=d3d11','--enable-gpu',url]);
let t; for(let i=0;i<40&&!t;i++){await sl(300); try{t=(await (await fetch('http://127.0.0.1:9377/json')).json()).find(x=>x.type=='page')}catch{}}
const w=new WebSocket(t.webSocketDebuggerUrl); await new Promise(r=>w.onopen=r); let id=0; const P={};
w.onmessage=m=>{m=JSON.parse(m.data); if(m.id)P[m.id]?.(m.result); else if(m.method=='Runtime.consoleAPICalled'){const s=m.params.args.map(a=>a.value).join(' '); if(/ERROR/.test(s))console.log(s.slice(0,200))}};
const q=(method,params={})=>new Promise(r=>{P[++id]=r; w.send(JSON.stringify({id,method,params}))});
await q('Runtime.enable'); 
const shot=async n=>fs.writeFileSync(`${dir}/live_${n}.png`,Buffer.from((await q('Page.captureScreenshot',{format:'png'})).data,'base64'));
const key=async(k,c)=>{for(const type of ['keyDown','keyUp']){await q('Input.dispatchKeyEvent',{type,key:k,code:k,windowsVirtualKeyCode:c}); await sl(120)}};
for(let i=0;i<50;i++){await sl(2000); const r=await q('Runtime.evaluate',{expression:"getComputedStyle(document.getElementById('status')||document.body).display+'|'+!!document.getElementById('status')"}); if(/^none|false$/.test(r.result.value))break}
await sl(9000); await shot(1);
await key('Enter',13); await sl(2500); await shot(2);
await key('ArrowDown',40); await key('ArrowDown',40); await sl(500); await key('Enter',13); await sl(2500); await shot(3);
w.close(); c.kill();
