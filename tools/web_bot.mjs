// One page of the browser demo in a hidden Chrome: writes down everything it says, and the pictures per second all the way. Used by web_test.sh.
// node --experimental-websocket web_bot.mjs port url name maxSeconds cpuThrottle gpu|soft [last.png] [actions: wait=2 click=x,y key=Escape hold=w,2 tap=x,y drag=x,y,x2,y2,seconds (fingers) size=w,h shot=a.png js=code]
// gpu is what Chrome takes by itself (on a computer with two cards the weaker one); soft is a computer without any. The end of a test is a line with RESULT, or the last action.
import {spawn} from 'node:child_process'; import fs from 'node:fs'; import os from 'node:os'; import path from 'node:path';
const [,,port,url,name,max,thr,gpu,shot,...acts]=process.argv; const dir=fs.mkdtempSync(path.join(os.tmpdir(),'rwn-'));
const c=spawn(process.env.CHROME||'C:/Program Files/Google/Chrome/Application/chrome.exe',['--headless=new','--remote-debugging-port='+port,'--user-data-dir='+dir,'--no-first-run','--mute-audio',...(process.env.FREE?['--disable-frame-rate-limit','--disable-gpu-vsync']:[]),'--disable-background-timer-throttling','--disable-renderer-backgrounding','--autoplay-policy=no-user-gesture-required','--window-size=1280,960',...(gpu=='soft'?['--use-angle=swiftshader','--enable-unsafe-swiftshader']:['--use-angle=d3d11']),'about:blank'],{stdio:'ignore'});
const wait=ms=>new Promise(r=>setTimeout(r,ms)); let t; for(let i=0;i<80&&!t;i++){await wait(250);try{t=(await(await fetch(`http://127.0.0.1:${port}/json`)).json()).find(x=>x.type=='page')}catch{}}
fs.rmSync(name+".live",{force:true});const ws=new WebSocket(t.webSocketDebuggerUrl);await new Promise(r=>ws.onopen=r);let id=0,over=false,hung=false;const p={},log=[];const T0=Date.now();
const say=s=>{fs.appendFileSync(name+'.live',((Date.now()-T0)/1000).toFixed(0)+'s '+s+'\n');log.push(((Date.now()-T0)/1000).toFixed(0)+'s '+s);if(/RESULT/.test(s))over=true};
ws.onmessage=m=>{const d=JSON.parse(m.data);if(d.id)p[d.id]?.(d.result??d.error);else if(d.method=='Runtime.consoleAPICalled')say((d.params.type=='error'?'E ':'')+d.params.args.map(a=>a.value??a.description).join(' ').slice(0,300));else if(d.method=='Runtime.exceptionThrown')say('EXC '+JSON.stringify(d.params.exceptionDetails).slice(0,400));else if(d.method=='Inspector.targetCrashed'){say('CRASH');over=true}};
const send=(m,q={})=>new Promise(r=>{p[++id]=r;ws.send(JSON.stringify({id,method:m,params:q}))});
const ask=(m,q)=>Promise.race([send(m,q),wait(25000).then(()=>'silent')]); // a page that does not answer for 25 s hangs
await send('Runtime.enable');await send('Page.enable');await send('Inspector.enable');
await send('Page.addScriptToEvaluateOnNewDocument',{source:'window.__f=[];(function l(t){__f.push(t);requestAnimationFrame(l)})(0)'});
if(+thr>1)await send('Emulation.setCPUThrottlingRate',{rate:+thr});
const phone=process.env.PHONE&&process.env.PHONE.split('x').map(Number); // PHONE=844x390: a telephone with fingers
const size=(width,height)=>send('Emulation.setDeviceMetricsOverride',{width,height,deviceScaleFactor:2,mobile:true,screenOrientation:{type:width>height?'landscapePrimary':'portraitPrimary',angle:width>height?90:0}});
if(phone){await size(...phone);await send('Emulation.setTouchEmulationEnabled',{enabled:true,maxTouchPoints:5});await send('Emulation.setUserAgentOverride',{userAgent:'Mozilla/5.0 (Linux; Android 15; Pixel 9) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/143.0.0.0 Mobile Safari/537.36'})}
const finger=(type,pts)=>send('Input.dispatchTouchEvent',{type,touchPoints:pts.map(([x,y,id=0])=>({x,y,id}))});
await send('Page.navigate',{url}); let load=0;
while(!over&&!(acts.length&&load)&&Date.now()-T0<+max*1000){await wait(500);if(load&&await ask('Runtime.evaluate',{expression:'1'})=='silent'){say('FAIL HANG: the page does not answer');hung=true;over=true;break}if(!load){const r=await ask('Runtime.evaluate',{expression:"document.readyState!='complete'?'':getComputedStyle(document.getElementById('status')||document.body).visibility+'|'+!!document.getElementById('status')"});const v=r?.result?.value||'';if(v.startsWith('hidden')||v=='visible|false')load=(Date.now()-T0)/1000}}
const pic=async n=>fs.writeFileSync(n,Buffer.from((await send('Page.captureScreenshot',{format:'png'})).data,'base64'));
const key=(type,v)=>send('Input.dispatchKeyEvent',{type,key:v,code:v.length==1?'Key'+v.toUpperCase():v,windowsVirtualKeyCode:{Escape:27,Enter:13,ArrowDown:40,ArrowUp:38}[v]||v.toUpperCase().charCodeAt(0)});
for(const a of acts){const i=a.indexOf('='),k=a.slice(0,i),v=a.slice(i+1);
 if(k=='wait')await wait(+v*1000); if(k=='shot')await pic(v); if(k=='js')say('js '+v+' -> '+JSON.stringify((await send('Runtime.evaluate',{expression:v}))?.result?.value));
 if(k=='key'){await key('keyDown',v);await wait(60);await key('keyUp',v)} if(k=='hold'){const[q,s]=v.split(',');await key('keyDown',q);await wait(+s*1000);await key('keyUp',q)}
 if(k=='size')await size(...v.split(',').map(Number));
 if(k=='tap'){const q=v.split(',').map(Number);await finger('touchStart',[q]);await wait(90);await finger('touchEnd',[])}
 if(k=='drag'){const[x,y,X,Y,s]=v.split(',').map(Number);await finger('touchStart',[[x,y]]);const n=Math.max(2,s*30|0);for(let j=1;j<=n;j++){const u=Math.min(1,j/8);await finger('touchMove',[[x+(X-x)*u,y+(Y-y)*u]]);await wait(33)}await finger('touchEnd',[])}
 if(k=='click'){const[x,y]=v.split(',').map(Number);for(const type of['mouseMoved','mousePressed','mouseReleased'])await send('Input.dispatchMouseEvent',{type,x,y,button:type=='mouseMoved'?'none':'left',clickCount:1})}}
