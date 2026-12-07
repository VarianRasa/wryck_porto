'use strict';

(() => {
  const stage = document.querySelector('.stage');
  const subject = document.querySelector('.subject');
  const photo = document.querySelector('#photo');
  const accessory = document.querySelector('#accessory');
  const togaToggle = document.querySelector('#toga-toggle');
  const accessoryStatus = document.querySelector('#accessory-status');
  const canvas = document.querySelector('#depth-canvas');
  const status = document.querySelector('#status');
  const motion = document.querySelector('#motion');
  const demo = document.querySelector('#demo');
  const retry = document.querySelector('#retry');
  const reduced = matchMedia('(prefers-reduced-motion: reduce)');
  const finePointer = matchMedia('(hover: hover) and (pointer: fine)');
  const params = new URLSearchParams(location.search);
  const liquidToggle = document.querySelector('#liquid-toggle');
  const liquid = new window.PortraitLiquid(stage, document.querySelector('#liquid-background'), params.get('fail') === 'liquid');
  const forcedStatic = params.has('static');
  let enabled = !forcedStatic, pageActive = true;
  let gl, program, poseUniform, wearUniform, outfitUniform, liquidBindings, textures = [];
  let ready = false, failed = false, initializing = false, frame = 0, demoStart = null, lastTime = 0;
  let target = [0, 0], current = [0, 0], scroll = 0;
  let accessoryReady = false, hovered = false, pinned = false, wear = 0, desiredWear = 0, photoAlpha, togaAlpha;
  const moving = () => pageActive && enabled && !reduced.matches && ready && liquid.visible && !document.hidden;
  const changingAccessory = () => ready && stage.dataset.renderer === 'webgl' && wear !== desiredWear && !reduced.matches;
  const clamp = value => Math.max(-1, Math.min(1, value));

  const vertex = `
    attribute vec2 position;
    varying vec2 uv;
    void main() { uv = position * .5 + .5; gl_Position = vec4(position, 0., 1.); }
  `;
  const fragment = `
    precision highp float;
    uniform sampler2D portrait;
    uniform sampler2D depth;
    uniform sampler2D accessory;
    uniform float wear;
    uniform float outfitReady;
    uniform vec2 pose;
    varying vec2 uv;
    ${window.PortraitLiquid.glsl}
    void main() {
      float z = texture2D(depth, uv).r;
      vec2 world = worldRect.xy + uv * worldRect.zw;
      vec3 flow = liquidField(world);
      float face = 1. - smoothstep(.75, 1.1, length((uv - vec2(.5, .52)) / vec2(.17, .22)));
      // Both registered portraits share the bounded inverse warp.
      vec2 offset = pose * vec2(.014, .009) * (z - .32);
      vec2 refraction = vec2(sin(world.y*9.+flowTime*.3),cos(world.x*8.-flowTime*.25))
                      * vec2(1.4/1086.,1.4/1448.) * flow.x * (1. - face);
      vec2 sampleUV = uv - offset - refraction;
      if (sampleUV.x < 0. || sampleUV.x > 1. || sampleUV.y < 0. || sampleUV.y > 1.) {
        gl_FragColor = vec4(0.);
      } else {
        vec4 base = texture2D(portrait, sampleUV);
        vec4 gown = texture2D(accessory, sampleUV);
        float contour = 1. - uv.y + .045 * sin(uv.x * 10. + sin(uv.y * 6.));
        float sweep = smoothstep(contour - .1, contour + .1, wear * 1.3 - .15);
        float idle = flow.x * .34 * (1. - face);
        float reveal = mix(idle, 1., sweep) * outfitReady;
        float alpha = mix(base.a, gown.a, reveal);
        vec3 tint = vec3(.08,.33,.29);
        vec3 colour = mix(base.rgb * base.a, gown.rgb * gown.a, reveal) / max(alpha, .0001);
        colour = mix(colour,tint,flow.x*.025*(1.-face));
        gl_FragColor = vec4(colour, alpha);
      }
    }
  `;

  function setStatus(text) { status.textContent = text; }
  function updateAccessory() {
    const active = accessoryReady && photo.naturalWidth > 0 && stage.dataset.renderer !== 'missing' && (hovered || pinned);
    desiredWear = active ? 1 : 0;
    stage.dataset.accessory = String(active);
    togaToggle.setAttribute('aria-pressed', String(pinned));
    togaToggle.textContent = pinned ? 'Kembali ke jas' : 'Tampilkan toga';
    photo.alt = active ? 'Edit portrait Muhammad Varian Warrick mengenakan toga wisuda.' : 'Muhammad Varian Warrick mengenakan jas hitam.';
    if (reduced.matches || stage.dataset.renderer !== 'webgl') {wear = desiredWear; draw();}
    else schedule();
  }
  function overPortrait(event) {
    if (!photoAlpha) return false;
    const rect = subject.getBoundingClientRect();
    const x = Math.floor((event.clientX - rect.left) / rect.width * photo.naturalWidth);
    const y = Math.floor((event.clientY - rect.top) / rect.height * photo.naturalHeight);
    if (x < 0 || y < 0 || x >= photo.naturalWidth || y >= photo.naturalHeight) return false;
    const index = (y * photo.naturalWidth + x) * 4 + 3;
    return photoAlpha[index] > 100 || Boolean(hovered && togaAlpha && togaAlpha[index] > 100);
  }
  function draw() {
    if (!gl || !ready || gl.isContextLost()) return;
    gl.uniform2f(poseUniform, current[0], -current[1]);
    gl.uniform1f(wearUniform, wear);
    gl.uniform1f(outfitUniform, accessoryReady ? 1 : 0);
    subject.style.transform = `translateX(-50%) translate(${current[0] * 9}px,${current[1] * 5 - scroll * 12}px)`;
    const subjectRect=subject.getBoundingClientRect(),stageRect=stage.getBoundingClientRect();
    liquid.upload(gl,liquidBindings,[
      (subjectRect.left-stageRect.left)/stageRect.width,
      1-(subjectRect.top-stageRect.top+subjectRect.height)/stageRect.height,
      subjectRect.width/stageRect.width,subjectRect.height/stageRect.height
    ]);
    gl.drawArrays(gl.TRIANGLES, 0, 6);
    stage.dataset.pose = current.map(value => value.toFixed(4)).join(',');
    stage.dataset.reveal = wear.toFixed(4);
    liquid.drawBackground();
  }
  function resize() {
    const ratio = Math.min(devicePixelRatio || 1, 1.5);
    canvas.width = Math.round(canvas.clientWidth * ratio);
    canvas.height = Math.round(canvas.clientHeight * ratio);
    if (gl) gl.viewport(0, 0, canvas.width, canvas.height);
    draw();
    liquid.resize();
  }
  function schedule() {
    if (!frame && pageActive && !document.hidden && (moving() || changingAccessory() || liquid.running)) frame = requestAnimationFrame(tick);
  }
  function tick(time) {
    frame = 0;
    if (reduced.matches && stage.dataset.renderer === 'webgl') {sync();return;}
    if (!pageActive || document.hidden || (!moving() && !changingAccessory() && !liquid.running)) return;
    if (demoStart !== null) {
      if (demoStart === 0) demoStart = time;
      const progress = Math.min((time - demoStart) / 5200, 1);
      const envelope = Math.sin(progress * Math.PI);
      target = [Math.sin(progress * Math.PI * 2) * envelope, Math.sin(progress * Math.PI * 4) * .45 * envelope];
      if (progress === 1) stopDemo();
    }
    const delta = Math.min(time - (lastTime || time - 16), 64);
    const ease = 1 - Math.exp(-delta / 95);
    lastTime = time;
    liquid.step(time);
    current = current.map((value, index) => value + (target[index] - value) * ease);
    const revealEase = 1 - Math.exp(-delta / 120);
    wear += (desiredWear - wear) * revealEase;
    if (Math.abs(desiredWear - wear) < .003) wear = desiredWear;
    if (current.every((value, index) => Math.abs(value - target[index]) < .0005)) current = [...target];
    draw();
    if (liquid.running || demoStart !== null || wear !== desiredWear || current.some((value, index) => value !== target[index])) schedule();
    else lastTime = 0;
  }
  function stopDemo() {
    demoStart = null;
    target = [0, 0];
    demo.textContent = 'Putar demo sekali';
    demo.setAttribute('aria-pressed', 'false');
  }
  function reset() {
    cancelAnimationFrame(frame);
    frame = 0;
    lastTime = 0;
    stopDemo();
    current = target = [0, 0];
    scroll = 0;
    subject.style.transform = 'translateX(-50%)';
    draw();
    updateAccessory();
  }
  function sync() {
    const allowed = enabled && !reduced.matches;
    stage.dataset.motion = allowed ? 'active' : 'static';
    liquid.configure(pageActive && allowed && ready, reduced.matches);
    liquidToggle.disabled = !liquid.available || !allowed || !ready;
    liquidToggle.setAttribute('aria-pressed',String(liquid.requested && allowed && ready && liquid.available));
    liquidToggle.textContent = !liquid.available ? 'Liquid tidak tersedia' : reduced.matches ? 'Liquid nonaktif' : liquid.requested && allowed && ready ? 'Liquid aktif' : 'Liquid dijeda';
    motion.disabled = reduced.matches || forcedStatic || failed;
    motion.setAttribute('aria-pressed', String(allowed));
    motion.textContent = reduced.matches ? 'Reduced motion' : allowed ? 'Gerak aktif' : 'Gerak nonaktif';
    demo.disabled = !allowed || !ready;
    if (!allowed) {
      reset();
      stage.dataset.renderer = failed ? stage.dataset.renderer : 'static';
      if (!failed) setStatus(reduced.matches ? 'Foto statis mengikuti preferensi reduced motion perangkat.' : 'Foto statis. Gerak dinonaktifkan.');
    } else if (ready) {
      stage.dataset.renderer = 'webgl';
      setStatus('2.5D aktif. Depth map artistik lokal, bukan hasil pemindaian wajah.');
      schedule();
    }
  }
  function fallback(message, missing = false) {
    failed = true;
    ready = false;
    liquid.configure(false, reduced.matches);
    liquidToggle.disabled = true;
    liquidToggle.setAttribute('aria-pressed', 'false');
    liquidToggle.textContent = 'Liquid nonaktif';
    reset();
    stage.dataset.renderer = missing ? 'missing' : 'fallback';
    demo.disabled = true;
    motion.disabled = true;
    motion.textContent = 'Mode foto statis';
    motion.setAttribute('aria-pressed', 'false');
    retry.hidden = false;
    setStatus(message);
    if (missing) {pinned = hovered = false; togaToggle.disabled = true;}
    updateAccessory();
  }
  function loadImage(src) {
    return new Promise((resolve, reject) => {
      const image = new Image();
      image.onload = () => resolve(image);
      image.onerror = () => reject(new Error('Media lokal tidak dapat dimuat.'));
      image.src = src;
    });
  }
  function shader(type, source) {
    const item = gl.createShader(type);
    gl.shaderSource(item, source);
    gl.compileShader(item);
    if (!gl.getShaderParameter(item, gl.COMPILE_STATUS)) {
      gl.deleteShader(item);
      throw new Error('Shader tidak tersedia.');
    }
    return item;
  }
  if (params.get('fail') === 'accessory') accessory.src = 'missing-accessory.svg';
  const accessoryPromise = new Promise(resolve => {
    const loaded = () => {
      accessoryReady = true;
      togaToggle.disabled = stage.dataset.renderer === 'missing';
      const mask = document.createElement('canvas');
      mask.width = 1086; mask.height = 1448;
      const context = mask.getContext('2d');
      context.drawImage(accessory, 0, 0, mask.width, mask.height);
      togaAlpha = context.getImageData(0, 0, mask.width, mask.height).data;
      accessoryStatus.textContent = 'Portrait toga adalah hasil edit AI yang dikirim pengguna, bukan dokumentasi wisuda asli.';
      stage.dataset.accessoryState = 'ready';
      updateAccessory();
      resolve(accessory);
    };
    const unavailable = () => {
      togaToggle.disabled = true;
      accessoryStatus.textContent = 'Aksesori tidak tersedia. Portrait asli tetap dapat digunakan.';
      stage.dataset.accessoryState = 'unavailable';
      accessory.style.display = 'none';
      const transparent = document.createElement('canvas'); transparent.width = transparent.height = 1;
      resolve(transparent);
    };
    if (accessory.complete) accessory.naturalWidth ? loaded() : unavailable();
    else {accessory.addEventListener('load', loaded, {once:true}); accessory.addEventListener('error', unavailable, {once:true});}
  });
  async function initialize() {
    if (ready || failed || initializing || reduced.matches || !enabled) { sync(); return; }
    initializing = true;
    try {
      if (params.has('noWebgl')) throw new Error('WebGL dinonaktifkan untuk pengujian fallback.');
      gl = canvas.getContext('webgl', {alpha:true, antialias:false, premultipliedAlpha:false, preserveDrawingBuffer:true});
      if (!gl) throw new Error('WebGL tidak tersedia.');
      const depth = await loadImage(params.get('fail') === 'depth' ? 'missing-depth.svg' : 'depth-map.svg');
      const togaImage = await accessoryPromise;
      if (failed) return;
      const vs = shader(gl.VERTEX_SHADER, vertex), fs = shader(gl.FRAGMENT_SHADER, fragment);
      program = gl.createProgram();
      gl.attachShader(program, vs); gl.attachShader(program, fs); gl.linkProgram(program);
      gl.deleteShader(vs); gl.deleteShader(fs);
      if (!gl.getProgramParameter(program, gl.LINK_STATUS)) throw new Error('Program WebGL gagal.');
      gl.useProgram(program);
      const buffer = gl.createBuffer();
      gl.bindBuffer(gl.ARRAY_BUFFER, buffer);
      gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1,-1, 1,-1, -1,1, -1,1, 1,-1, 1,1]), gl.STATIC_DRAW);
      const position = gl.getAttribLocation(program, 'position');
      gl.enableVertexAttribArray(position); gl.vertexAttribPointer(position, 2, gl.FLOAT, false, 0, 0);
      gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, true);
      [photo, depth, togaImage].forEach((image, index) => {
        const texture = gl.createTexture(); textures.push(texture);
        gl.activeTexture(gl.TEXTURE0 + index); gl.bindTexture(gl.TEXTURE_2D, texture);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR);
        gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, image);
        gl.uniform1i(gl.getUniformLocation(program, ['portrait','depth','accessory'][index]), index);
      });
      poseUniform = gl.getUniformLocation(program, 'pose');
      wearUniform = gl.getUniformLocation(program, 'wear');
      outfitUniform = gl.getUniformLocation(program, 'outfitReady');
      liquidBindings = liquid.bind(gl, program);
      ready = true;
      resize();
      sync();
    } catch (error) {
      fallback('Renderer 2.5D tidak tersedia. Foto statis tetap ditampilkan.');
    } finally {
      initializing = false;
    }
  }

  motion.addEventListener('click', () => {
    enabled = !enabled;
    sync();
    if (enabled && !ready && !failed) initialize();
  });
  document.querySelector('#theme').addEventListener('click', event => {
    const dark = document.body.classList.toggle('dark');
    event.currentTarget.setAttribute('aria-pressed', String(dark));
    event.currentTarget.textContent = dark ? 'Tema terang' : 'Tema gelap';
    liquid.drawBackground();
  });
  retry.addEventListener('click', () => location.reload());
  togaToggle.addEventListener('click', () => {pinned = !pinned; hovered = false; updateAccessory();});
  liquidToggle.addEventListener('click', () => {liquid.requested=!liquid.requested;sync();draw();});
  liquid.onChange = () => {sync();if(!liquid.visible) reset();else schedule();draw();};
  demo.addEventListener('click', () => {
    if (!moving()) return;
    if (demoStart !== null) stopDemo();
    else {
      demoStart = 0;
      demo.textContent = 'Hentikan demo';
      demo.setAttribute('aria-pressed', 'true');
    }
    schedule();
  });
  stage.addEventListener('pointermove', event => {
    if (event.target.closest('.stage-bottom')) {
      if (hovered) {hovered = false;updateAccessory();}
      liquid.stopTrail();
      if (demoStart === null) {target = [0, 0];schedule();}
      return;
    }
    if (finePointer.matches) liquid.pointer(event);
    if (event.pointerType !== 'touch' && finePointer.matches) {
      const hit = overPortrait(event);
      if (hit !== hovered) {hovered = hit; updateAccessory();}
    }
    if (!moving() || !finePointer.matches || event.pointerType === 'touch' || demoStart !== null) return;
    const rect = stage.getBoundingClientRect();
    target = [clamp((event.clientX - rect.left) / rect.width * 2 - 1), clamp((event.clientY - rect.top) / rect.height * 2 - 1)];
    schedule();
  });
  stage.addEventListener('pointerleave', () => {
    hovered = false;
    liquid.stopTrail();
    updateAccessory();
    if (demoStart === null) { target = [0, 0]; schedule(); }
  });
  stage.addEventListener('keydown', event => {
    if (event.key === 'Escape') {pinned = hovered = false; updateAccessory(); return;}
    if (event.target !== stage) return;
    if (event.key.toLowerCase() === 'g' && accessoryReady && photo.naturalWidth) {
      event.preventDefault(); pinned = !pinned; hovered = false; updateAccessory(); return;
    }
    if (!moving()) return;
    const steps = {ArrowLeft:[-.35,0], ArrowRight:[.35,0], ArrowUp:[0,-.35], ArrowDown:[0,.35]};
    if (event.key === 'Home') { event.preventDefault(); reset(); }
    else if (steps[event.key]) {
      event.preventDefault();
      stopDemo();
      target = target.map((value, index) => clamp(current[index] + steps[event.key][index]));
      schedule();
    }
  });
  addEventListener('scroll', () => {
    if (!moving() || !finePointer.matches) return;
    scroll = Math.max(0, Math.min(scrollY / stage.offsetHeight, 1));
    draw();
  }, {passive:true});
  addEventListener('resize', resize);
  document.addEventListener('visibilitychange', () => {
    if (document.hidden) {hovered=false;liquid.stopTrail();reset();}
    sync();
  });
  reduced.addEventListener('change', () => { sync(); if (!reduced.matches && photo.complete && photo.naturalWidth) initialize(); });
  canvas.addEventListener('webglcontextlost', event => {
    event.preventDefault();
    fallback('Konteks WebGL terhenti. Foto statis tetap ditampilkan.');
  });
  addEventListener('pagehide', event => {
    pageActive = false;
    liquid.configure(false, reduced.matches);
    reset();
    if (event.persisted) return;
    liquid.dispose();
    if (gl && !gl.isContextLost()) {
      textures.forEach(texture => gl.deleteTexture(texture));
      if (program) gl.deleteProgram(program);
    }
  });
  addEventListener('pageshow', () => {pageActive = true;sync();});
  photo.addEventListener('error', () => fallback('Portrait gagal dimuat. Coba muat ulang setelah file lokal tersedia.', true));
  function preparePhoto() {
    const mask = document.createElement('canvas');
    mask.width = photo.naturalWidth; mask.height = photo.naturalHeight;
    const context = mask.getContext('2d');
    context.drawImage(photo, 0, 0);
    photoAlpha = context.getImageData(0, 0, mask.width, mask.height).data;
    updateAccessory();
    initialize();
  }
  if (params.get('fail') === 'portrait') photo.src = 'missing-portrait.png';
  else if (photo.complete && photo.naturalWidth) preparePhoto();
  else photo.addEventListener('load', preparePhoto, {once:true});
  sync();
})();
