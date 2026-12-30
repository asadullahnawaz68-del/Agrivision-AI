/**
 * The 3D leaf of the website: 30,000 particles that turn from dust into a globe and then into a
 * scanned leaf. Plain WebGL 2, no library.
 *
 * public/site/leaf-points.bin holds 16 bytes for each particle: four int16 (place on the leaf
 * u, v and on the globe longitude, latitude) and eight uint8 (photo colour, heat-map colour,
 * diseased or not, cases). It was sampled from the design photos and the Natural Earth land map.
 */

const VERTEX = `#version 300 es
in vec4 P;in vec4 C1;in vec4 C2;
uniform float a,b,wipe,aff,beam,t,px,asp,scale,ox,oy,rx,ry,rz,dim;
out vec4 c;
float h(float n){return fract(sin(n*91.345+P.x*47.13+P.y*17.7)*47453.5453);}
void main(){
 float h1=h(1.),h2=h(2.),h3=h(3.),h4=h(4.),r=.35+2.6*sqrt(h1),an=h2*6.283+t*(.32-.07*r);
 vec3 dust=vec3(cos(an)*r,(h3-.5)*1.5+sin(t*.6+h2*9.)*.06,sin(an)*r);
 float u=P.x,v=P.y,hot=C2.a;
 float lo=P.z*3.14159-t*.35+1.2,la=P.w*1.5708;vec3 map=vec3(cos(la)*sin(lo),sin(la),cos(la)*cos(lo))*(1.+hot*.16*(.8+.2*sin(t*2.+h1*6.)));
 vec3 leaf=vec3(u*1.35+sin(v*1.7)*.07,v,.12-abs(u)*.62-v*v*.42+sin(v*7.+t*.9)*abs(u)*.16+(h3-.5)*.008);
 float ta=smoothstep(h1*.55,h1*.55+.45,a),tb=smoothstep(h2*.55,h2*.55+.45,b);
 vec3 p=mix(dust,map,ta);p=mix(p,leaf,tb);
 float mid=sin(3.1416*tb);p+=mid*vec3(sin(h3*20.+t)*.35,cos(h1*20.+t)*.3,(h4-.3)*1.1);
 float d=C2.b,go=aff*(1.-d)*tb;
 p.xy+=go*vec2(cos(h2*6.28),sin(h2*6.28))*h1*.1;p.z-=go*(.12+.5*h3);p.z+=aff*d*tb*.12;
 float k=exp(-pow((v-beam)*10.,2.))*tb;p.z+=k*.13;
 float amb=step(.965,h4);p=mix(p,dust*1.25,amb);
 vec3 gold=vec3(1.,.78,.36),green=vec3(.36,.62,.38);
 vec3 dc=mix(green,gold,step(.6,h3))*(.55+.45*h1);
 vec3 mc=mix(vec3(.2,.5,.33),mix(vec3(.55,.68,.3),vec3(1.,.76,.28),smoothstep(.35,.85,hot)),smoothstep(.08,.45,hot));
 vec3 lc=mix(C1.rgb*1.12,vec3(C1.a,C2.rg),smoothstep(-.06,.06,v-1.15+wipe*2.3));
 lc*=(u<0.?1.16:.74)+.1*sin(u*190.)+.18*smoothstep(.1,.33,abs(u));lc=mix(lc,vec3(.82,.93,.62),(1.-smoothstep(.004,.011,abs(u)))*.75*step(-.9,v));
 lc=mix(lc,mix(vec3(.16,.33,.2),vec3(1.,.58,.14),d),aff);
 c.rgb=mix(mix(dc,mc,ta),lc,tb);c.rgb+=k*vec3(1.,.85,.45)*.8;c.rgb=mix(c.rgb,gold*.8,amb);
 float cz=cos(rz),sz=sin(rz);p.xy=mat2(cz,sz,-sz,cz)*p.xy;
 float cy=cos(ry),sy=sin(ry);p.xz=mat2(cy,sy,-sy,cy)*p.xz;
 float cx=cos(rx),sx=sin(rx);p.yz=mat2(cx,sx,-sx,cx)*p.yz;
 p*=mix(scale,1.,amb);float w=4.-p.z,f=2.1;
 gl_Position=vec4(p.x*f/asp+(ox*(1.-amb))*w,p.y*f+(oy*(1.-amb))*w,(w-4.)*.2*w,w);
 float sz2=mix(mix(.55+h3*.9,1.05,ta),1.12+.15*d*aff,tb);
 gl_PointSize=max(1.,px*sz2*4./w*(1.+k*.5)*mix(1.,.5+h1,amb));
 c.a=mix(mix(.55+.4*h2,.95,max(ta,tb)),.35+.3*sin(t+h2*6.),amb)*mix(1.,.45,go)*dim;
 if(w<.4)gl_Position=vec4(9.);
}`;

