"use client";

import { useState, type PointerEvent } from "react";

import { count, dayText, type ScanFigures } from "@/lib/scan-figures";

import styles from "./dashboard.module.css";

const WIDTH = 600;
const HEIGHT = 200;

/** Scans on each day. Pointing at a day, or the arrow keys, shows its number. */
export function ScanChart({ days }: { days: ScanFigures["days"] }) {
  const [picked, setPicked] = useState<number>();
  const top = Math.max(4, ...days.map(({ scans }) => scans));
  const points = days.map(({ scans }, i) => ({
    x: (i / (days.length - 1)) * WIDTH,
    y: HEIGHT - (scans / top) * HEIGHT,
  }));
  const line = points.map(({ x, y }, i) => `${i ? "L" : "M"}${x.toFixed(1)} ${y.toFixed(1)}`).join("");
  const day = picked === undefined ? undefined : days[picked];
  const point = picked === undefined ? undefined : points[picked];
  const total = days.reduce((sum, { scans }) => sum + scans, 0);

  function follow(event: PointerEvent<HTMLDivElement>) {
    const box = event.currentTarget.getBoundingClientRect();
    const part = (event.clientX - box.left) / box.width;
    setPicked(Math.round(Math.min(1, Math.max(0, part)) * (days.length - 1)));
  }

  return (
    <div className={styles.chart}>
      <div
        className={styles.plot} role="img" tabIndex={0}
        aria-label={day
          ? `${dayText(day.day)}: ${count(day.scans, "scan")}`
          : `${count(total, "scan")} in ${days.length} days, at most ${top} on one day`}
        onPointerMove={follow} onPointerDown={follow} onPointerLeave={() => setPicked(undefined)}
        onBlur={() => setPicked(undefined)}
        onKeyDown={({ key }) => {
          if (key !== "ArrowLeft" && key !== "ArrowRight") return;
          const next = (picked ?? days.length) + (key === "ArrowLeft" ? -1 : 1);
          setPicked(Math.min(days.length - 1, Math.max(0, next)));
        }}
      >
        <svg viewBox={`0 0 ${WIDTH} ${HEIGHT}`} preserveAspectRatio="none" aria-hidden="true">
          <defs>
            <linearGradient id="scan-fill" x1="0" y1="0" x2="0" y2="1">
              <stop offset="0" stopColor="#f9b52b" stopOpacity="0.42" />
              <stop offset="1" stopColor="#f9b52b" stopOpacity="0" />
            </linearGradient>
          </defs>
          {[0, 0.5, 1].map((part) => (
            <path key={part} d={`M0 ${HEIGHT * part}H${WIDTH}`} className={styles.grid} />
          ))}
          <path d={`${line}V${HEIGHT}H0Z`} fill="url(#scan-fill)" className={styles.area} />
          <path d={line} className={styles.line} pathLength={1} />
        </svg>
        <span className={styles.scale}>{top}</span>
        {day && point && (
          <div
            className={styles.pick}
            style={{ left: `${(point.x / WIDTH) * 100}%` }}
          >
            <i style={{ top: `${(point.y / HEIGHT) * 100}%` }} />
            <p data-side={point.x > WIDTH / 2 ? "left" : "right"}>
              <b>{count(day.scans, "scan")}</b>{dayText(day.day)}
            </p>
          </div>
        )}
      </div>
      <p className={styles.ends}>
        <span>{dayText(days[0]?.day ?? "")}</span><span>{dayText(days.at(-1)?.day ?? "")}</span>
      </p>
    </div>
  );
}
