"use client";

import Link from "next/link";
import { useCallback, useEffect, useRef, useState } from "react";

import { Icon } from "@/components/Icon";
import { LeafStage, reducedMotion, type Pose } from "@/lib/leaf-stage";

import styles from "./site.module.css";

const SEEN_KEY = "agrivision-intro-seen";

const STEPS = [
  {
    title: "Take one clear photo",
    text: "The app first checks blur, light and whether the picture is really a leaf. A bad photo is stopped here with advice on how to retake it.",
  },
  {
    title: "The model names the disease",
    text: "Detection runs on the phone itself. It shows its confidence, and when it is not sure it says so and lists the closest possibilities.",
  },
  {
    title: "See why it decided that",
    text: "The heat map marks the part of the leaf that the model looked at, so the farmer and the officer can judge the answer for themselves.",
  },
  {
    title: "Measure the damage",
    text: "The affected area is separated from the healthy leaf and given as a share of the whole leaf, with a low, moderate or high level.",
  },
];

/** The leaf for the opening screen and for each step, in the order of the page. */
const POSES: Partial<Pose>[] = [
  { ry: -0.35, rz: -0.55, rx: 0.05, wipe: 0, aff: 0 },
  { ry: 0.1, rz: -0.25, rx: 0, wipe: 0, aff: 0 },
  { ry: 0.5, rz: -0.15, rx: 0.1, wipe: 0, aff: 0 },
  { ry: -0.35, rz: -0.3, rx: 0.05, wipe: 1, aff: 0 },
  { ry: -0.65, rz: -0.2, rx: 0.12, wipe: 0, aff: 1 },
];

const EXAMPLES = [
  { title: "Leaf rust", titleUr: "بھوری کنگی", text: "Example result, 92% confidence", level: 0.92 },
  { title: "Photo accepted", titleUr: "", text: "Sharp, bright, one leaf", level: 1 },
  { title: "Leaf rust", titleUr: "بھوری کنگی", text: "Example result, 92% confidence", level: 0.92 },
  { title: "Heat map", titleUr: "", text: "Red shows where the model looked", level: 0.92 },
  { title: "Affected area", titleUr: "", text: "Example: 18% of the leaf, moderate", level: 0.18 },
];

const isWide = () => window.innerWidth > 860;
const place = (): Partial<Pose> =>
  isWide() ? { ox: 0.4, oy: 0.02, scale: 1.72 } : { ox: 0, oy: 0.44, scale: 0.86 };

/** Runs the opening film. `alive` turns false when the visitor skips it or leaves. */
async function playIntro(stage: LeafStage, setCaption: (text: string) => void, alive: () => boolean) {
  const wide = isWide();
  const wait = (ms: number) => new Promise((done) => setTimeout(done, ms));
  const scenes: [number, () => void][] = [
    [0, () => {
      stage.to({
        a: 0, b: 0, wipe: 0, aff: 0, ox: 0, oy: 0, rx: 0.35, ry: 0, rz: 0, dim: 0, beam: 9,
        scale: wide ? 1.05 : 0.62,
      }, 0);
      stage.to({ dim: 1 }, 900);
      stage.to({ ry: 1.2 }, 3200, true);
      setCaption("Wheat. Rice. Cotton.");
    }],
    [2300, () => stage.to({ a: 1, rx: 0.3, ry: 0.15, scale: wide ? 1.35 : 0.8 }, 2300)],
    [900, () => setCaption("Fields around the world")],
    [2900, () => {
      stage.to({ b: 1, rx: 0.05, ry: -0.4, rz: -0.5, oy: 0.07, scale: wide ? 1.8 : 1.05 }, 2300);
    }],
    [1000, () => setCaption("One photo of one leaf")],
    [1900, () => {
      stage.scan(1900);
      stage.to({ wipe: 1 }, 1900);
    }],
    [1000, () => setCaption("The disease, found")],
    [1500, () => undefined],
  ];
  for (const [pause, scene] of scenes) {
    await wait(pause);
    if (!alive()) return;
    scene();
  }
}

