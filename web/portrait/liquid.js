'use strict';

// Both render passes evaluate this original field in the same stage coordinates.
window.PortraitLiquid = class PortraitLiquid {
  static glsl = `
    uniform float flowTime;
    uniform float flowActive;
    uniform float stageAspect;
    uniform vec3 flowTrail[6];
    uniform vec4 worldRect;
    vec3 liquidField(vec2 world) {
      if (flowActive < .5) return vec3(0.);
      vec2 p = world * vec2(stageAspect, 1.);
      p += vec2(.14 * sin(p.y * 3.4 + flowTime * .23),
                .12 * cos(p.x * 2.7 - flowTime * .19));
      float f = .50 * sin(p.x * 3.2 + sin(p.y * 3.1 + flowTime * .22))
              + .28 * cos(p.y * 4.7 - p.x * 1.3 - flowTime * .17)
              + .22 * sin(p.x * 1.7 + p.y * 2.6 + flowTime * .14);
      float trail = 0.;
      for (int i = 0; i < 6; i++) {
        vec2 delta = (world - flowTrail[i].xy) * vec2(stageAspect, 1.);
        trail += flowTrail[i].z * exp(-dot(delta, delta) / .013) * .48;
      }
      f += trail * .42;
      float band = 1. - smoothstep(.065, .145, abs(f - .10 * sin(flowTime * .31)));
      float rim = 1. - smoothstep(.004, .012, abs(abs(f) - .42));
      float wake = 1. - smoothstep(.04, .12, abs(trail - .42));
      return vec3(max(band, wake), rim, clamp(trail, 0., 1.));
    }
  `;

  constructor(stage, canvas, forceFailure = false) {
    this.stage = stage;
    this.canvas = canvas;
    this.time = 0;
    this.lastTime = 0;
    this.allowed = false;
    this.requested = true;
    this.visible = true;
    this.available = false;
    this.target = [.5,.5];
    this.trail = Array.from({length:6}, () => [.5,.5,0]);
    this.followTau = 150;
    this.trailBuffer = new Float32Array(18);
    this.lastPointer = null;
    this.onChange = () => {};
    this.onContextLost = event => {
      event.preventDefault();
      this.available = false;
      this.paintState();
      this.onChange();
    };
    canvas.addEventListener('webglcontextlost', this.onContextLost);
    try {
      if (forceFailure) throw new Error('Liquid unavailable for fallback check.');
      this.gl = canvas.getContext('webgl', {alpha:true,antialias:false,premultipliedAlpha:false,preserveDrawingBuffer:true});
      if (!this.gl) throw new Error('Liquid WebGL unavailable.');
      const gl = this.gl;
      const compile = (type,source) => {
        const shader = gl.createShader(type);
        gl.shaderSource(shader,source); gl.compileShader(shader);
        if (!gl.getShaderParameter(shader,gl.COMPILE_STATUS)) {gl.deleteShader(shader);throw new Error('Liquid shader unavailable.');}
        return shader;
      };
      const vertex = compile(gl.VERTEX_SHADER, 'attribute vec2 position; varying vec2 uv; void main(){uv=position*.5+.5;gl_Position=vec4(position,0.,1.);}');
      const fragment = compile(gl.FRAGMENT_SHADER, `
        precision highp float;
        varying vec2 uv;
        uniform vec3 surface;
        uniform vec3 ink;
        ${PortraitLiquid.glsl}
        void main(){
          vec3 field = liquidField(uv);
          float alpha = field.x * .065 + field.y * .11 + field.z * .035;
          gl_FragColor = vec4(mix(surface, ink, min(alpha, .19)), 1.);
        }
      `);
      this.program = gl.createProgram();
      gl.attachShader(this.program,vertex); gl.attachShader(this.program,fragment); gl.linkProgram(this.program);
      gl.deleteShader(vertex); gl.deleteShader(fragment);
      if (!gl.getProgramParameter(this.program,gl.LINK_STATUS)) throw new Error('Liquid program unavailable.');
      gl.useProgram(this.program);
      this.buffer = gl.createBuffer(); gl.bindBuffer(gl.ARRAY_BUFFER,this.buffer);
      gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([-1,-1,1,-1,-1,1,-1,1,1,-1,1,1]),gl.STATIC_DRAW);
      const position = gl.getAttribLocation(this.program,'position');
      gl.enableVertexAttribArray(position); gl.vertexAttribPointer(position,2,gl.FLOAT,false,0,0);
      this.bindings = this.bind(gl,this.program);
      this.surface = gl.getUniformLocation(this.program,'surface');
      this.ink = gl.getUniformLocation(this.program,'ink');
      this.backgroundColor = 0xfff4f4ed;
      this.available = true;
      this.resize();
    } catch (error) {
      canvas.style.display = 'none';
    }
    this.paintState();
  }
  get running() {return this.available && this.allowed && this.requested && this.visible && !document.hidden;}
  bind(gl, program) {
    return Object.fromEntries(['flowTime','flowActive','stageAspect','flowTrail[0]','worldRect'].map(key=>[key,gl.getUniformLocation(program,key)]));
  }
  upload(gl, bindings, rect) {
    gl.uniform1f(bindings.flowTime,this.time);
    gl.uniform1f(bindings.flowActive,this.running ? 1 : 0);
    gl.uniform1f(bindings.stageAspect,this.stage.clientWidth / this.stage.clientHeight);
    this.trail.forEach((point,index) => this.trailBuffer.set(point,index*3));
    gl.uniform3fv(bindings['flowTrail[0]'],this.trailBuffer);
    gl.uniform4fv(bindings.worldRect,rect);
  }
  configure(allowed, reduced = false) {
    this.allowed = allowed;
    this.reduced = reduced;
    if (!allowed || !this.requested) {this.lastTime = 0;this.stopTrail();}
    this.paintState();
    this.drawBackground();
  }
  paintState() {
    this.canvas.style.visibility = this.available ? 'visible' : 'hidden';
    this.stage.dataset.liquid = !this.available ? 'unavailable' : this.reduced ? 'reduced' : !this.visible ? 'offscreen' : document.hidden ? 'hidden' : this.running ? 'active' : 'paused';
  }
  pointerAt(next) {
    if (!this.running) return;
    next=[Math.max(0,Math.min(1,next[0])),Math.max(0,Math.min(1,next[1]))];
    const distance = this.lastPointer ? Math.hypot(next[0]-this.lastPointer[0],next[1]-this.lastPointer[1]) : .03;
    if (distance > .0001) {
      if (!this.lastPointer) {
        this.trail.forEach(point => {point[0]=next[0];point[1]=next[1];});
        this.target = [...next];
      }
      this.target = next;
      this.trail[0][2] = Math.min(1,this.trail[0][2]+Math.max(distance*1.8,.045));
      this.lastPointer = next;
    }
  }
  pointer(event) {
    if (!this.running || event.pointerType === 'touch' || event.target.closest('button,a')) return;
    const rect = this.stage.getBoundingClientRect();
    const next = [(event.clientX-rect.left)/rect.width,1-(event.clientY-rect.top)/rect.height];
    this.pointerAt(next);
  }
  stopTrail() {
    this.lastPointer = null;
    this.trail.forEach(point=>point[2]=0);
    this.stage.dataset.liquidTrail = '0.0000';
    this.stage.dataset.liquidCursor = this.target.map(value=>value.toFixed(4)).join(',');
  }
  step(time) {
    if (!this.running) {this.lastTime=0;return;}
    const delta = Math.min(this.lastTime ? time-this.lastTime : 16,100);
    this.lastTime = time;
    this.time += delta/1000;
    let previous = [...this.target];
    this.trail.forEach((point,index) => {
      const ease = 1-Math.exp(-delta/(this.followTau+index*70));
      point[0]+=(previous[0]-point[0])*ease;
      point[1]+=(previous[1]-point[1])*ease;
      if(index) point[2]+=(this.trail[index-1][2]-point[2])*ease;
      point[2]*=Math.exp(-delta/650);
      previous=point;
    });
    this.stage.dataset.liquidTime = this.time.toFixed(4);
    this.stage.dataset.liquidTrail = Math.max(...this.trail.map(point=>point[2])).toFixed(4);
    this.stage.dataset.liquidCursor = this.trail[0].slice(0,2).map(value=>value.toFixed(4)).join(',');
  }
  resize() {
    if (!this.available) return;
    const width=this.stage.clientWidth,height=this.stage.clientHeight;
    const scale=Math.min(1,1280/width,720/height);
    this.canvas.width=Math.round(width*scale);this.canvas.height=Math.round(height*scale);
    this.gl.viewport(0,0,this.canvas.width,this.canvas.height);
    this.drawBackground();
  }
  drawBackground() {
    if(!this.available || this.gl.isContextLost())return;
    const gl=this.gl;
    gl.useProgram(this.program);
    this.upload(gl,this.bindings,[0,0,1,1]);
    const surface=this.backgroundColor>>>0;
    gl.uniform3f(
      this.surface,
      ((surface>>>16)&255)/255,
      ((surface>>>8)&255)/255,
      (surface&255)/255,
    );
    gl.uniform3fv(this.ink,this.dark ? [.369,.918,.831] : [.059,.463,.431]);
    gl.drawArrays(gl.TRIANGLES,0,6);
  }
  dispose() {
    this.canvas.removeEventListener('webglcontextlost', this.onContextLost);
    if(this.available && !this.gl.isContextLost()){this.gl.deleteBuffer(this.buffer);this.gl.deleteProgram(this.program);}
    this.gl?.getExtension('WEBGL_lose_context')?.loseContext();
  }
};
