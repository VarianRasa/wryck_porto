'use strict';

window.WryckPortrait = {
  create(host, callbacks) {
    const root = document.createElement('div');
    root.style.cssText = 'position:relative;width:100%;height:100%;overflow:hidden;pointer-events:none';
    root.dataset.renderer = 'loading';
    const background = document.createElement('canvas');
    const canvas = document.createElement('canvas');
    for (const item of [background, canvas]) {
      item.style.cssText = 'position:absolute;pointer-events:none';
      item.setAttribute('aria-hidden', 'true');
      root.append(item);
    }
    canvas.style.visibility = 'hidden';
    background.style.cssText += ';inset:0;width:100%;height:100%';
    host.append(root);
    const liquid = new window.PortraitLiquid(root, background);
    let state = {active:true,motion:true,reducedMotion:false,toga:false,dark:false,backgroundColor:0xfff4f4ed,liquid:true,x:0,y:0,liquidX:0,liquidY:0};
    let disposed = false, ready = false, failed = false, visible = true;
    let frame = 0, last = 0, wear = 0, pose = [0,0];
    let gl, program, buffer;
    const textures = [];
    let uniforms, bindings;
    const clamp = x => Math.max(-1, Math.min(1, Number(x) || 0));
    const intersectsViewport = () => {
      const rect = root.getBoundingClientRect();
      return rect.width > 0 && rect.height > 0 && rect.bottom > 0 &&
        rect.right > 0 && rect.top < window.innerHeight && rect.left < window.innerWidth;
    };
    const running = () => !disposed && !failed && ready && visible &&
      state.active && state.motion && !state.reducedMotion && !document.hidden;
    const vertex = 'attribute vec2 position;varying vec2 uv;void main(){uv=position*.5+.5;gl_Position=vec4(position,0.,1.);}';
    const fragment = `
      precision highp float;
      uniform sampler2D portrait;
      uniform sampler2D depth;
      uniform sampler2D accessory;
      uniform float wear;
      uniform float liquidEnabled;
      uniform vec2 pose;
      varying vec2 uv;
      ${window.PortraitLiquid.glsl}
      void main(){
        float z=texture2D(depth,uv).r;
        vec2 world=worldRect.xy+uv*worldRect.zw;
        vec3 flow=liquidField(world);
        float face=1.-smoothstep(.75,1.1,length((uv-vec2(.5,.52))/vec2(.17,.22)));
        vec2 offset=pose*vec2(.014,.009)*(z-.32);
        vec2 refract=vec2(sin(world.y*9.+flowTime*.3),cos(world.x*8.-flowTime*.25))
          *vec2(.025,.018)*(flow.x*.45+flow.z)*flowActive*liquidEnabled*(1.-face);
        vec2 p=uv-offset-refract;
        if(p.x<0.||p.x>1.||p.y<0.||p.y>1.){gl_FragColor=vec4(0.);return;}
        vec4 base=texture2D(portrait,p),gown=texture2D(accessory,p);
        float contour=1.-uv.y+.045*sin(uv.x*10.+sin(uv.y*6.));
        float sweep=smoothstep(contour-.1,contour+.1,wear*1.3-.15);
        float reveal=wear*mix(flow.x*.34*(1.-face),1.,sweep);
        float alpha=mix(base.a,gown.a,reveal);
        vec3 colour=mix(base.rgb*base.a,gown.rgb*gown.a,reveal)/max(alpha,.0001);
        float opening=smoothstep(0., 3.5, flowTime);
        float liquidVeil=flow.x * (1.-opening) * .45 * (1.-face) * flowActive * liquidEnabled;
        alpha *= 1.-liquidVeil;
        gl_FragColor=vec4(mix(colour,vec3(.08,.33,.29),flow.x*.025*(1.-face)*liquidEnabled),alpha);
      }`;
    function fail() {
      if (disposed || failed) return;
      failed = true;
      root.dataset.renderer = 'fallback';
      cancelAnimationFrame(frame);frame = 0;
      liquid.configure(false);
      callbacks.failure();
    }
    function draw() {
      if (!ready || disposed || failed || gl.isContextLost()) return;
      gl.useProgram(program);
      gl.uniform2f(uniforms.pose, pose[0], -pose[1]);
      gl.uniform1f(uniforms.wear, wear);
      gl.uniform1f(uniforms.liquid, state.liquid ? 1 : 0);
      const c = canvas.getBoundingClientRect(), s = root.getBoundingClientRect();
      if (!s.width || !s.height) return;
      liquid.upload(gl, bindings, [
        (c.left-s.left)/s.width,1-(c.top-s.top+c.height)/s.height,
        c.width/s.width,c.height/s.height,
      ]);
      gl.drawArrays(gl.TRIANGLES,0,6);
      liquid.drawBackground();
      root.dataset.reveal = wear.toFixed(4);
      root.dataset.pose = pose.map(x=>x.toFixed(4)).join(',');
    }
    function schedule() {
      if (!frame && running()) frame = requestAnimationFrame(tick);
    }
    function tick(time) {
      frame = 0;
      if (!running()) {last=0;return;}
      const delta=Math.min(last?time-last:16,64);last=time;
      const ease=1-Math.exp(-delta/180);
      pose=pose.map((x,i)=>x+([state.x,state.y][i]-x)*ease);
      liquid.pointerAt([state.liquidX,state.liquidY]);
      wear+=(Number(state.toga)-wear)*(1-Math.exp(-delta/120));
      if(Math.abs(Number(state.toga)-wear)<.003)wear=Number(state.toga);
      liquid.step(time);draw();
      schedule();
    }
    function resize() {
      if (disposed) return;
      const width=root.clientWidth,height=root.clientHeight;
      if(!width||!height)return;
      const nextVisible=intersectsViewport();
      if(nextVisible!==visible){visible=nextVisible;sync();}
      const maxWidth=Math.min(height*.75,Math.max(width-48,0));
      const w=Number.isFinite(state.portraitWidth)
        ? Math.max(0,Math.min(maxWidth,state.portraitWidth))
        : maxWidth;
      const left=Number.isFinite(state.portraitLeft)
        ? Math.max(0,Math.min(width-w,state.portraitLeft))
        : (width-w)/2;
      canvas.style.width=w+'px';canvas.style.height=w*4/3+'px';
      canvas.style.left=left+'px';canvas.style.top=(height-w*4/3)+'px';
      root.dataset.portraitLeft=String(left);
      canvas.style.visibility = 'visible';
      const ratio=Math.min(devicePixelRatio||1,1.5);
      canvas.width=Math.round(w*ratio);canvas.height=Math.round(w*4/3*ratio);
      if(gl)gl.viewport(0,0,canvas.width,canvas.height);
      liquid.resize();draw();
    }
    function sync() {
      if(disposed)return;
      cancelAnimationFrame(frame);frame=0;last=0;
      liquid.visible=visible;
      if(!visible)liquid.stopTrail();
      liquid.requested=state.liquid;
      liquid.backgroundColor=state.backgroundColor;
      liquid.dark=state.dark;
      liquid.configure(running(),state.reducedMotion);
      root.dataset.renderer=failed?'fallback':ready?'webgl':'loading';
      if(!running()){wear=Number(state.toga);pose=[0,0];}
      draw();schedule();
    }
    const onLost = event => {event.preventDefault();fail();};
    const onVisibility = () => sync();
    canvas.addEventListener('webglcontextlost', onLost);
    document.addEventListener('visibilitychange', onVisibility);
    const observer=new IntersectionObserver(entries=>{
      visible=entries[0].isIntersecting||intersectsViewport();sync();
    });
    observer.observe(root);
    const resizer=new ResizeObserver(resize);resizer.observe(root);
    liquid.onChange=sync;
    function load(url) {
      return new Promise((resolve,reject)=>{
        const image=new Image();
        image.onload=()=>resolve(image);image.onerror=reject;
        image.src=new URL(url,document.baseURI).href;
      });
    }
    function shader(type,source) {
      const shader=gl.createShader(type);
      gl.shaderSource(shader,source);gl.compileShader(shader);
      if(!gl.getShaderParameter(shader,gl.COMPILE_STATUS)){
        gl.deleteShader(shader);throw new Error('Portrait shader unavailable');
      }
      return shader;
    }
    (async()=>{
      try {
        gl=canvas.getContext('webgl',{alpha:true,antialias:false,premultipliedAlpha:false,preserveDrawingBuffer:true});
        if(!gl)throw new Error('Portrait WebGL unavailable');
        const images=await Promise.all([
          load('assets/assets/redesign/editorial_teal/portraits/portrait-color.png'),
          load('portrait/depth-map.svg'),
          load('assets/assets/redesign/editorial_teal/depth-study/toga-v4/portrait-toga.png'),
        ]);
        if(disposed)return;
        const vs=shader(gl.VERTEX_SHADER,vertex),fs=shader(gl.FRAGMENT_SHADER,fragment);
        program=gl.createProgram();
        gl.attachShader(program,vs);gl.attachShader(program,fs);gl.linkProgram(program);
        gl.deleteShader(vs);gl.deleteShader(fs);
        if(!gl.getProgramParameter(program,gl.LINK_STATUS))throw new Error('Portrait program unavailable');
        gl.useProgram(program);
        buffer=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,buffer);
        gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([-1,-1,1,-1,-1,1,-1,1,1,-1,1,1]),gl.STATIC_DRAW);
        const p=gl.getAttribLocation(program,'position');gl.enableVertexAttribArray(p);gl.vertexAttribPointer(p,2,gl.FLOAT,false,0,0);
        gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL,true);
        images.forEach((image,index)=>{
          const texture=gl.createTexture();textures.push(texture);
          gl.activeTexture(gl.TEXTURE0+index);gl.bindTexture(gl.TEXTURE_2D,texture);
          gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE);
          gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE);
          gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR);
          gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,gl.LINEAR);
          gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,image);
          gl.uniform1i(gl.getUniformLocation(program,['portrait','depth','accessory'][index]),index);
        });
        uniforms={
        pose:gl.getUniformLocation(program,'pose'),
        wear:gl.getUniformLocation(program,'wear'),
        liquid:gl.getUniformLocation(program,'liquidEnabled'),
      };
        bindings=liquid.bind(gl,program);
        ready=true;resize();sync();callbacks.ready();
      }catch(_){fail();}
    })();
    return {
      update(next){
        if(disposed)return;
        const left=next.portraitLeft ?? state.portraitLeft;
        const width=next.portraitWidth ?? state.portraitWidth;
        const geometryChanged=state.portraitLeft!==left || state.portraitWidth!==width;
        state={...state,
          ...next,
          portraitLeft:left,
          portraitWidth:width,
          x:clamp(next.x),
          y:clamp(next.y),
          liquidX:clamp(next.liquidX),
          liquidY:clamp(next.liquidY)};
        if(geometryChanged)resize();
        sync();
      },
      resize,
      dispose(){
        if(disposed)return;disposed=true;
        cancelAnimationFrame(frame);
        observer.disconnect();resizer.disconnect();
        document.removeEventListener('visibilitychange',onVisibility);
        canvas.removeEventListener('webglcontextlost',onLost);
        liquid.onChange=()=>{};liquid.dispose();
        if(gl&&!gl.isContextLost()){
          textures.forEach(t=>gl.deleteTexture(t));
          if(buffer)gl.deleteBuffer(buffer);if(program)gl.deleteProgram(program);
          gl.getExtension('WEBGL_lose_context')?.loseContext();
        }
        root.remove();
      },
    };
  },
};