if(hung){fs.writeFileSync(name+'.log',log.join('\n'));console.log(`== ${path.basename(name)} HANG after ${((Date.now()-T0)/1000)|0}s | ${log.slice(-3).join(' / ')}`);if(process.env.KEEP)await wait(+process.env.KEEP*1000);c.kill();process.exit(1)}
if(shot)fs.writeFileSync(shot,Buffer.from((await send('Page.captureScreenshot',{format:'png'})).data,'base64'));
const r=await send('Runtime.evaluate',{expression:`(()=>{const f=__f.filter(t=>t>${load*1000}+1500);const b=[];for(let a=f[0];a+2000<f[f.length-1];a+=2000)b.push(f.filter(t=>t>=a&&t<a+2000).length/2);let h=0,l=0,w=[];for(let i=1;i<f.length;i++){const d=f[i]-f[i-1];if(d>100)h++;if(d>250)w.push((f[i]/1000).toFixed(1)+'s:'+(d|0));l=Math.max(l,d)}const s=[...b].sort((x,y)=>x-y);return 'min '+s[0]+' p10 '+s[s.length/10|0]+' median '+s[s.length/2|0]+' | hitches>100ms '+h+' longest '+(l|0)+' ms ['+w.join(' ')+'] | mem '+((performance.memory?.usedJSHeapSize||0)/1e6|0)})()`});
fs.writeFileSync(name+'.log',log.join('\n')); const bad=log.filter(l=>/FAIL|EXC|SCRIPT|CRASH|SHADER|E |Invalid|Parse/.test(l)&&!/WrongDocumentError|leaked at exit|was leaked|still in use at exit|exist at exit|E +at: /.test(l)); // left out: no mouse to catch in a hidden window; the bot leaves without tidying
 const seen={};bad.forEach(l=>{const k=l.replace(/^\d+s /,'');seen[k]=(seen[k]||0)+1});
console.log(`== ${path.basename(name)} x${thr} ${gpu} load ${load.toFixed(0)}s, ${((Date.now()-T0)/1000)|0}s ${over||acts.length?'':'NOT FINISHED '}| ${r?.result?.value} | ${log.filter(l=>/RESULT/.test(l)).join()}`);
Object.entries(seen).slice(0,8).forEach(([l,k])=>console.log('   ',k,l)); log.filter(l=>/web demo|js /.test(l)).forEach(l=>console.log('   ',l));
await Promise.race([send('Browser.close'),wait(1000)]);await wait(500);c.kill();try{fs.rmSync(dir,{recursive:true,force:true})}catch{}process.exit(0)
