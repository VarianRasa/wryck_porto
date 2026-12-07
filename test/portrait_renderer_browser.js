// Run against a built portfolio page with Playwright's page.addScriptTag.
window.testPortraitAlignment = async () => {
  const cases = [
    {width:1440,height:900,left:0},
    {width:1024,height:600,left:250},
    {width:390,height:844,left:0},
  ];
  const results = [];
  for (const testCase of cases) {
    const host = document.createElement('div');
    host.style.cssText = `position:fixed;left:0;top:0;width:${testCase.width}px;height:${testCase.height}px;z-index:9999`;
    document.body.append(host);
    let renderer;
    try {
      await new Promise((resolve,reject)=>{
        renderer=window.WryckPortrait.create(host,{ready:resolve,failure:reject});
      });
      renderer.update({portraitLeft:testCase.left,liquid:false});
      await new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)));
      const canvas=host.querySelectorAll('canvas')[1];
      const bounds=canvas.getBoundingClientRect();
      const result={...testCase,actualLeft:bounds.left,actualWidth:bounds.width};
      if(Math.abs(bounds.left-testCase.left)>1)throw new Error(`Portrait left mismatch: ${JSON.stringify(result)}`);
      results.push(result);
    } finally {
      renderer?.dispose();
      host.remove();
    }
  }
  return results;
};

window.testPortraitStartupLayoutShift = async () => {
  const host = document.createElement('div');
  host.style.cssText = 'position:fixed;left:0;top:0;width:600px;height:700px;z-index:9999';
  document.body.append(host);
  let renderer;
  const shifts = [];
  const observer = new PerformanceObserver((list) => {
    for (const entry of list.getEntries()) {
      if (!entry.hadRecentInput) shifts.push(entry.value);
    }
  });
  observer.observe({type: 'layout-shift', buffered: true});
  try {
    await new Promise((resolve, reject) => {
      renderer = window.WryckPortrait.create(host, {ready:resolve, failure:reject});
    });
    await new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)));
    const canvas = host.querySelectorAll('canvas')[1];
    const rect = canvas.getBoundingClientRect();
    const result = {shifts, width: rect.width, height: rect.height, left: rect.left, top: rect.top};
    if (shifts.reduce((sum, value) => sum + value, 0) > 0.01) {
      throw new Error(`Portrait renderer caused startup layout shift: ${JSON.stringify(result)}`);
    }
    return result;
  } finally {
    observer.disconnect();
    renderer?.dispose();
    host.remove();
  }
};

window.testPortraitAlignment = async () => {
  const cases = [
    {width:1440,height:900,left:0},
    {width:1024,height:600,left:250},
    {width:390,height:844,left:0},
  ];
  const results = [];
  for (const testCase of cases) {
    const host = document.createElement('div');
    host.style.cssText = `position:fixed;left:0;top:0;width:${testCase.width}px;height:${testCase.height}px;z-index:9999`;
    document.body.append(host);
    let renderer;
    try {
      await new Promise((resolve,reject)=>{
        renderer=window.WryckPortrait.create(host,{ready:resolve,failure:reject});
      });
      renderer.update({portraitLeft:testCase.left,liquid:false});
      await new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)));
      const canvas=host.querySelectorAll('canvas')[1];
      const bounds=canvas.getBoundingClientRect();
      const result={...testCase,actualLeft:bounds.left,actualWidth:bounds.width};
      if(Math.abs(bounds.left-testCase.left)>1)throw new Error(`Portrait left mismatch: ${JSON.stringify(result)}`);
      results.push(result);
    } finally {
      renderer?.dispose();
      host.remove();
    }
  }
  return results;
};

window.testPortraitResizeGeometry = async () => {
  const host = document.createElement('div');
  host.style.cssText = 'position:fixed;left:0;top:0;width:1200px;height:800px;z-index:9999';
  document.body.append(host);
  let renderer;
  try {
    await new Promise((resolve,reject)=>{
      renderer=window.WryckPortrait.create(host,{ready:resolve,failure:reject});
    });
    renderer.update({portraitLeft:420,portraitWidth:360,liquid:false});
    await new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)));
    const canvas=host.querySelectorAll('canvas')[1];
    const bounds=canvas.getBoundingClientRect();
    const result={left:bounds.left,width:bounds.width,height:bounds.height};
    if(Math.abs(bounds.left-420)>1 || Math.abs(bounds.width-360)>1 ||
       Math.abs(bounds.height-480)>1) {
      throw new Error(`Portrait geometry did not follow state: ${JSON.stringify(result)}`);
    }
    return result;
  } finally {
    renderer?.dispose();
    host.remove();
  }
};

window.testLiquidCursorTracking = async () => {
  const host = document.createElement('div');
  host.style.cssText = 'position:fixed;left:0;top:0;width:1024px;height:600px;z-index:9999';
  document.body.append(host);
  let renderer;
  try {
    await new Promise((resolve,reject)=>{
      renderer=window.WryckPortrait.create(host,{ready:resolve,failure:reject});
    });
    renderer.update({portraitLeft:250,liquid:true,motion:true});
    const stage=host.firstElementChild;
    const target={x:.82,y:.46};
    renderer.update({liquidX:target.x,liquidY:target.y});
    await new Promise(resolve=>setTimeout(resolve,100));
    const after100=Number(stage.dataset.liquidTrail);
    await new Promise(resolve=>setTimeout(resolve,250));
    const after350=Number(stage.dataset.liquidTrail);
    const cursor=stage.dataset.liquidCursor.split(',').map(Number);
    const error=Math.hypot(cursor[0]-target.x,cursor[1]-target.y);
    const result={target,cursor,error,after100,after350,pose:stage.dataset.pose};
    if(after100<=0 || after350>=after100)throw new Error(`Liquid cursor response/decay incorrect: ${JSON.stringify(result)}`);
    if(error>.12)throw new Error(`Liquid cursor is lagging behind pointer: ${JSON.stringify(result)}`);
    if(Math.abs(Number(stage.dataset.pose.split(',')[0]))>0.01)throw new Error(`Liquid pointer leaked into portrait pose: ${JSON.stringify(result)}`);
    return result;
  } finally {
    renderer?.dispose();
    host.remove();
  }
};

