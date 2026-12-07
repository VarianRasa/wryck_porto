import {spawn} from 'node:child_process';
import {mkdtemp,writeFile} from 'node:fs/promises';
import {tmpdir} from 'node:os';
import {join,dirname} from 'node:path';
import {fileURLToPath} from 'node:url';

const root=dirname(fileURLToPath(import.meta.url));
const profile=await mkdtemp(join(tmpdir(),'lando-liquid-observation-'));
const chrome=spawn('C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',[
  '--headless','--no-first-run','--no-default-browser-check','--remote-debugging-port=0',
  '--remote-debugging-address=127.0.0.1','--use-angle=swiftshader','--enable-unsafe-swiftshader',
  `--user-data-dir=${profile}`,'about:blank'
],{stdio:['ignore','ignore','pipe']});
let socket,seq=0;const pending=new Map();
const timeout=setTimeout(()=>{chrome.kill();process.exitCode=1;console.error('Observation timed out');},100000);
try{
  const endpoint=await new Promise((resolve,reject)=>{
    let text='';chrome.on('error',reject);
    chrome.stderr.on('data',chunk=>{text+=chunk;const match=text.match(/DevTools listening on (ws:\/\/[^\s]+)/);if(match)resolve(match[1]);});
  });
  socket=new WebSocket(endpoint);await new Promise((resolve,reject)=>{socket.onopen=resolve;socket.onerror=reject;});
  socket.onmessage=event=>{const message=JSON.parse(event.data);if(!message.id)return;const call=pending.get(message.id);if(!call)return;pending.delete(message.id);message.error?call.reject(new Error(JSON.stringify(message.error))):call.resolve(message.result);};
  const call=(method,params={},sessionId)=>new Promise((resolve,reject)=>{const id=++seq;pending.set(id,{resolve,reject});socket.send(JSON.stringify({id,method,params,...(sessionId?{sessionId}:{})}));});
  const {targetId}=await call('Target.createTarget',{url:'about:blank'});
  const {sessionId}=await call('Target.attachToTarget',{targetId,flatten:true});
  const send=(method,params)=>call(method,params,sessionId);
  const evaluate=async expression=>{const r=await send('Runtime.evaluate',{expression,awaitPromise:true,returnByValue:true});if(r.exceptionDetails)throw new Error(JSON.stringify(r.exceptionDetails));return r.result.value;};
  const wait=ms=>evaluate(`new Promise(resolve=>setTimeout(resolve,${ms}))`);
  await send('Page.enable');await send('Runtime.enable');await send('Page.bringToFront');
  await send('Emulation.setDeviceMetricsOverride',{width:1440,height:900,deviceScaleFactor:1,mobile:false});
  await send('Page.navigate',{url:'https://landonorris.com/'});
  await wait(14000);
  const observations=[];
  async function shot(name,label){
    const {data}=await send('Page.captureScreenshot',{format:'png',captureBeyondViewport:false});
    await writeFile(join(root,name),Buffer.from(data,'base64'));observations.push({file:name,label});
  }
  await shot('liquid-review-idle-a.png','Idle, pointer not moved into page');
  await wait(1400);
  await shot('liquid-review-idle-b.png','Same pointer, 1.4 seconds later');
  for(const [x,y] of [[250,350],[720,400],[1180,590]]){
    await send('Input.dispatchMouseEvent',{type:'mouseMoved',x,y});
    await wait(220);
    await shot(`liquid-review-pointer-${x}.png`,`Native pointer at ${x},${y}, after 220ms`);
  }
  await wait(1600);
  await shot('liquid-review-pointer-rest.png','Pointer stationary after 1.6 seconds');
  const metadata=await evaluate(`({url:location.href,title:document.title,canvases:[...document.querySelectorAll('canvas')].map(c=>({width:c.width,height:c.height})),resources:performance.getEntriesByType('resource').map(r=>r.name).filter(name=>/glb|depth|normal|diffuse|\\.hdr|lando-by/.test(name))})`);
  await writeFile(join(root,'liquid-review-observations.json'),JSON.stringify({date:'2026-10-27',viewport:[1440,900],observations,metadata},null,2)+'\n');
  console.log(JSON.stringify({observations,metadata},null,2));
  await call('Browser.close');
}catch(error){console.error(error);process.exitCode=1;}
finally{clearTimeout(timeout);if(socket)socket.close();chrome.kill();}
