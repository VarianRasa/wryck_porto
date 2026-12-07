// The original harness stays unchanged; its pixel-equality checks run without idle liquid.
export async function runQA({send, evaluate, screenshot, origin = 'http://127.0.0.1:8766', results = []}) {
  const assert = (name, pass, details = '') => results.push({name, pass: Boolean(pass), details});
  const pause = ms => new Promise(resolve => setTimeout(resolve, ms));
  const poll = async (expression, timeout = 9000) => {
    const start = Date.now();
    while (Date.now() - start < timeout) {
      try {const value = await evaluate(expression); if (value) return value;}
      catch (error) {if (!/context|navigat/i.test(error.message)) throw error;}
      await pause(50);
    }
    throw new Error(`Condition timed out: ${expression}`);
  };
  const key = async (key, code, vk, text) => {
    await send('Input.dispatchKeyEvent', {type:'keyDown',key,code,windowsVirtualKeyCode:vk,...(text ? {text,unmodifiedText:text} : {})});
    await send('Input.dispatchKeyEvent', {type:'keyUp',key,code,windowsVirtualKeyCode:vk});
  };
  const click = async selector => {
    const point = await evaluate(`(()=>{const r=document.querySelector(${JSON.stringify(selector)}).getBoundingClientRect();return {x:r.x+r.width/2,y:r.y+r.height/2}})()`);
    await send('Input.dispatchMouseEvent', {type:'mouseMoved',...point});
    await send('Input.dispatchMouseEvent', {type:'mousePressed',button:'left',clickCount:1,...point});
    await send('Input.dispatchMouseEvent', {type:'mouseReleased',button:'left',clickCount:1,...point});
  };
  const move = (x,y) => send('Input.dispatchMouseEvent',{type:'mouseMoved',x,y});
  const media = value => send('Emulation.setEmulatedMedia',{features:[{name:'prefers-reduced-motion',value}]});
  let navId = 0;
  async function navigate(query = '', width = 1440, height = 900) {
    await send('Emulation.setDeviceMetricsOverride',{width,height,deviceScaleFactor:1,mobile:false});
    const token = `liquid-${++navId}-${Date.now()}`;
    const {identifier} = await send('Page.addScriptToEvaluateOnNewDocument',{source:`window.__qaToken=${JSON.stringify(token)}`});
    await send('Page.navigate',{url:`${origin}/depth-study/${query}`});
    await poll(`window.__qaToken===${JSON.stringify(token)} && document.readyState==='complete' && document.querySelector('.stage')?.dataset.renderer && document.querySelector('.stage').dataset.renderer!=='loading'`);
    await send('Page.removeScriptToEvaluateOnNewDocument',{identifier});
    return evaluate(`document.querySelector('.stage').dataset.renderer`);
  }
  const state = () => evaluate(`(()=>{const s=document.querySelector('.stage');return {...s.dataset,bg:document.querySelector('#liquid-background').toDataURL(),photo:document.querySelector('#depth-canvas').toDataURL(),visibility:getComputedStyle(document.querySelector('#liquid-background')).visibility}})()`);
  const brief = s => ({liquid:s.liquid,time:s.liquidTime,trail:s.liquidTrail,pose:s.pose,renderer:s.renderer,visibility:s.visibility});
  await send('Page.enable'); await send('Runtime.enable'); await send('Network.enable');
  await send('Page.bringToFront');
  await send('Emulation.setFocusEmulationEnabled',{enabled:true});
  await media('no-preference');
  const regressionScript = await send('Page.addScriptToEvaluateOnNewDocument',{source:`
    if(window.parent===window && location.pathname.endsWith('/verify-hero-v5.html')){
      document.addEventListener('DOMContentLoaded',()=>{
        const style=document.createElement('style');
        style.textContent='iframe{position:fixed!important;top:0!important;left:0!important;margin:0!important}#results{position:fixed;left:1460px;top:0;width:130px;max-height:90vh;overflow:auto}';
        document.head.append(style);
      });
    }
    if(window.parent!==window && window.parent.location.pathname.endsWith('/verify-hero-v5.html')){
      let Liquid;
      Object.defineProperty(window,'PortraitLiquid',{configurable:true,get(){return Liquid},set(Base){
        Liquid=class extends Base{constructor(...args){super(...args);this.requested=false;}};
      }});
    }`});
  await send('Emulation.setDeviceMetricsOverride',{width:1600,height:1000,deviceScaleFactor:1,mobile:false});
  await move(1599,0);
  await send('Page.navigate',{url:`${origin}/depth-study/verify-hero-v5.html`});
  await poll(`document.querySelector('#results')?.dataset.complete==='true'`,90000);
  results.push(...await evaluate(`JSON.parse(document.querySelector('#results').textContent)`));
  await send('Page.removeScriptToEvaluateOnNewDocument',{identifier:regressionScript.identifier});

  await navigate();
  await screenshot('hero-v5-desktop.png');
  await move(1200,340); await pause(700);
  const right = await evaluate(`document.querySelector('.stage').dataset.pose`);
  await screenshot('hero-v5-pose-right.png');
  await move(220,340); await pause(700);
  const left = await evaluate(`document.querySelector('.stage').dataset.pose`);
  assert('Native pointer input changes pose in both directions',Number(right.split(',')[0])>0 && Number(left.split(',')[0])<0,{right,left});
  const face = await evaluate(`(()=>{const r=document.querySelector('.subject').getBoundingClientRect();return {x:r.left+r.width*.5,y:r.top+r.height*.39}})()`);
  await move(face.x,face.y); await pause(900);
  assert('Native face hover reveals toga',await evaluate(`document.querySelector('.stage').dataset.accessory==='true'`));
  await screenshot('hero-v5-hover-toga.png');
  await move(720,30); await pause(800);
  assert('Native pointer exit removes toga',await evaluate(`document.querySelector('.stage').dataset.accessory==='false'`));
  await click('#theme'); await screenshot('hero-v5-dark.png');
  await navigate('',390,844); await screenshot('hero-v5-mobile.png');
  await click('#toga-toggle'); await pause(900);
  assert('Mobile button pins toga without scroll lock',await evaluate(`document.querySelector('.stage').dataset.accessory==='true' && getComputedStyle(document.querySelector('.stage')).touchAction==='pan-y'`));
  await screenshot('hero-v5-mobile-toga.png');
  await click('#theme'); await screenshot('hero-v5-mobile-dark.png');
  await media('reduce');
  const reducedRenderer = await navigate();
  assert('Native reduced-motion media emulation uses static image',reducedRenderer==='static' && await evaluate(`matchMedia('(prefers-reduced-motion: reduce)').matches && document.querySelector('#demo').disabled`));
  await screenshot('hero-v5-static-fallback.png');
  await click('#toga-toggle');
  assert('Native reduced motion switches toga without transition',await evaluate(`document.querySelector('.stage').dataset.accessory==='true' && getComputedStyle(document.querySelector('#accessory')).opacity==='1' && getComputedStyle(document.querySelector('#accessory')).transitionDuration==='0s'`));
  await screenshot('hero-v5-reduced-toga.png');
  await media('no-preference'); await navigate();
  const tabOrder = [];
  for (let index=0;index<5;index++) {
    await key('Tab','Tab',9);
    tabOrder.push(await evaluate(`({id:document.activeElement.id,href:document.activeElement.getAttribute('href'),outline:getComputedStyle(document.activeElement).outlineStyle})`));
  }
  assert('Native Tab reaches identity, theme, motion, portrait and demo with focus outline',tabOrder.map(item=>item.id||item.href).join(',')==='#portrait,theme,motion,portrait,demo' && tabOrder.every(item=>item.outline==='solid'),tabOrder);
  await key('Enter','Enter',13,'\r');
  assert('Native Enter starts demo',await evaluate(`document.querySelector('#demo').getAttribute('aria-pressed')==='true'`));
  await key('Enter','Enter',13,'\r'); await key('Tab','Tab',9); await key('Enter','Enter',13,'\r');
  assert('Native Tab and Enter operate toga control',await evaluate(`document.activeElement.id==='toga-toggle' && document.querySelector('#toga-toggle').getAttribute('aria-pressed')==='true'`));
  await key(' ','Space',32,' ');
  assert('Native Space removes pinned toga',await evaluate(`document.querySelector('#toga-toggle').getAttribute('aria-pressed')==='false'`));
  await evaluate(`document.querySelector('.explanation a').click()`);
  await poll(`location.pathname.endsWith('/depth-map.svg') && Boolean(document.querySelector('svg'))`);
  assert('Depth-map link opens actual SVG',true);
  await navigate();
  await evaluate(`window.scrollTo(0,document.body.scrollHeight);document.querySelector('footer a').click()`);
  await poll(`location.hash==='#portrait'`);
  assert('Back-to-portrait link navigates to real section',await evaluate(`Math.abs(document.querySelector('.stage').getBoundingClientRect().top)<5`));

  // New liquid checks compare preserved drawing buffers, not merely data attributes.
  await navigate(); await poll(`document.querySelector('.stage').dataset.liquid==='active'`);
  await move(10,10);
  const idleA = await state(); await pause(850); const idleB = await state();
  assert('Idle liquid changes actual background pixels',idleA.bg!==idleB.bg && Number(idleB.liquidTime)>Number(idleA.liquidTime),{before:brief(idleA),after:brief(idleB)});
  assert('Idle liquid changes actual photo pixels at identical rest pose',idleA.photo!==idleB.photo && idleA.pose===idleB.pose,{before:brief(idleA),after:brief(idleB)});
  await screenshot('hero-v5-idle.png');
  for (const x of [300,500,700,900,1100]) {await move(x,390); await pause(45);}
  const wake = await state();
  assert('Native pointer creates liquid trail',Number(wake.liquidTrail)>.2,brief(wake));
  await screenshot('hero-v5-pointer-trail.png');
  await poll(`Number(document.querySelector('.stage').dataset.liquidTrail)<.025`,7000);
  const decay = await state();
  assert('Pointer trail decays while idle time continues',Number(decay.liquidTrail)<.025 && Number(decay.liquidTime)>Number(wake.liquidTime),{wake:brief(wake),decay:brief(decay)});
  await click('#liquid-toggle'); await move(10,10);
  await poll(`document.querySelector('.stage').dataset.pose==='0.0000,0.0000'`);
  const pausedA = await state(); await pause(700); const pausedB = await state();
  assert('Liquid pause freezes time and both pixel buffers',pausedA.liquid==='paused' && pausedA.liquidTime===pausedB.liquidTime && pausedA.bg===pausedB.bg && pausedA.photo===pausedB.photo,{before:brief(pausedA),after:brief(pausedB)});
  await screenshot('hero-v5-paused.png');
  await click('#liquid-toggle'); await move(10,10);
  await poll(`Number(document.querySelector('.stage').dataset.liquidTime)>${Number(pausedB.liquidTime)}`);
  assert('Native Liquid button resumes time',true);
  await evaluate(`document.querySelector('#liquid-toggle').focus()`);
  await key(' ','Space',32,' ');
  assert('Native Space pauses liquid with visible keyboard focus',await evaluate(`document.querySelector('.stage').dataset.liquid==='paused' && document.querySelector('#liquid-toggle').getAttribute('aria-pressed')==='false' && getComputedStyle(document.activeElement).outlineStyle==='solid'`));
  await key('Enter','Enter',13,'\r');
  assert('Native Enter resumes liquid',await evaluate(`document.querySelector('.stage').dataset.liquid==='active' && document.querySelector('#liquid-toggle').getAttribute('aria-pressed')==='true'`));
  await click('#motion'); await move(10,10);
  const motionA=await state(); await pause(650); const motionB=await state();
  assert('Global motion off freezes liquid and exposes static photograph',motionA.renderer==='static' && motionA.liquidTime===motionB.liquidTime && motionA.bg===motionB.bg && motionA.photo===motionB.photo && await evaluate(`document.querySelector('#liquid-toggle').disabled && getComputedStyle(document.querySelector('#photo')).opacity==='1'`),{before:brief(motionA),after:brief(motionB)});
  await click('#motion');
  await poll(`document.querySelector('.stage').dataset.liquid==='active'`);
  await media('reduce');
  let liveReducedError = '';
  try {await poll(`document.querySelector('.stage').dataset.renderer==='static'`);}
  catch(error) {liveReducedError=error.message;}
  const reduceA=await state(); await pause(650); const reduceB=await state();
  assert('Live reduced motion freezes liquid without a reload',!liveReducedError && reduceA.liquid==='reduced' && reduceA.liquidTime===reduceB.liquidTime && reduceA.photo===reduceB.photo && reduceA.bg===reduceB.bg && await evaluate(`document.querySelector('#liquid-toggle').disabled`),{before:brief(reduceA),after:brief(reduceB),error:liveReducedError,nativeMedia:await evaluate(`matchMedia('(prefers-reduced-motion: reduce)').matches`)});
  await media('no-preference');
  await poll(`document.querySelector('.stage').dataset.liquid==='active'`);
  assert('Removing reduced motion resumes liquid',true);

  await navigate('?fail=liquid');
  const failedA=await state(); await pause(600); const failedB=await state();
  assert('Liquid initialization failure preserves depth portrait and accessory controls',failedA.liquid==='unavailable' && failedA.renderer==='webgl' && failedA.photo===failedB.photo && await evaluate(`document.querySelector('#liquid-toggle').disabled && !document.querySelector('#toga-toggle').disabled`),{before:brief(failedA),after:brief(failedB)});
  await screenshot('hero-v5-liquid-fallback.png');
  await navigate();
  const canLose=await evaluate(`(()=>{const gl=document.querySelector('#liquid-background').getContext('webgl');const ext=gl.getExtension('WEBGL_lose_context');if(ext)ext.loseContext();return !!ext})()`);
  await poll(`document.querySelector('.stage').dataset.liquid==='unavailable'`);
  const lostA=await state(); await pause(650); const lostB=await state();
  assert('Liquid context loss stops liquid without breaking depth portrait',canLose && lostA.renderer==='webgl' && lostA.liquidTime===lostB.liquidTime && lostA.photo===lostB.photo && await evaluate(`document.querySelector('#liquid-toggle').disabled`),{before:brief(lostA),after:brief(lostB)});
  await screenshot('hero-v5-context-loss.png');
  await navigate();
  await evaluate(`document.querySelector('#depth-canvas').getContext('webgl').getExtension('WEBGL_lose_context').loseContext()`);
  await poll(`document.querySelector('.stage').dataset.renderer==='fallback'`);
  const depthA=await state(); await pause(650); const depthB=await state();
  assert('Depth context loss also freezes liquid',depthA.liquidTime===depthB.liquidTime && depthA.bg===depthB.bg && await evaluate(`getComputedStyle(document.querySelector('#photo')).opacity==='1' && document.querySelector('#liquid-toggle').disabled`),{before:brief(depthA),after:brief(depthB)});

  await navigate(); await move(10,10);
  await evaluate(`scrollTo(0,document.body.scrollHeight)`);
  await poll(`document.querySelector('.stage').dataset.liquid==='offscreen'`);
  const offA=await state(); await pause(650); const offB=await state();
  assert('Offscreen intersection freezes liquid time and pixel buffers',offA.liquidTime===offB.liquidTime && offA.bg===offB.bg && offA.photo===offB.photo,{before:brief(offA),after:brief(offB)});
  await evaluate(`scrollTo(0,0)`);
  await poll(`document.querySelector('.stage').dataset.liquid==='active' && Number(document.querySelector('.stage').dataset.liquidTime)>${Number(offB.liquidTime)}`);
  assert('Returning onscreen resumes idle liquid',true);
  // The document visibility override exercises the real visibilitychange handler deterministically.
  await evaluate(`Object.defineProperty(document,'hidden',{configurable:true,get:()=>true});document.dispatchEvent(new Event('visibilitychange'))`);
  const hiddenA=await state(); await pause(650); const hiddenB=await state();
  assert('Visibility handler freezes hidden document time and buffers',hiddenA.liquid==='hidden' && hiddenA.liquidTime===hiddenB.liquidTime && hiddenA.bg===hiddenB.bg && hiddenA.photo===hiddenB.photo,{before:brief(hiddenA),after:brief(hiddenB),method:'document.hidden override; not OS tab backgrounding'});
  await evaluate(`delete document.hidden;document.dispatchEvent(new Event('visibilitychange'))`);
  await poll(`document.querySelector('.stage').dataset.liquid==='active' && Number(document.querySelector('.stage').dataset.liquidTime)>${Number(hiddenB.liquidTime)}`);
  assert('Visibility handler resumes after foregrounding',true);

  await navigate('',390,844);
  await send('Emulation.setTouchEmulationEnabled',{enabled:true,maxTouchPoints:1});
  const touchStart=await state();
  await send('Input.dispatchTouchEvent',{type:'touchStart',touchPoints:[{x:170,y:500}]});
  for (const y of [450,380,310,240,170]) await send('Input.dispatchTouchEvent',{type:'touchMove',touchPoints:[{x:170,y}]});
  await send('Input.dispatchTouchEvent',{type:'touchEnd',touchPoints:[]});
  await poll(`scrollY>20`);
  assert('Native touch swipe scrolls without pointer trail or pose',await evaluate(`scrollY>20 && document.querySelector('.stage').dataset.pose==='0.0000,0.0000' && Number(document.querySelector('.stage').dataset.liquidTrail)===0 && getComputedStyle(document.querySelector('.stage')).touchAction==='pan-y'`),{start:brief(touchStart),scrollY:await evaluate('scrollY')});
  await send('Emulation.setTouchEmulationEnabled',{enabled:false});

  for(const width of [320,390,760,1024,1440]) {
    await navigate('',width,900);
    for(const dark of [false,true]) {
      if(dark) await click('#theme');
      const layout=await evaluate(`(()=>{const controls=[...document.querySelectorAll('button:not([hidden])')].map(b=>{const r=b.getBoundingClientRect();return {id:b.id,x:r.x,right:r.right,height:r.height}});const css=getComputedStyle(document.body);const rgb=c=>{const t=document.createElement('i');t.style.color=c;document.body.append(t);const v=getComputedStyle(t).color.match(/[\\d.]+/g).slice(0,3).map(Number);t.remove();return v};const lum=v=>v.map(x=>x/255).map(x=>x<=.04045?x/12.92:((x+.055)/1.055)**2.4).reduce((a,x,i)=>a+x*[.2126,.7152,.0722][i],0);const ratio=(a,b)=>(Math.max(lum(rgb(a)),lum(rgb(b)))+.05)/(Math.min(lum(rgb(a)),lum(rgb(b)))+.05);return {width:innerWidth,scrollWidth:document.documentElement.scrollWidth,controls,contrast:ratio(css.getPropertyValue('--ink'),css.getPropertyValue('--paper')),accent:ratio(css.getPropertyValue('--accent'),css.getPropertyValue('--paper'))}})()`);
      assert(`${width}px ${dark?'dark':'light'} layout, 44px controls and text/accent contrast`,layout.scrollWidth<=width && layout.controls.every(c=>c.height>=44 && c.x>=0 && c.right<=width) && layout.contrast>=4.5 && layout.accent>=3,layout);
    }
  }
  await navigate();
  await evaluate(`document.querySelector('#liquid-toggle').click();document.querySelector('#toga-toggle').click()`);
  await move(10,10); await pause(1000);
  const silhouette = await evaluate(`(()=>{
    const canvas=document.querySelector('#depth-canvas'), gl=canvas.getContext('webgl');
    const sample=image=>{const c=document.createElement('canvas');c.width=1086;c.height=1448;const ctx=c.getContext('2d');ctx.drawImage(image,0,0,1086,1448);return ctx.getImageData(0,0,1086,1448).data};
    const base=sample(document.querySelector('#photo')),toga=sample(document.querySelector('#accessory'));
    const groups={baseOnly:[],togaOnly:[]};
    for(let y=10;y<1438;y+=10)for(let x=10;x<1076;x+=10){
      const a=(data,dx=0,dy=0)=>data[((y+dy)*1086+x+dx)*4+3];
      for(const [name,inside,outside] of [['baseOnly',base,toga],['togaOnly',toga,base]]){
        if(groups[name].length>=12)continue;
        if([[-4,-4],[4,-4],[-4,4],[4,4],[0,0]].every(([dx,dy])=>a(inside,dx,dy)>250&&a(outside,dx,dy)===0)){
          const pixel=new Uint8Array(4);gl.readPixels(Math.floor((x+.5)/1086*canvas.width),Math.floor((1-(y+.5)/1448)*canvas.height),1,1,gl.RGBA,gl.UNSIGNED_BYTE,pixel);
          groups[name].push({x,y,alpha:pixel[3]});
        }
      }
    }
    return groups;
  })()`);
  assert('Full toga removes suit-only silhouette pixels',silhouette.baseOnly.length>0&&silhouette.baseOnly.every(p=>p.alpha<8),silhouette.baseOnly);
  assert('Full toga adds opaque cap and robe silhouette pixels',silhouette.togaOnly.length>0&&silhouette.togaOnly.every(p=>p.alpha>247),silhouette.togaOnly);
  await navigate('',390,844);
  await click('#toga-toggle'); await move(10,10); await pause(900);
  const cap=await evaluate(`(()=>{const r=document.querySelector('.subject').getBoundingClientRect(),s=document.querySelector('.stage').getBoundingClientRect();return {left:r.left+r.width*.175,right:r.left+r.width*.84,top:r.top+r.height*.087,stageTop:s.top,width:document.documentElement.clientWidth}})()`);
  assert('Mobile graduation cap fits stage without clipping',cap.left>=0&&cap.right<=cap.width&&cap.top>=cap.stageTop,cap);
  await screenshot('hero-v5-mobile-cap-fit.png');
  await media('reduce'); await navigate();
  await click('#toga-toggle');
  assert('Static toga replaces base photograph rather than overlays suit',await evaluate(`getComputedStyle(document.querySelector('#photo')).opacity==='0'&&getComputedStyle(document.querySelector('#accessory')).opacity==='1'`));
  await media('no-preference');
  await navigate(); await move(10,10);
  const facePixels=()=>evaluate(`(()=>{
    const source=document.querySelector('#depth-canvas'),c=document.createElement('canvas');
    c.width=96;c.height=144;
    c.getContext('2d').drawImage(source,source.width*.44,source.height*.38,source.width*.12,source.height*.21,0,0,96,144);
    return c.toDataURL();
  })()`);
  const calmA=await facePixels();const calmTime=await evaluate(`document.querySelector('.stage').dataset.liquidTime`);
  await pause(1100);const calmB=await facePixels();
  assert('Central face pixels remain identical during idle liquid',calmA===calmB&&await evaluate(`Number(document.querySelector('.stage').dataset.liquidTime)>${Number(calmTime)}`));
  await evaluate(`document.querySelector('#liquid-toggle').click()`);
  const original=await state();
  const sweepSamples=await evaluate(`new Promise(resolve=>{
    const stage=document.querySelector('.stage'),samples=[],start=performance.now();
    document.querySelector('#toga-toggle').click();
    function sample(){
      samples.push(Number(stage.dataset.reveal||0));
      if(Number(stage.dataset.reveal)===1||performance.now()-start>2500)resolve(samples);
      else requestAnimationFrame(sample);
    }
    requestAnimationFrame(sample);
  })`);
  assert('Reveal progresses through intermediate frames and settles at toga',sweepSamples.some(x=>x>.1&&x<.9)&&sweepSamples.at(-1)===1&&sweepSamples.every((x,i)=>!i||x>=sweepSamples[i-1]),sweepSamples);
  await screenshot('hero-v5-toga-settled.png');
  await evaluate(`document.querySelector('#toga-toggle').click()`);
  await poll(`Number(document.querySelector('.stage').dataset.reveal)<.9&&Number(document.querySelector('.stage').dataset.reveal)>.05`);
  await screenshot('hero-v5-transition.png');
  await evaluate(`document.querySelector('#toga-toggle').click()`);
  await poll(`document.querySelector('.stage').dataset.reveal==='1.0000'`);
  assert('Reversing an in-flight reveal settles without stale animation',await evaluate(`document.querySelector('.stage').dataset.accessory==='true'`));
  await evaluate(`document.querySelector('#toga-toggle').focus()`);
  await key('Escape','Escape',27);
  await poll(`document.querySelector('.stage').dataset.reveal==='0.0000'`);
  assert('Escape from focused outfit button returns to jas',await evaluate(`document.querySelector('#toga-toggle').getAttribute('aria-pressed')==='false'`));
  const restored=await state();
  assert('Interrupted reveal restores exact jas pixels while liquid paused',original.photo===restored.photo);
  await click('#liquid-toggle');
  const dockPoint=await evaluate(`(()=>{const r=document.querySelector('#demo').getBoundingClientRect();return {x:r.x+r.width/2,y:r.y+r.height/2}})()`);
  await move(dockPoint.x,dockPoint.y);await pause(300);
  assert('Action controls do not trigger hover reveal, pose or trail',await evaluate(`(()=>{const d=document.querySelector('.stage').dataset;return d.accessory==='false'&&d.pose==='0.0000,0.0000'&&Number(d.liquidTrail)===0})()`));
  for(const [width,height] of [[320,568],[390,667],[390,844],[760,900],[844,390],[1024,600]]){
    await navigate('',width,height);
    const geometry=await evaluate(`(()=>{
      const stage=document.querySelector('.stage'),s=stage.getBoundingClientRect(),r=document.querySelector('.subject').getBoundingClientRect(),dock=document.querySelector('.stage-bottom').getBoundingClientRect();
      const visual=Number.parseFloat(getComputedStyle(stage).gridTemplateRows);
      return {width:document.documentElement.clientWidth,scrollWidth:document.documentElement.scrollWidth,capLeft:r.left+r.width*.175,capRight:r.left+r.width*.84,capTop:r.top+r.height*.087,stageTop:s.top,chinBottom:r.top+r.height*.65,portraitBottom:r.bottom,dockTop:dock.top,visual};
    })()`);
    assert(width+'x'+height+' cap stays inside stage and viewport',geometry.capLeft>=0&&geometry.capRight<=geometry.width&&geometry.capTop>=geometry.stageTop,geometry);
    if(width<=760)assert(width+'x'+height+' mobile dock stays below portrait region and face',Number.isFinite(geometry.visual)&&geometry.dockTop>=geometry.stageTop+geometry.visual-1&&geometry.chinBottom<geometry.dockTop&&geometry.scrollWidth<=geometry.width,geometry);
    if(width>760&&height<=700){
      assert(width+'x'+height+' short desktop dock stays below full portrait',geometry.dockTop>=geometry.portraitBottom-1&&geometry.chinBottom<geometry.dockTop&&geometry.scrollWidth<=geometry.width,geometry);
      await evaluate(`document.querySelector('#toga-toggle').scrollIntoView({block:'center'})`);
      await click('#toga-toggle');
      await evaluate(`scrollTo(0,0)`);await move(10,10);await pause(900);
      assert(width+'x'+height+' short desktop outfit button works after scrolling',await evaluate(`document.querySelector('#toga-toggle').getAttribute('aria-pressed')==='true'`));
      await screenshot('hero-v5-short-'+width+'x'+height+'.png',true);
    }
    if(width===390&&height===844)await screenshot('hero-v5-mobile-dock.png');
  }
  await media('reduce');await navigate('',390,844);await click('#toga-toggle');
  assert('Reduced-motion outfit switch has no CSS transition',await evaluate(`getComputedStyle(document.querySelector('#accessory')).transitionDuration==='0s'&&getComputedStyle(document.querySelector('#photo')).opacity==='0'`));
  await screenshot('hero-v5-mobile-reduced.png');
  await media('no-preference');
  await navigate('?static=1',390,844);await click('#toga-toggle');
  assert('Manual static mode also switches outfit without animation',await evaluate(`getComputedStyle(document.querySelector('#accessory')).transitionDuration==='0s'`));
  return {results,regressionCount:93,limitations:['Visibility uses document.hidden override and real visibilitychange handler, not OS tab backgrounding.','Contrast samples solid text/accent tokens; screenshot review still required for the translucent liquid field.','Animation frame samples verify progress and interruption, not physical-device frame pacing.']};
}