window.testPortraitSilhouette = async () => {
  const host = document.createElement('div');
  host.style.cssText = 'position:fixed;left:0;top:0;width:600px;height:700px;z-index:9999';
  document.body.append(host);
  let renderer;
  try {
    await new Promise((resolve, reject) => {
      renderer = window.WryckPortrait.create(host, {ready:resolve, failure:reject});
    });
    const canvas = host.querySelectorAll('canvas')[1];
    const gl = canvas.getContext('webgl');
    const alpha = () => {
      const pixels = new Uint8Array(canvas.width * canvas.height * 4);
      gl.readPixels(0, 0, canvas.width, canvas.height, gl.RGBA, gl.UNSIGNED_BYTE, pixels);
      return pixels.filter((_, i) => i % 4 === 3);
    };
    renderer.update({x:0, y:0, liquid:false, motion:true});
    await new Promise(resolve => setTimeout(resolve, 200));
    const before = alpha();
    renderer.update({x:0, y:0, liquid:true});
    await new Promise(resolve => setTimeout(resolve, 1800));
    const after = alpha();
    const changed = before.reduce((n, value, i) => n + (Math.abs(value - after[i]) > 16 ? 1 : 0), 0);
    if (changed < 5000) throw new Error(`Idle liquid did not visibly reshape the portrait alpha: ${changed} pixels`);
    await new Promise(resolve => setTimeout(resolve, 2500));
    renderer.update({x:-.55, y:.1, liquid:true});
    await new Promise(resolve => setTimeout(resolve, 150));
    renderer.update({x:.55, y:.1, liquid:true});
    await new Promise(resolve => setTimeout(resolve, 200));
    const pointer = alpha();
    renderer.update({x:.55, y:.1, liquid:false});
    await new Promise(resolve => setTimeout(resolve, 200));
    const staticAlpha = alpha();
    const pointerChanged = pointer.reduce((n, value, i) => n + (Math.abs(value - staticAlpha[i]) > 16 ? 1 : 0), 0);
    if (pointerChanged < 2000) throw new Error(`Pointer did not reshape the portrait alpha: ${pointerChanged} pixels`);
    renderer.update({x:0, y:0, liquid:true, reducedMotion:true});
    await new Promise(resolve => setTimeout(resolve, 200));
    const reduced = alpha();
    await new Promise(resolve => setTimeout(resolve, 500));
    const reducedAfter = alpha();
    if (reduced.some((value, i) => value !== reducedAfter[i])) throw new Error('Reduced motion did not stop portrait animation');
    if (reduced.reduce((sum, value) => sum + value, 0) === 0) throw new Error('Reduced motion portrait is invisible');
    renderer.update({x:0, y:0, liquid:true, reducedMotion:false});
    host.style.top = '-2000px';
    await new Promise(resolve => setTimeout(resolve, 300));
    const time = host.firstElementChild.dataset.liquidTime;
    await new Promise(resolve => setTimeout(resolve, 400));
    if (host.firstElementChild.dataset.liquidTime !== time) throw new Error('Offscreen liquid did not stop');
    return {changed, pointerChanged, reducedMotion:'static', offscreen:'stopped'};
  } finally {
    renderer?.dispose();
    host.remove();
  }
};

window.testPortraitBackgroundSurface = async () => {
  const cases = [
    {backgroundColor:0xfff4f4ed, expected:[244,244,237]},
    {backgroundColor:0xff111112, expected:[17,17,18]},
  ];
  const results = [];
  for (const testCase of cases) {
    const host = document.createElement('div');
    host.style.cssText = 'position:fixed;left:0;top:0;width:600px;height:700px;z-index:9999';
    document.body.append(host);
    let renderer;
    try {
      await new Promise((resolve, reject) => {
        renderer = window.WryckPortrait.create(host, {ready:resolve, failure:reject});
      });
      renderer.update({
        backgroundColor:testCase.backgroundColor,
        liquid:false,
      });
      await new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)));
      const canvas = host.querySelectorAll('canvas')[0];
      const gl = canvas.getContext('webgl');
      const pixel = new Uint8Array(4);
      gl.readPixels(
        Math.floor(canvas.width / 2),
        Math.floor(canvas.height / 2),
        1,
        1,
        gl.RGBA,
        gl.UNSIGNED_BYTE,
        pixel,
      );
      const actual = [...pixel];
      const result = {
        backgroundColor:testCase.backgroundColor.toString(16),
        expected:[...testCase.expected,255],
        actual,
      };
      if (
        actual[3] !== 255 ||
        testCase.expected.some((value, index) => Math.abs(actual[index] - value) > 1)
      ) {
        throw new Error(`Portrait background surface mismatch: ${JSON.stringify(result)}`);
      }
      results.push(result);
    } finally {
      renderer?.dispose();
      host.remove();
    }
  }
  return results;
};
