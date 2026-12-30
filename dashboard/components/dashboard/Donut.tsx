"use client";

import { useState } from "react";

import { CountUp } from "./CountUp";
import styles from "./dashboard.module.css";

export type Slice = { name: string; value: number; colour: string };

const RADIUS = 42;
const GAP = 1.4;

/** Shares of a whole. The list beside it names every colour and gives the numbers. */
export function Donut({ slices, unit }: { slices: Slice[]; unit: string }) {
  const [picked, setPicked] = useState<string>();
  const total = slices.reduce((sum, { value }) => sum + value, 0);
  const chosen = slices.find(({ name }) => name === picked);
  const filled = slices.filter(({ value }) => value > 0);

  return (
    <div className={styles.donut} onPointerLeave={() => setPicked(undefined)}>
      <div>
        <svg viewBox="0 0 100 100" aria-hidden="true">
          <circle cx="50" cy="50" r={RADIUS} />
          {filled.map(({ name, value, colour }, i) => {
            const before = filled.slice(0, i).reduce((sum, slice) => sum + slice.value, 0);
            const share = (value / total) * 100;
            const length = filled.length > 1 ? Math.max(0.5, share - GAP) : 100;
            return (
              <circle
                key={name} cx="50" cy="50" r={RADIUS} pathLength={100}
                strokeDasharray={`${length} 100`} strokeDashoffset={-(before / total) * 100}
                style={{ stroke: colour, animationDelay: `${0.25 + i * 0.16}s` }}
                data-dim={(picked !== undefined && picked !== name) || undefined}
                onPointerEnter={() => setPicked(name)}
              />
            );
          })}
        </svg>
        <p>
          <strong><CountUp value={chosen?.value ?? total} /></strong>
          <small>{chosen?.name ?? unit}</small>
        </p>
      </div>
      <ul>
        {slices.map(({ name, value, colour }) => (
          <li
            key={name} onPointerEnter={() => setPicked(name)}
            data-dim={(picked !== undefined && picked !== name) || undefined}
          >
            <i style={{ background: colour }} />
            <span>{name}</span>
            <b>{value}</b>
          </li>
        ))}
      </ul>
    </div>
  );
}
