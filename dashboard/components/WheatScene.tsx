"use client";

import { useEffect, useRef } from "react";

import { WheatField } from "@/lib/wheat-field";

/**
 * The wheat field under the sky. `day` goes from 0 (dusk) to 1 (morning) and moves the sun up.
 * `sun` is its place from left (0) to right (1).
 */
export function WheatScene({ day, sun }: { day: number; sun?: number }) {
  const canvas = useRef<HTMLCanvasElement>(null);
  const field = useRef<WheatField>(null);

  useEffect(() => {
    if (!canvas.current) return;
    const scene = new WheatField(canvas.current, sun);
    field.current = scene;
    return () => scene.destroy();
  }, [sun]);

  useEffect(() => field.current?.setDay(day), [day, sun]);

  return <canvas ref={canvas} aria-hidden="true" />;
}
