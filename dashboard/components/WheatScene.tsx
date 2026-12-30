"use client";

import { useEffect, useRef } from "react";

import { WheatField } from "@/lib/wheat-field";

/** The sun comes up while `morning` is true. */
export function WheatScene({ morning }: { morning: boolean }) {
  const canvas = useRef<HTMLCanvasElement>(null);
  const field = useRef<WheatField>(null);

  useEffect(() => {
    if (!canvas.current) return;
    const scene = new WheatField(canvas.current);
    field.current = scene;
    return () => scene.destroy();
  }, []);

  useEffect(() => field.current?.setDay(morning ? 1 : 0.12), [morning]);

  return <canvas ref={canvas} aria-hidden="true" />;
}