const FRAGMENT = `#version 300 es
precision mediump float;in vec4 c;out vec4 o;void main(){float r=length(gl_PointCoord-.5);if(r>.5)discard;o=vec4(c.rgb,c.a*smoothstep(.5,.34,r));}`;

const ATTRIBUTES = [
  { name: "P", type: "SHORT", offset: 0 },
  { name: "C1", type: "UNSIGNED_BYTE", offset: 8 },
  { name: "C2", type: "UNSIGNED_BYTE", offset: 12 },
] as const;

/** a: dust to globe, b: globe to leaf, wipe: heat map, aff: affected area, beam: scan line. */
export type Pose = Record<
  "a" | "b" | "wipe" | "aff" | "beam" | "scale" | "ox" | "oy" | "rx" | "ry" | "rz" | "dim",
  number
>;

type Tween = { from: number; to: number; start: number; ms: number; linear: boolean };

const ease = (p: number) => (p < 0.5 ? 4 * p * p * p : 1 - (-2 * p + 2) ** 3 / 2);

export function reducedMotion(): boolean {
  return window.matchMedia("(prefers-reduced-motion: reduce)").matches;
}

export class LeafStage {
  readonly pose: Pose = {
    a: 0, b: 0, wipe: 0, aff: 0, beam: 9, scale: 1, ox: 0, oy: 0, rx: 0, ry: 0, rz: 0, dim: 0,
  };
  private readonly tweens = new Map<keyof Pose, Tween>();
  private readonly uniforms = new Map<string, WebGLUniformLocation | null>();
  private readonly still = reducedMotion();
  private readonly cleanUp = new AbortController();
  private readonly observers: { disconnect(): void }[] = [];
  private readonly count: number;
  private readonly program: WebGLProgram;
  private frame = 0;
  private visible = false;
  private height = 0;
  private ratio = 1;
  private pointer = { x: 0, y: 0 };
  private turn = { x: 0, y: 0 };

  /** Gives null when the browser has no WebGL 2 or the points do not load. */
  static async create(canvas: HTMLCanvasElement, count: number): Promise<LeafStage | null> {
    const gl = canvas.getContext("webgl2", { antialias: false, premultipliedAlpha: false });
    if (!gl) return null;
    try {
      const response = await fetch("/site/leaf-points.bin");
      if (!response.ok) return null;
      return new LeafStage(canvas, gl, await response.arrayBuffer(), count);
    } catch {
      return null;
    }
  }

  private constructor(
    private readonly canvas: HTMLCanvasElement,
    private readonly gl: WebGL2RenderingContext,
    points: ArrayBuffer,
    count: number,
  ) {
    this.count = Math.min(count, points.byteLength / 16);
    this.program = this.link();
    gl.useProgram(this.program);
    gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
    gl.bufferData(gl.ARRAY_BUFFER, points, gl.STATIC_DRAW);
    for (const { name, type, offset } of ATTRIBUTES) {
      const place = gl.getAttribLocation(this.program, name);
      gl.enableVertexAttribArray(place);
      gl.vertexAttribPointer(place, 4, gl[type], true, 16, offset);
    }
    gl.enable(gl.DEPTH_TEST);
    gl.enable(gl.BLEND);
    gl.blendFuncSeparate(gl.SRC_ALPHA, gl.ONE_MINUS_SRC_ALPHA, gl.ONE, gl.ONE_MINUS_SRC_ALPHA);

    const size = new ResizeObserver(() => this.resize());
    size.observe(canvas);
    const sight = new IntersectionObserver(([entry]) => {
      this.visible = !!entry?.isIntersecting;
      this.run();
    });
    sight.observe(canvas);
    this.observers.push(size, sight);
    window.addEventListener(
      "pointermove",
      (event) => {
        if (event.pointerType === "touch") return;
        this.pointer = {
          x: event.clientX / window.innerWidth - 0.5,
          y: event.clientY / window.innerHeight - 0.5,
        };
      },
      { signal: this.cleanUp.signal },
    );
  }

