import type { ReactNode } from "react";

import { Logo } from "./Logo";

/** Full-page message, used when the dashboard cannot be opened. */
export function Notice(props: { title: string; text: string; children?: ReactNode }) {
  return (
    <main className="notice">
      <Logo />
      <h1>{props.title}</h1>
      <p>{props.text}</p>
      <div className="row">{props.children}</div>
    </main>
  );
}
