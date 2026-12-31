import type { Metadata } from "next";
import Link from "next/link";

import { Logo } from "@/components/Logo";
import styles from "@/components/scan/scan.module.css";
import { Scanner } from "@/components/scan/Scanner";
import site from "@/components/site/site.module.css";

export const metadata: Metadata = {
  title: "Scan a leaf | AgriVision AI",
  description: "Take a photo of a wheat, rice or cotton leaf and check if it is good enough.",
};

const TIPS = [
  "One leaf only, on a plain background",
  "Let the leaf fill the frame",
  "Daylight, without your shadow on the leaf",
];

/** Public, like the website: nobody has to sign in to check a photo. */
export default function ScanPage() {
  return (
    <main className={styles.page}>
      <header className={styles.top}>
        <Link href="/" aria-label="AgriVision AI website"><Logo /></Link>
        <nav className="row" aria-label="Account">
          <Link className={site.line} href="/login" prefetch={false}>Sign in</Link>
          <Link className={site.gold} href="/sign-up" prefetch={false}>Create account</Link>
        </nav>
      </header>
      <div className={styles.columns}>
        <section className={styles.about}>
          <h1>Scan a leaf</h1>
          <p>
            Take a photo of a wheat, rice or cotton leaf. We check if it is sharp, has enough light
            and shows a leaf that we know.
          </p>
          <ul>{TIPS.map((tip) => <li key={tip}>{tip}</li>)}</ul>
          <p className={styles.note}>
            This page does not name a disease yet. Our disease model has not reached its accuracy
            target, and we do not want to show you a guess.
          </p>
          <p className={styles.note}>
            Your photo is sent to our server for this check only. It is not saved, and its location
            is removed first.
          </p>
        </section>
        <Scanner />
      </div>
    </main>
  );
}
