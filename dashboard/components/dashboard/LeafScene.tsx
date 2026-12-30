"use client";

import { useEffect, useRef } from "react";

import { LeafStage } from "@/lib/leaf-stage";

const PARTICLES = 16000;
const SCAN = 2600;
const EVERY = 7000;

/** The 3D leaf of the website, scanned again and again. */
export function LeafScene() {
  const canvas = useRef<HTMLCanvasElement>(null);

  useEffect(() => {
    if (!canvas.current) return;
    let stage: LeafStage | null = null;
    let timer: ReturnType<typeof setInterval> | undefined;
    let gone = false;
    let hot = false;

    void LeafStage.create(canvas.current, PARTICLES).then((created) => {
      if (gone) return created?.destroy();
      if (!created) return;
      stage = created;
      created.to({ a: 1, b: 1, dim: 1, rx: 0.05, ry: -0.45, rz: -0.6, scale: 1.55 }, 1900);
      const scan = () => {
        hot = !hot;
        created.scan(SCAN);
        created.to({ wipe: hot ? 1 : 0 }, SCAN);
      };
      timer = setInterval(scan, EVERY);
    });
    return () => {
      gone = true;
      clearInterval(timer);
      stage?.destroy();
    };
  }, []);

  return <canvas ref={canvas} aria-hidden="true" />;
}