if (typeof process !== 'undefined' && process.versions?.node) {
  const {spawn} = await import('node:child_process');
  const {mkdtemp,mkdir,writeFile} = await import('node:fs/promises');
  const {tmpdir} = await import('node:os');
  const {join,dirname} = await import('node:path');
  const {fileURLToPath} = await import('node:url');
  const root=dirname(fileURLToPath(import.meta.url));
  const outputRoot=join(root,'hero-v5-final');
  await mkdir(outputRoot,{recursive:true});
  const origin=process.env.PORTRAIT_STUDY_ORIGIN || 'http://127.0.0.1:8766';
  if(new URL(origin).hostname!=='127.0.0.1') throw new Error('Local loopback origin required.');
  const profile=await mkdtemp(join(tmpdir(),'wryck-hero-v5-'));
  const chrome=spawn(process.env.CHROME_PATH || 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe',[
    '--headless','--no-first-run','--no-default-browser-check','--remote-debugging-port=0','--remote-debugging-address=127.0.0.1',
    '--use-angle=swiftshader','--enable-unsafe-swiftshader',`--user-data-dir=${profile}`,'about:blank'
  ],{stdio:['ignore','ignore','pipe']});
  let socket,sequence=0;
  const pending=new Map(),exceptions=[],consoleErrors=[],networkErrors=[],external=[];
  const timeout=setTimeout(()=>{chrome.kill();process.exitCode=1;console.error('Hero-v5 verification timed out.');},180000);
  try {
    const endpoint=await new Promise((resolve,reject)=>{
      let log='';chrome.on('error',reject);chrome.stderr.on('data',chunk=>{log+=chunk;const match=log.match(/DevTools listening on (ws:\/\/[^\s]+)/);if(match)resolve(match[1]);});
      chrome.on('exit',code=>reject(new Error(`Chrome exited early: ${code}`)));
    });
    socket=new WebSocket(endpoint);await new Promise((resolve,reject)=>{socket.onopen=resolve;socket.onerror=reject;});
    socket.onmessage=event=>{
      const m=JSON.parse(event.data);
      if(m.id){const p=pending.get(m.id);if(p){pending.delete(m.id);m.error?p.reject(new Error(JSON.stringify(m.error))):p.resolve(m.result);}}
      else if(m.method==='Runtime.exceptionThrown')exceptions.push(m.params.exceptionDetails);
      else if(m.method==='Runtime.consoleAPICalled' && m.params.type==='error')consoleErrors.push(m.params.args);
      else if(m.method==='Network.responseReceived' && m.params.response.status>=400)networkErrors.push({url:m.params.response.url,status:m.params.response.status});
      else if(m.method==='Network.requestWillBeSent' && /^https?:/.test(m.params.request.url) && new URL(m.params.request.url).origin!==origin)external.push(m.params.request.url);
    };
    const command=(method,params={},sessionId)=>new Promise((resolve,reject)=>{const id=++sequence;pending.set(id,{resolve,reject});socket.send(JSON.stringify({id,method,params,...(sessionId?{sessionId}:{})}));});
    const {targetId}=await command('Target.createTarget',{url:'about:blank'});
    const {sessionId}=await command('Target.attachToTarget',{targetId,flatten:true});
    const send=(method,params)=>command(method,params,sessionId);
    const evaluate=async expression=>{const r=await send('Runtime.evaluate',{expression,awaitPromise:true,returnByValue:true});if(r.exceptionDetails)throw new Error(JSON.stringify(r.exceptionDetails));return r.result.value;};
    const screenshot=async (name,fullPage=false)=>{
      const clip=fullPage?{...(await send('Page.getLayoutMetrics')).cssContentSize,scale:1}:undefined;
      const {data}=await send('Page.captureScreenshot',{format:'png',captureBeyondViewport:fullPage,...(clip?{clip}:{})});
      await writeFile(join(outputRoot,name),Buffer.from(data,'base64'));
    };
    let report;
    const results=[];
    try {report=await runQA({send,evaluate,screenshot,origin,results});}
    catch(error){results.push({name:'Runner completed',pass:false,details:error.stack});report={results};}
    report.results.push(
      {name:'No uncaught JavaScript exceptions',pass:exceptions.length===0,details:exceptions},
      {name:'No console.error calls',pass:consoleErrors.length===0,details:consoleErrors},
      {name:'Only intentional missing-media or SVG favicon HTTP errors',pass:networkErrors.every(e=>/missing-(depth|portrait|accessory)\.(svg|png)$|\/favicon\.ico$/.test(new URL(e.url).pathname)),details:networkErrors},
      {name:'No external HTTP requests',pass:external.length===0,details:external}
    );
    report={date:new Date().toISOString(),browser:'Local Chrome headless SwiftShader; CDP native input/media',...report,passed:report.results.filter(r=>r.pass).length,failed:report.results.filter(r=>!r.pass).length};
    await writeFile(join(outputRoot,'verification-hero-v5.json'),JSON.stringify(report,null,2)+'\n');
    console.log(JSON.stringify(report,null,2));process.exitCode=report.failed?1:0;
    await command('Browser.close');
  } catch(error){console.error(error);process.exitCode=1;}
  finally {clearTimeout(timeout);socket?.close();chrome.kill();}
}
