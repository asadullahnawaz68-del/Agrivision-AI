"use client";

import Link from "next/link";
import { useEffect, useRef, useState, type ReactNode } from "react";

import { Icon } from "@/components/Icon";

import styles from "./dashboard.module.css";

/** A card of the overview. Its charts move when it comes into view for the first time. */
export function Panel(props: {
  title: string;
  note?: string;
  /** How many of the 12 columns it takes on a wide screen. */
  columns: 4 | 5 | 6 | 7 | 8 | 12;
  link?: { path: string; name: string };
  dark?: boolean;
  children: ReactNode;
}) {
  const card = useRef<HTMLElement>(null);
  const [seen, setSeen] = useState(false);

  useEffect(() => {
    if (!card.current) return;
    const sight = new IntersectionObserver(([entry]) => {
      if (!entry?.isIntersecting) return;
      setSeen(true);
      sight.disconnect();
    }, { threshold: 0.15 });
    sight.observe(card.current);
    return () => sight.disconnect();
  }, []);

  return (
    <section
      ref={card} data-seen={seen || undefined} style={{ gridColumn: `span ${props.columns}` }}
      className={`${styles.panel} ${props.dark ? styles.dark : ""}`}
    >
      <header>
        <div>
          <h2>{props.title}</h2>
          {props.note && <p>{props.note}</p>}
        </div>
        {props.link && (
          <Link href={props.link.path}>{props.link.name}<Icon name="next" size={18} /></Link>
        )}
      </header>
      {props.children}
    </section>
  );
}
