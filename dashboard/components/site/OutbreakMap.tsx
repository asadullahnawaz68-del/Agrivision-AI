"use client";

import { useEffect, useRef, useState } from "react";

import { Icon } from "@/components/Icon";
import { reducedMotion } from "@/lib/leaf-stage";

import styles from "./site.module.css";
import world from "./world.json";

const WEEKS = 4;
/** Share of the last week's cases that each region had in weeks 1 to 4. Example figures. */
const GROWTH = [[0.34, 0.58, 0.8, 1], [0.2, 0.45, 0.75, 1], [0.12, 0.4, 0.72, 1], [0.06, 0.27, 0.62, 1]];
const MOST = Math.max(...world.regions.map((region) => region.cases));
const LAND = [52, 92, 66];
const HOT = [255, 196, 84];

const casesIn = (region: number, week: number) =>
  Math.round((world.regions[region]?.cases ?? 0) * (GROWTH[region % GROWTH.length]?.[week] ?? 1));

/** For each dot of land: the regions near it and how strongly each one colours it. */
const DOTS = Array.from({ length: world.dots.length / 2 }, (_, i) => {
  const x = world.dots[i * 2] ?? 0;
  const y = world.dots[i * 2 + 1] ?? 0;
  const near = world.regions
    .map((region, index) => ({
      index,
      pull: Math.exp(-((x - region.x) ** 2 + (y - region.y) ** 2) / 1500),
    }))
    .filter(({ pull }) => pull > 0.03);
  return { x, y, near };
});

/** Example map of how an outbreak would show, week by week. It does not use real reports. */
export function OutbreakMap() {
  const box = useRef<HTMLDivElement>(null);
  const canvas = useRef<HTMLCanvasElement>(null);
  const levels = useRef(world.regions.map(() => 0));
  const [week, setWeek] = useState(WEEKS - 1);
  const [playing, setPlaying] = useState(false);
  const [picked, setPicked] = useState(0);

  // Plays once when the map comes into view.
  useEffect(() => {
    if (!box.current || reducedMotion()) return;
    const sight = new IntersectionObserver(([entry]) => {
      if (!entry?.isIntersecting) return;
      sight.disconnect();
      setWeek(0);
      setPlaying(true);
    }, { threshold: 0.35 });
    sight.observe(box.current);
    return () => sight.disconnect();
  }, []);

  useEffect(() => {
    if (!playing) return;
    const timer = setTimeout(() => {
      if (week < WEEKS - 1) setWeek(week + 1);
      else setPlaying(false);
    }, 1300);
    return () => clearTimeout(timer);
  }, [playing, week]);

  useEffect(() => {
    const element = canvas.current;
    const c = element?.getContext("2d");
    if (!element || !c) return;
    let frame = 0;

    const draw = () => {
      frame = 0;
      const width = element.getBoundingClientRect().width * Math.min(window.devicePixelRatio, 2);
      if (!width) return;
      if (element.width !== Math.round(width)) {
        element.width = Math.round(width);
        element.height = Math.round((width * world.height) / 1000);
      }
      let moving = false;
      levels.current = levels.current.map((level, i) => {
        const target = casesIn(i, week) / MOST;
        if (reducedMotion() || Math.abs(target - level) < 0.004) return target;
        moving = true;
        return level + (target - level) * 0.09;
      });
      const scale = width / 1000;
      c.clearRect(0, 0, element.width, element.height);
      for (const { x, y, near } of DOTS) {
        const heat = Math.min(1, 1.4 * Math.max(0, ...near.map(
          ({ index, pull }) => (levels.current[index] ?? 0) * pull,
        )));
        const colour = LAND.map((v, i) => Math.round(v + ((HOT[i] ?? v) - v) * heat));
        c.fillStyle = `rgb(${colour.join()})`;
        c.beginPath();
        c.arc(x * scale, y * scale, (1.75 + heat * 1.9) * scale, 0, 7);
        c.fill();
      }
      if (moving) frame = requestAnimationFrame(draw);
    };

    draw();
    const size = new ResizeObserver(() => (frame ||= requestAnimationFrame(draw)));
    size.observe(element);
    return () => {
      size.disconnect();
      cancelAnimationFrame(frame);
    };
  }, [week]);

  const region = world.regions[picked];
  return (
    <div ref={box}>
      <div className={styles.weeks}>
        <button
          className={styles.play} aria-label="Play four weeks"
          onClick={() => {
            setWeek(0);
            setPlaying(true);
          }}
        >
          <Icon name="play" />
        </button>
        {GROWTH.map((_, i) => (
          <button
            key={i} aria-pressed={i === week}
            onClick={() => {
              setPlaying(false);
              setWeek(i);
            }}
          >
            Week {i + 1}
          </button>
        ))}
        <p aria-live="polite">
          <b>{region?.name}</b> {casesIn(picked, week)} cases per 1,000 scans
        </p>
      </div>
      <div className={styles.map} style={{ aspectRatio: `1000 / ${world.height}` }}>
        <canvas ref={canvas} aria-hidden="true" />
        {world.regions.map(({ name, x, y }, i) => (
          <button
            key={name} aria-label={name} aria-pressed={i === picked} title={name}
            style={{ left: `${x / 10}%`, top: `${(y / world.height) * 100}%` }}
            onClick={() => setPicked(i)}
          >
            <i style={{ transform: `scale(${0.45 + casesIn(i, week) / MOST})` }} />
          </button>
        ))}
      </div>
    </div>
  );
}
