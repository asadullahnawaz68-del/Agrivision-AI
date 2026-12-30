"use client";

import { useEffect, useRef, useState } from "react";

import { reducedMotion } from "@/lib/leaf-stage";

const TIME = 1100;

/** A number that counts up to its value. A screen reader hears only the value. */
export function CountUp({ value }: { value?: number }) {
  const [shown, setShown] = useState(0);
  const last = useRef(0);

  useEffect(() => {
    if (value === undefined) return;
    const from = last.current;
    let frame = 0;
    let start = 0;
    const step = (now: number) => {
      start ||= now;
      const part = reducedMotion() ? 1 : Math.min(1, (now - start) / TIME);
      last.current = Math.round(from + (value - from) * (1 - (1 - part) ** 4));
      setShown(last.current);
      if (part < 1) frame = requestAnimationFrame(step);
    };
    frame = requestAnimationFrame(step);
    return () => cancelAnimationFrame(frame);
  }, [value]);

  if (value === undefined) return <span className="skeleton">00</span>;
  return (
    <>
      <span aria-hidden="true">{shown.toLocaleString("en")}</span>
      <span className="hidden">{value.toLocaleString("en")}</span>
    </>
  );
}
