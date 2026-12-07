import {spawn} from 'node:child_process';
import {mkdtemp, writeFile} from 'node:fs/promises';
import {tmpdir} from 'node:os';
import {join, dirname} from 'node:path';
import {fileURLToPath} from 'node:url';

const root = dirname(fileURLToPath(import.meta.url));
const origin = process.env.PORTRAIT_STUDY_ORIGIN || 'http://127.0.0.1:8766';
if (new URL(origin).hostname !== '127.0.0.1') throw new Error('Local loopback origin required.');
const profile = await mkdtemp(join(tmpdir(), 'wryck-depth-check-'));
const chrome = spawn(process.env.CHROME_PATH || 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe', [
  '--headless', '--no-first-run', '--no-default-browser-check',
  '--remote-debugging-port=0', '--remote-debugging-address=127.0.0.1',
  '--use-angle=swiftshader', '--enable-unsafe-swiftshader',
  `--user-data-dir=${profile}`, 'about:blank',
], {stdio:['ignore','ignore','pipe']});
let socket, sequence = 0;
const waiting = new Map(), exceptions = [], consoleErrors = [], networkErrors = [];
const timeout = setTimeout(() => { chrome.kill(); console.error('Browser verification timed out.'); process.exitCode = 1; }, 110000);
try {
  const endpoint = await new Promise((resolve, reject) => {
    let log = '';
    chrome.on('error', reject);
    chrome.stderr.on('data', chunk => {
      log += chunk.toString();
      const match = log.match(/DevTools listening on (ws:\/\/[^\s]+)/);
      if (match) resolve(match[1]);
    });
    chrome.on('exit', code => reject(new Error(`Chrome exited early: ${code}`)));
  });
  socket = new WebSocket(endpoint);
  await new Promise((resolve, reject) => {socket.onopen = resolve; socket.onerror = reject;});
  socket.onmessage = event => {
    const message = JSON.parse(event.data);
    if (message.id) {
      const pending = waiting.get(message.id);
      if (pending) {waiting.delete(message.id); message.error ? pending.reject(new Error(JSON.stringify(message.error))) : pending.resolve(message.result);}
    } else if (message.method === 'Runtime.exceptionThrown') exceptions.push(message.params.exceptionDetails);
    else if (message.method === 'Runtime.consoleAPICalled' && message.params.type === 'error') consoleErrors.push(message.params.args);
    else if (message.method === 'Network.responseReceived' && message.params.response.status >= 400) networkErrors.push({url:message.params.response.url,status:message.params.response.status});
  };
  const command = (method, params = {}, sessionId) => new Promise((resolve, reject) => {
    const id = ++sequence;
    waiting.set(id,{resolve,reject});
    socket.send(JSON.stringify({id,method,params,...(sessionId ? {sessionId} : {})}));
  });
  const {targetId} = await command('Target.createTarget',{url:'about:blank'});
  const {sessionId} = await command('Target.attachToTarget',{targetId,flatten:true});
  const send = (method, params) => command(method,params,sessionId);
  const evaluate = async expression => {
    const response = await send('Runtime.evaluate',{expression,awaitPromise:true,returnByValue:true});
    if (response.exceptionDetails) throw new Error(JSON.stringify(response.exceptionDetails));
    return response.result.value;
  };
  await send('Page.enable');
  await send('Runtime.enable');
  await send('Network.enable');
  await send('Page.bringToFront');
  await send('Emulation.setFocusEmulationEnabled',{enabled:true});
  await send('Emulation.setDeviceMetricsOverride',{width:1600,height:1000,deviceScaleFactor:1,mobile:false});
  await send('Page.navigate',{url:`${origin}/depth-study/verify.html`});
  const results = await evaluate(`new Promise(resolve => {
    const timer = setInterval(() => {
      const output = document.querySelector('#results');
      if(output?.dataset.complete === 'true') {clearInterval(timer); resolve(JSON.parse(output.textContent));}
    },100);
  })`);
  async function navigate(query = '', width = 1440, height = 900) {
    await send('Emulation.setDeviceMetricsOverride',{width,height,deviceScaleFactor:1,mobile:false});
    const token = String(Date.now()) + String(sequence);
    const {identifier} = await send('Page.addScriptToEvaluateOnNewDocument',{source:`window.__captureToken=${JSON.stringify(token)}`});
    await send('Page.navigate',{url:`${origin}/depth-study/${query}`});
    for(let index=0;index<160;index++) {
      try {
        const renderer = await evaluate(`window.__captureToken === ${JSON.stringify(token)} && document.readyState==='complete' && document.querySelector('.stage')?.dataset.renderer`);
        if(renderer && renderer !== 'loading') {
          await send('Page.removeScriptToEvaluateOnNewDocument',{identifier});
          return renderer;
        }
      } catch(error) {
        if(!/context|navigat/i.test(error.message)) throw error;
      }
      await new Promise(resolve=>setTimeout(resolve,50));
    }
    throw new Error('Study navigation did not reach a stable renderer.');
  }
  async function screenshot(name) {
    const {data} = await send('Page.captureScreenshot',{format:'png',captureBeyondViewport:false});
    await writeFile(join(root,name.replace('preview-','sunglasses-v2-')),Buffer.from(data,'base64'));
  }
  await navigate();
  await screenshot('preview-desktop.png');
  await send('Input.dispatchMouseEvent',{type:'mouseMoved',x:1200,y:340});
  await evaluate('new Promise(resolve=>setTimeout(resolve,700))');
  await screenshot('preview-pose-right.png');
  const right = await evaluate(`document.querySelector('.stage').dataset.pose`);
  await send('Input.dispatchMouseEvent',{type:'mouseMoved',x:220,y:340});
  await evaluate('new Promise(resolve=>setTimeout(resolve,700))');
  await screenshot('preview-pose-left.png');
  const left = await evaluate(`document.querySelector('.stage').dataset.pose`);
  results.push({name:'Native pointer input changes pose in both directions',pass:Number(right.split(',')[0])>0 && Number(left.split(',')[0])<0,details:{right,left}});
  const face = await evaluate(`(()=>{const rect=document.querySelector('.subject').getBoundingClientRect();return {x:rect.left+rect.width*.5,y:rect.top+rect.height*.39}})()`);
  await send('Input.dispatchMouseEvent',{type:'mouseMoved',...face});
  await evaluate('new Promise(resolve=>setTimeout(resolve,900))');
  results.push({name:'Native face hover reveals sunglasses',pass:await evaluate(`document.querySelector('.stage').dataset.accessory==='true'`)});
  await screenshot('preview-hover-glasses.png');
  const composite = await evaluate(`(()=>{const output=document.createElement('canvas');output.width=1086;output.height=1448;const context=output.getContext('2d');context.drawImage(document.querySelector('#photo'),0,0);context.drawImage(document.querySelector('#accessory'),0,0);return output.toDataURL('image/png').split(',')[1]})()`);
  await writeFile(join(root,'portrait-sunglasses-v2.png'),Buffer.from(composite,'base64'));
  await send('Input.dispatchMouseEvent',{type:'mouseMoved',x:720,y:30});
  await evaluate('new Promise(resolve=>setTimeout(resolve,800))');
  results.push({name:'Native pointer exit removes sunglasses',pass:await evaluate(`document.querySelector('.stage').dataset.accessory==='false'`)});
  await evaluate(`document.querySelector('#theme').click()`);
  await screenshot('preview-dark.png');
  await navigate('',390,844);
  await screenshot('preview-mobile.png');
  await evaluate(`document.querySelector('#glasses-toggle').click()`);
  await evaluate('new Promise(resolve=>setTimeout(resolve,900))');
  await screenshot('preview-mobile-glasses.png');
  results.push({name:'Mobile button pins glasses without scroll lock',pass:await evaluate(`document.querySelector('.stage').dataset.accessory==='true' && getComputedStyle(document.querySelector('.stage')).touchAction==='pan-y'`)});
  await evaluate(`document.querySelector('#theme').click()`);
  await screenshot('preview-mobile-dark.png');
  await send('Emulation.setEmulatedMedia',{features:[{name:'prefers-reduced-motion',value:'reduce'}]});
  const reducedRenderer = await navigate();
  const reducedNative = await evaluate(`matchMedia('(prefers-reduced-motion: reduce)').matches && document.querySelector('#demo').disabled`);
  results.push({name:'Native reduced-motion media emulation uses static image',pass:reducedRenderer==='static' && reducedNative});
  await screenshot('preview-static-fallback.png');
  await evaluate(`document.querySelector('#glasses-toggle').click()`);
  results.push({name:'Native reduced motion switches glasses without transition',pass:await evaluate(`document.querySelector('.stage').dataset.accessory==='true' && getComputedStyle(document.querySelector('#accessory')).opacity==='1' && getComputedStyle(document.querySelector('#accessory')).transitionDuration==='0s'`)});
  await screenshot('preview-reduced-glasses.png');
  await send('Emulation.setEmulatedMedia',{features:[{name:'prefers-reduced-motion',value:'no-preference'}]});
  await navigate();
  const tabOrder = [];
  for(let index=0;index<5;index++) {
    await send('Input.dispatchKeyEvent',{type:'keyDown',key:'Tab',code:'Tab',windowsVirtualKeyCode:9});
    await send('Input.dispatchKeyEvent',{type:'keyUp',key:'Tab',code:'Tab',windowsVirtualKeyCode:9});
    tabOrder.push(await evaluate(`({tag:document.activeElement.tagName,id:document.activeElement.id,href:document.activeElement.getAttribute('href'),outline:getComputedStyle(document.activeElement).outlineStyle})`));
  }
  results.push({name:'Native Tab reaches identity, theme, motion, portrait and demo with focus outline',pass:tabOrder.map(item=>item.id || item.href).join(',')==='#portrait,theme,motion,portrait,demo' && tabOrder.every(item=>item.outline==='solid'),details:tabOrder});
  await evaluate(`window.__keyEvents=[];['keydown','keypress','keyup','click'].forEach(type=>document.querySelector('#demo').addEventListener(type,event=>window.__keyEvents.push({type:event.type,key:event.key,trusted:event.isTrusted})))`);
  await send('Input.dispatchKeyEvent',{type:'keyDown',key:'Enter',code:'Enter',text:'\r',unmodifiedText:'\r',windowsVirtualKeyCode:13,nativeVirtualKeyCode:13});
  await send('Input.dispatchKeyEvent',{type:'keyUp',key:'Enter',code:'Enter',windowsVirtualKeyCode:13});
  await evaluate('new Promise(resolve=>setTimeout(resolve,300))');
  results.push({name:'Native Enter starts demo',pass:await evaluate(`document.querySelector('#demo').getAttribute('aria-pressed')==='true'`),details:await evaluate(`({events:window.__keyEvents,hidden:document.hidden,active:document.activeElement.id,renderer:document.querySelector('.stage').dataset.renderer,disabled:document.querySelector('#demo').disabled})`)});
  await evaluate(`document.querySelector('#demo').click()`);
  await send('Input.dispatchKeyEvent',{type:'keyDown',key:'Tab',code:'Tab',windowsVirtualKeyCode:9});
  await send('Input.dispatchKeyEvent',{type:'keyUp',key:'Tab',code:'Tab',windowsVirtualKeyCode:9});
  await send('Input.dispatchKeyEvent',{type:'keyDown',key:'Enter',code:'Enter',text:'\r',unmodifiedText:'\r',windowsVirtualKeyCode:13,nativeVirtualKeyCode:13});
  await send('Input.dispatchKeyEvent',{type:'keyUp',key:'Enter',code:'Enter',windowsVirtualKeyCode:13});
  results.push({name:'Native Tab and Enter operate glasses control',pass:await evaluate(`document.activeElement.id==='glasses-toggle' && document.querySelector('#glasses-toggle').getAttribute('aria-pressed')==='true'`)});
  await send('Input.dispatchKeyEvent',{type:'keyDown',key:' ',code:'Space',text:' ',unmodifiedText:' ',windowsVirtualKeyCode:32});
  await send('Input.dispatchKeyEvent',{type:'keyUp',key:' ',code:'Space',windowsVirtualKeyCode:32});
  results.push({name:'Native Space removes pinned glasses',pass:await evaluate(`document.querySelector('#glasses-toggle').getAttribute('aria-pressed')==='false'`)});
  await evaluate(`document.querySelector('.explanation a').click()`);
  await evaluate('new Promise(resolve=>setTimeout(resolve,200))');
  results.push({name:'Depth-map link opens actual SVG',pass:await evaluate(`location.pathname.endsWith('/depth-map.svg') && Boolean(document.querySelector('svg'))`)});
  await navigate();
  await evaluate(`window.scrollTo(0,document.body.scrollHeight);document.querySelector('footer a').click()`);
  results.push({name:'Back-to-portrait link navigates to real section',pass:await evaluate(`location.hash==='#portrait' && Math.abs(document.querySelector('.stage').getBoundingClientRect().top)<5`)});
  results.push({name:'No uncaught JavaScript exceptions',pass:exceptions.length===0,details:exceptions});
  results.push({name:'No console.error calls',pass:consoleErrors.length===0,details:consoleErrors});
  results.push({name:'Only intentional missing-media or SVG favicon HTTP errors',pass:networkErrors.every(entry=>/missing-(depth|portrait|accessory)\.(svg|png)$|\/favicon\.ico$/.test(new URL(entry.url).pathname)),details:networkErrors});
  const report = {date:'2026-10-27',browser:'Local Chrome, headless SwiftShader; CDP native input/media emulation',passed:results.filter(result=>result.pass).length,failed:results.filter(result=>!result.pass).length,results};
  await writeFile(join(root,'verification-sunglasses-v2.json'),JSON.stringify(report,null,2)+'\n');
  console.log(JSON.stringify(report,null,2));
  process.exitCode = report.failed ? 1 : 0;
  await command('Browser.close');
} catch(error) {
  console.error(error);
  process.exitCode=1;
} finally {
  clearTimeout(timeout);
  if(socket) socket.close();
  chrome.kill();
}