  /** Moves to a new pose. With reduced motion it jumps there. */
  to(pose: Partial<Pose>, ms = 1200, linear = false) {
    const start = performance.now();
    for (const [name, value] of Object.entries(pose) as [keyof Pose, number][]) {
      if (this.still || ms === 0) {
        this.tweens.delete(name);
        this.pose[name] = value;
      } else {
        this.tweens.set(name, { from: this.pose[name], to: value, start, ms, linear });
      }
    }
    if (this.still) this.draw(start);
  }

  /** Sends the scan line over the leaf once. */
  scan(ms = 2200) {
    if (this.still) return;
    this.pose.beam = 1.25;
    this.to({ beam: -1.25 }, ms);
  }

  destroy() {
    cancelAnimationFrame(this.frame);
    this.cleanUp.abort();
    this.observers.forEach((observer) => observer.disconnect());
    this.visible = false;
    this.gl.deleteProgram(this.program);
  }

  private link(): WebGLProgram {
    const { gl } = this;
    const program = gl.createProgram();
    for (const [type, source] of [
      [gl.VERTEX_SHADER, VERTEX],
      [gl.FRAGMENT_SHADER, FRAGMENT],
    ] as const) {
      const shader = gl.createShader(type);
      if (!shader) throw new Error("No shader");
      gl.shaderSource(shader, source);
      gl.compileShader(shader);
      gl.attachShader(program, shader);
    }
    gl.linkProgram(program);
    if (!gl.getProgramParameter(program, gl.LINK_STATUS)) {
      throw new Error(gl.getProgramInfoLog(program) ?? "The shader did not link");
    }
    return program;
  }

  private set(name: string, value: number) {
    if (!this.uniforms.has(name)) {
      this.uniforms.set(name, this.gl.getUniformLocation(this.program, name));
    }
    this.gl.uniform1f(this.uniforms.get(name) ?? null, value);
  }

  private resize() {
    const box = this.canvas.getBoundingClientRect();
    if (!box.width) return;
    this.ratio = Math.min(window.devicePixelRatio || 1, 2);
    this.height = box.height;
    this.canvas.width = box.width * this.ratio;
    this.canvas.height = box.height * this.ratio;
    this.draw(performance.now());
  }

  private run() {
    if (!this.visible || this.still || this.frame) return;
    this.frame = requestAnimationFrame((now) => {
      this.frame = 0;
      this.draw(now);
      this.run();
    });
  }

  private draw(now: number) {
    const { gl, canvas, pose } = this;
    if (!this.height) return;
    for (const [name, tween] of this.tweens) {
      const p = Math.min(1, Math.max(0, (now - tween.start) / tween.ms));
      pose[name] = tween.from + (tween.to - tween.from) * (tween.linear ? p : ease(p));
      if (p === 1) this.tweens.delete(name);
    }
    this.turn.x += (this.pointer.x - this.turn.x) * 0.06;
    this.turn.y += (this.pointer.y - this.turn.y) * 0.06;

    gl.viewport(0, 0, canvas.width, canvas.height);
    gl.clearColor(0, 0, 0, 0);
    gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
    for (const [name, value] of Object.entries(pose)) this.set(name, value);
    this.set("rx", pose.rx + this.turn.y * 0.35);
    this.set("ry", pose.ry + this.turn.x * 0.7 + Math.sin(now / 2600) * 0.09);
    this.set("t", this.still ? 3 : now / 1000);
    this.set("asp", canvas.width / canvas.height);
    const density = Math.sqrt(30000 / this.count);
    this.set("px", pose.scale * (this.height / 800) * 2.75 * this.ratio * density);
    gl.drawArrays(gl.POINTS, 0, this.count);
  }
}