/** The opening of the website: a fixed 3D stage with the first screen and four steps over it. */
export function Story() {
  const canvas = useRef<HTMLCanvasElement>(null);
  const over = useRef<HTMLDivElement>(null);
  const stage = useRef<LeafStage>(null);
  const film = useRef(0);
  const [playing, setPlaying] = useState(false);
  const [caption, setCaption] = useState("");
  const [step, setStep] = useState(0);

  const finish = useCallback(() => {
    film.current++;
    setPlaying(false);
    try {
      sessionStorage.setItem(SEEN_KEY, "1");
    } catch {
      // Without storage the film only plays again on the next visit.
    }
  }, []);

  const play = useCallback(() => {
    if (!stage.current || reducedMotion()) return;
    const run = ++film.current;
    window.scrollTo(0, 0);
    setPlaying(true);
    void playIntro(stage.current, setCaption, () => film.current === run).then(() => {
      if (film.current === run) finish();
    });
  }, [finish]);

  useEffect(() => {
    if (!canvas.current) return;
    let gone = false;
    void LeafStage.create(canvas.current, isWide() ? 30000 : 18000).then((created) => {
      if (!created) return;
      if (gone) return created.destroy();
      stage.current = created;
      let seen = reducedMotion() || window.scrollY > 0;
      try {
        seen ||= sessionStorage.getItem(SEEN_KEY) !== null;
      } catch {
        seen = true;
      }
      if (seen) {
        created.to({ a: 1, b: 1, ...place(), ...POSES[0] }, 0);
        created.to({ dim: 1 }, 900);
      } else {
        play();
      }
    });
    return () => {
      gone = true;
      film.current++;
      stage.current?.destroy();
      stage.current = null;
    };
  }, [play]);

  // The page must not scroll under the film, and Escape skips it.
  useEffect(() => {
    if (!playing) return;
    document.documentElement.style.overflow = "hidden";
    const skip = (event: KeyboardEvent) => event.key === "Escape" && finish();
    window.addEventListener("keydown", skip);
    return () => {
      document.documentElement.style.overflow = "";
      window.removeEventListener("keydown", skip);
    };
  }, [playing, finish]);

  useEffect(() => {
    const follow = () => {
      if (!over.current) return;
      const screens = -over.current.getBoundingClientRect().top / window.innerHeight;
      setStep(Math.max(0, Math.min(POSES.length - 1, Math.round(screens))));
    };
    follow();
    window.addEventListener("scroll", follow, { passive: true });
    return () => window.removeEventListener("scroll", follow);
  }, []);

  useEffect(() => {
    if (playing) return;
    const settle = () => stage.current?.to({ a: 1, b: 1, dim: 1, ...place(), ...POSES[step] }, 1500);
    settle();
    window.addEventListener("resize", settle);
    if (step === 1 || step === 2) stage.current?.scan();
    // The first screen keeps showing a scan.
    let hot = false;
    const loop = step === 0 && !reducedMotion() && setInterval(() => {
      hot = !hot;
      stage.current?.scan(2400);
      stage.current?.to({ wipe: hot ? 1 : 0 }, 2400);
    }, 5200);
    return () => {
      window.removeEventListener("resize", settle);
      if (loop) clearInterval(loop);
    };
  }, [step, playing]);

  const example = EXAMPLES[step] ?? EXAMPLES[0]!;
  return (
    <section className={`${styles.story} ${playing ? styles.playing : ""}`}>
      <div className={styles.stage}>
        <canvas ref={canvas} aria-hidden="true" />
        <div className={styles.result} aria-hidden="true">
          <div>
            <b>{example.title}</b>
            <span dir="rtl" lang="ur">{example.titleUr}</span>
          </div>
          <small>{example.text}</small>
          <div className="meter"><i style={{ transform: `scaleX(${example.level})` }} /></div>
        </div>
        {playing && (
          <div className={styles.intro}>
            <p key={caption}>
              {caption.split(" ").map((word, i) => (
                <span key={i}><i style={{ animationDelay: `${i * 70}ms` }}>{word}</i>{" "}</span>
              ))}
            </p>
            <div className={styles.progress}><i /></div>
            <button onClick={finish}>Skip intro</button>
          </div>
        )}
      </div>
      <div className={styles.over} ref={over} inert={playing}>
        <div className={styles.pane}>
          <h1><span><i>Photograph a leaf.</i></span> <span><i>Know the disease.</i></span></h1>
          <p>
            AgriVision AI checks wheat, rice and cotton leaves on the phone, even without internet,
            and explains the result in Urdu and English.
          </p>
          <div className="row">
            <Link className={styles.gold} href="/scan"><Icon name="camera" />Scan a leaf</Link>
            <Link className={styles.line} href="/login" prefetch={false}>Open the dashboard</Link>
            <button className={styles.line} onClick={play}><Icon name="play" />Replay intro</button>
          </div>
        </div>
        <ol id="how-it-works">
          {STEPS.map(({ title, text }) => (
            <li className={styles.pane} key={title}>
              <h2>{title}</h2>
              <p>{text}</p>
            </li>
          ))}
        </ol>
      </div>
    </section>
  );
}
