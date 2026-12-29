"use client";

import { useEffect, useRef } from "react";

import { dateText, type Change, type Entry } from "@/lib/kb-entries";
import { useList } from "@/lib/knowledge-base";

import styles from "./kb.module.css";

/** Who changed an entry, when, and which fields (KB-01). */
export function EntryHistory({ entry, onClose }: { entry: Entry; onClose: () => void }) {
  const dialog = useRef<HTMLDialogElement>(null);
  const { items, error } = useList<Change>(`/kb-entries/${entry.entry_id}/changes`);

  useEffect(() => dialog.current?.showModal(), []);

  return (
    <dialog ref={dialog} className={styles.details} onClose={onClose} aria-label="History">
      <h2>History</h2>
      {error && <p className="error" role="alert">{error}</p>}
      <dl>
        {items?.map((change) => (
          <div key={change.changed_at}>
            <dt>{dateText(change.changed_at)}</dt>
            <dd>
              {change.action === "created"
                ? `Added by ${change.editor_name}`
                : `${change.editor_name} changed: ${change.fields.join(", ").replaceAll("_", " ")}`}
            </dd>
          </div>
        ))}
      </dl>
      <button onClick={onClose}>Close</button>
    </dialog>
  );
}
