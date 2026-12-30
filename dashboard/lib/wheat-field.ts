/** The moving wheat field of the sign-in page, drawn on a canvas. Day 0 is dusk, day 1 is morning. */

import { reducedMotion } from "./leaf-stage";

type Stalk = { x: number; y: number; length: number; phase: number; leaf: number };
type Row = { depth: number; size: number; stalks: Stalk[] };
type Layer = { sky: HTMLCanvasElement; land: HTMLCanvasElement };

const HORIZON = 0.62;
const ROWS = 7;
const STEMS = ["#a8a848", "#93a03c", "#7d9634", "#6a8b2e", "#578028", "#457423", "#35671e"];

function context(canvas: HTMLCanvasElement): CanvasRenderingContext2D {
  const c = canvas.getContext("2d");
  if (!c) throw new Error("No canvas");
  return c;
}

function sheet(width: number, height: number): HTMLCanvasElement {
  const canvas = document.createElement("canvas");
  canvas.width = Math.max(1, width);
  canvas.height = Math.max(1, height);
  return canvas;
}

function drawEar(): HTMLCanvasElement {
  const canvas = sheet(60, 150);
  const c = context(canvas);
  c.lineCap = "round";
  c.strokeStyle = "#e7c469";
  c.lineWidth = 1.6;
  for (let i = 0; i < 6; i++) {
    for (const side of [-1, 1]) {
      const y = 62 + i * 13;
      c.beginPath();
      c.moveTo(30 + side * 5, y);
      c.quadraticCurveTo(30 + side * 13, y - 30, 30 + side * (17 - i), y - 58);
      c.stroke();
    }
  }
  const grain = c.createLinearGradient(-6, 0, 6, 0);
  grain.addColorStop(0, "#fbd875");
  grain.addColorStop(1, "#b9791f");
  for (let i = 6; i >= 0; i--) {
    for (const side of [1, -1]) {
      c.save();
      c.translate(30 + side * 7, 56 + i * 13);
      c.rotate(side * 0.42);
      c.fillStyle = grain;
      c.beginPath();
      c.ellipse(0, 0, 6.2, 12, 0, 0, 7);
      c.fill();
      c.restore();
    }
  }
  return canvas;
}

export class WheatField {
  private readonly c: CanvasRenderingContext2D;
  private readonly ear = drawEar();
  private readonly still = reducedMotion();
  private readonly observers: { disconnect(): void }[] = [];
  private rows: Row[] = [];
  private dusk?: Layer;
  private morning?: Layer;
  private shade?: CanvasGradient;
  private w = 0;
  private h = 0;
  private day = 0.12;
  private target = 0.12;
  private visible = false;
  private frame = 0;

  constructor(
    private readonly canvas: HTMLCanvasElement,
    private readonly sun = 0.86,
  ) {
    this.c = context(canvas);
    const size = new ResizeObserver(() => this.resize());
    size.observe(canvas);
    const sight = new IntersectionObserver(([entry]) => {
      this.visible = !!entry?.isIntersecting;
      this.run();
    });
    sight.observe(canvas);
    this.observers.push(size, sight);
  }

  setDay(day: number) {
    this.target = day;
    if (this.still) {
      this.day = day;
      this.draw(0);
    }
  }

  destroy() {
    this.visible = false;
    cancelAnimationFrame(this.frame);
    this.observers.forEach((observer) => observer.disconnect());
  }

  private run() {
    if (!this.visible || this.still || this.frame) return;
    this.frame = requestAnimationFrame((now) => {
      this.frame = 0;
      this.day += (this.target - this.day) * 0.035;
      this.draw(now / 1000);
      this.run();
    });
  }

  private resize() {
    const box = this.canvas.getBoundingClientRect();
    if (!box.width) return;
    const ratio = Math.min(window.devicePixelRatio || 1, 1.5);
    this.w = box.width;
    this.h = box.height;
    this.canvas.width = this.w * ratio;
    this.canvas.height = this.h * ratio;
    this.c.setTransform(ratio, 0, 0, ratio, 0, 0);
    this.plant();

    // Darker behind the words, which are at the top left.
    this.shade = this.c.createLinearGradient(0, 0, this.w * 0.6, this.h);
    this.shade.addColorStop(0, "rgba(6,35,27,.84)");
    this.shade.addColorStop(0.6, "rgba(6,35,27,.45)");
    this.shade.addColorStop(1, "rgba(6,35,27,.1)");
    this.dusk = this.paint(false);
    this.morning = this.paint(true);
    this.draw(this.still ? 0 : performance.now() / 1000);
  }

  /** The same seed each time, so the field does not jump when the window changes. */
  private plant() {
    let seed = 7;
    const random = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
    const horizon = this.h * HORIZON;
    const scale = Math.max(0.42, Math.min(0.72, this.h / 1000));
    this.rows = Array.from({ length: ROWS }, (_, i) => {
      const depth = i / (ROWS - 1);
      const size = (0.2 + depth * depth * 1.05) * scale;
      const y = horizon + (this.h - horizon) * (0.04 + depth ** 1.35 * 1.12);
      const stalks: Stalk[] = [];
      for (let x = -20; x < this.w + 20; x += (5 + size * 24) * (0.6 + random() * 0.8)) {
        stalks.push({
          x,
          y: y + random() * 22 * size,
          length: (120 + random() * 46) * size,
          phase: random() * 6,
          leaf: random(),
        });
      }
      return { depth, size, stalks };
    });
  }

