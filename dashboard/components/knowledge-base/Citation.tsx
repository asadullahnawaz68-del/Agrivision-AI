"use client";

import { useRef } from "react";

import type { Source } from "@/lib/knowledge-base";

import styles from "./kb.module.css";

/** A source chip. Tapping it shows where the information comes from (KB-02). */
export function Citation({ source }: { source: Source }) {
  const dialog = useRef<HTMLDialogElement>(null);
  return (
    <>
      <button className={styles.citation} onClick={() => dialog.current?.showModal()}>
        {source.title}
      </button>
      <dialog ref={dialog} className={styles.details} aria-label="Source details">
        <h2>{source.title}</h2>
        <dl>
          <dt>Organisation</dt>
          <dd>{source.organisation}</dd>
          <dt>Year</dt>
          <dd>{source.year}</dd>
          {source.url && (
            <>
              <dt>Link</dt>
              <dd>
                <a href={source.url} target="_blank" rel="noreferrer">{source.url}</a>
              </dd>
            </>
          )}
        </dl>
        <button onClick={() => dialog.current?.close()}>Close</button>
      </dialog>
    </>
  );
}
