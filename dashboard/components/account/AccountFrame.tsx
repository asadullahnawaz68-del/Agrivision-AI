"use client";

import Link from "next/link";
import type { ReactNode } from "react";

import { Logo } from "@/components/Logo";
import { WheatScene } from "@/components/WheatScene";

/** The wheat field next to a form: the sign-in, sign-up and account pages. */
export function AccountFrame(props: {
  title: string; text: string; morning?: boolean; children: ReactNode;
}) {
  return (
    <main className="login">
      <section className="login-side">
        <WheatScene day={props.morning ? 1 : 0.12} />
        <Link href="/" aria-label="AgriVision AI website"><Logo /></Link>
        <div>
          <h1>{props.title}</h1>
          <p>{props.text}</p>
        </div>
      </section>
      <section className="login-main">{props.children}</section>
    </main>
  );
}