  private paint(morning: boolean): Layer {
    const { w, h } = this;
    const horizon = h * HORIZON;
    const sky = sheet(w, h);
    const land = sheet(w, h);
    const fill = (canvas: HTMLCanvasElement, from: number, to: number, stops: string[]) => {
      const c = context(canvas);
      const gradient = c.createLinearGradient(0, from, 0, to);
      stops.forEach((colour, i) => gradient.addColorStop(i / (stops.length - 1), colour));
      c.fillStyle = gradient;
      c.fillRect(0, from, w, h - from);
    };
    fill(sky, 0, horizon, morning
      ? ["#1c7a6e", "#6fb596", "#ffe7a0"]
      : ["#08241d", "#22563f", "#e39a44"]);

    const c = context(land);
    const hill = (y: number, height: number, wave: number, colour: string) => {
      c.fillStyle = colour;
      c.beginPath();
      c.moveTo(0, h);
      for (let x = 0; x <= w + 20; x += 20) {
        c.lineTo(x, y + Math.sin(x * wave + height * 9) * height
          + Math.sin(x * wave * 2.3) * height * 0.5);
      }
      c.lineTo(w + 20, h);
      c.fill();
    };
    hill(horizon - h * 0.05, h * 0.022, 0.0042, morning ? "#a9cf92" : "#4b6b3a");
    hill(horizon - h * 0.012, h * 0.014, 0.007, morning ? "#6da65c" : "#2a4d2b");
    fill(land, horizon + h * 0.012, h, morning
      ? ["#c9b553", "#7f9a35", "#234f1d"]
      : ["#8d7a33", "#4b6524", "#10300f"]);
    if (this.shade) {
      c.globalCompositeOperation = "source-atop";
      c.fillStyle = this.shade;
      c.fillRect(0, 0, w, h);
    }
    return { sky, land };
  }

  private draw(time: number) {
    const { c, w, h, day, dusk, morning, shade } = this;
    if (!dusk || !morning || !shade) return;
    const horizon = h * HORIZON;

    c.globalAlpha = 1;
    c.drawImage(dusk.sky, 0, 0, w, h);
    c.globalAlpha = day;
    c.drawImage(morning.sky, 0, 0, w, h);
    c.globalAlpha = 1;
    c.fillStyle = shade;
    c.fillRect(0, 0, w, h);
    this.drawSun(w * this.sun, horizon + h * 0.03 - day * h * 0.34);
    c.drawImage(dusk.land, 0, 0, w, h);
    c.globalAlpha = day;
    c.drawImage(morning.land, 0, 0, w, h);
    c.globalAlpha = 1;
    for (const row of this.rows) this.drawRow(row, time);

    const night = c.createLinearGradient(0, horizon - h * 0.06, 0, horizon + h * 0.16);
    night.addColorStop(0, "rgba(6,35,27,0)");
    night.addColorStop(1, "rgba(6,35,27,1)");
    c.globalAlpha = (1 - day) * 0.5;
    c.fillStyle = night;
    c.fillRect(0, horizon - h * 0.06, w, h);
    c.globalAlpha = 1;
  }

  private drawSun(x: number, y: number) {
    const { c, w, h } = this;
    const radius = Math.min(w, h) * 0.075;
    const glow = c.createRadialGradient(x, y, radius * 0.5, x, y, radius * 7);
    glow.addColorStop(0, "rgba(255,226,140,.75)");
    glow.addColorStop(1, "rgba(255,214,120,0)");
    c.fillStyle = glow;
    c.fillRect(0, 0, w, h);
    c.fillStyle = "#fff3c4";
    c.beginPath();
    c.arc(x, y, radius, 0, 7);
    c.fill();
  }

  private drawRow({ depth, size, stalks }: Row, time: number) {
    const { c } = this;
    c.lineCap = "round";
    c.strokeStyle = STEMS[Math.round(depth * (ROWS - 1))] ?? "#457423";
    c.lineWidth = Math.max(0.9, 3.4 * size);
    c.beginPath();
    const tips = stalks.map(({ x, y, length, phase, leaf }) => {
      const gust = Math.sin(time * 0.9 - x * 0.0052) * 0.5 + 0.5;
      const bend = (7 + gust * 24 + Math.sin(time * 2.1 + phase) * 4) * size * 1.15;
      const tip = { x: x + bend, y: y - length + bend * 0.18, angle: bend / (length * 0.62) };
      c.moveTo(x, y + 30 * size);
      c.quadraticCurveTo(x + bend * 0.1, y - length * 0.55, tip.x, tip.y);
      if (leaf > 0.45) {
        const side = leaf > 0.72 ? 1 : -1;
        c.moveTo(x, y - length * 0.2);
        c.quadraticCurveTo(
          x + side * 20 * size + bend * 0.3, y - length * 0.72,
          x + side * 34 * size + bend * 0.6, y - length * 0.5,
        );
      }
      return tip;
    });
    c.stroke();
    const width = 30 * size;
    const height = 75 * size;
    for (const { x, y, angle } of tips) {
      c.save();
      c.translate(x, y);
      c.rotate(angle);
      c.drawImage(this.ear, -width / 2, -height * 0.82, width, height);
      c.restore();
    }
  }
}
