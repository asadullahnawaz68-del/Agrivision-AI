"use client";

import { useEffect, useRef, useState, type FormEvent, type ReactNode } from "react";

import { errorText } from "@/lib/knowledge-base";

import styles from "./kb.module.css";

/** Side panel with a form. It stays open and shows the message when saving fails. */
export function Drawer(props: {
  title: string;
  onClose: () => void;
  onSave: (form: FormData) => Promise<void>;
  children: ReactNode;
}) {
  const dialog = useRef<HTMLDialogElement>(null);
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  useEffect(() => dialog.current?.showModal(), []);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = new FormData(event.currentTarget);
    setBusy(true);
    setError("");
    try {
      await props.onSave(form);
      props.onClose();
    } catch (e) {
      setError(errorText(e));
      setBusy(false);
    }
  }

  return (
    <dialog ref={dialog} className={styles.drawer} onClose={props.onClose} aria-label={props.title}>
      <form onSubmit={submit}>
        <h2>{props.title}</h2>
        <div className={styles.fields}>{props.children}</div>
        {error && <p className="error" role="alert">{error}</p>}
        <div className={styles.actions}>
          <button type="button" onClick={props.onClose}>Cancel</button>
          <button className="primary" disabled={busy}>{busy ? "Saving…" : "Save"}</button>
        </div>
      </form>
    </dialog>
  );
}
