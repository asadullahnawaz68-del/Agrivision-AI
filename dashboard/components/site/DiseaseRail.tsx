"use client";

import Image from "next/image";
import { useRef } from "react";

import { Icon } from "@/components/Icon";
import { reducedMotion } from "@/lib/leaf-stage";

import diseases from "./diseases.json";
import styles from "./site.module.css";

export function DiseaseRail() {
  const rail = useRef<HTMLDivElement>(null);

  function move(cards: number) {
    rail.current?.scrollBy({
      left: cards * 310,
      behavior: reducedMotion() ? "auto" : "smooth",
    });
  }

  return (
    <section className={styles.diseases} id="diseases">
      <div className={styles.head}>
        <h2>Eight diseases, three crops</h2>
        <div className="row">
          <button className={styles.round} aria-label="Previous diseases" onClick={() => move(-1)}>
            <Icon name="back" />
          </button>
          <button className={styles.round} aria-label="Next diseases" onClick={() => move(1)}>
            <Icon name="next" />
          </button>
        </div>
      </div>
      <div className={styles.rail} ref={rail} tabIndex={0} role="group" aria-label="Diseases">
        {diseases.map(({ image, crop, name, nameUr, look }) => (
          <article key={image}>
            <Image
              src={`/site/${image}.jpg`} alt={`${crop} leaf with ${name.toLowerCase()}`}
              width={640} height={800} unoptimized
            />
            <div>
              <p>{crop}</p>
              <h3>{name}</h3>
              <span dir="rtl" lang="ur">{nameUr}</span>
              <p>{look}</p>
            </div>
          </article>
        ))}
      </div>
    </section>
  );
}
