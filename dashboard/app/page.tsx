import type { Metadata } from "next";
import Image from "next/image";
import Link from "next/link";

import { Logo } from "@/components/Logo";
import { DiseaseRail } from "@/components/site/DiseaseRail";
import { OutbreakMap } from "@/components/site/OutbreakMap";
import styles from "@/components/site/site.module.css";
import { Story } from "@/components/site/Story";

export const metadata: Metadata = {
  title: "AgriVision AI: know the disease from one leaf photo",
  description: "Checks wheat, rice and cotton leaves for disease on the phone, even without internet.",
};

const TEAM = [
  "Muhammad Shahzaib Sarfaraz",
  "Muhammad Anas Abbas Khan",
  "Salman Tayyab",
  "Asad Ullah Nawaz",
];

/** The public website. Everything after sign-in is under /overview and the other menu pages. */
export default function WebsitePage() {
  return (
    <main className={styles.site}>
      <header className={styles.nav}>
        <Logo />
        <nav aria-label="Website">
          <Link href="/scan">Scan a leaf</Link>
          <a href="#how-it-works">How it works</a>
          <a href="#dashboard">Dashboard</a>
          <a href="#diseases">Diseases</a>
          <a href="#map">World map</a>
        </nav>
        <Link className={styles.line} href="/login" prefetch={false}>Sign in</Link>
        <Link className={styles.gold} href="/sign-up" prefetch={false}>Create account</Link>
      </header>
      <Story />

      <section className={styles.showcase} id="dashboard">
        <h2>One screen for every growing region</h2>
        <p>Officers manage verified advice here, and farmers get the answer in their hand.</p>
        <div className={styles.screens}>
          <Image
            src="/site/dashboard.jpg" alt="The dashboard overview, with diseases, accounts and advice entries"
            width={1360} height={850} unoptimized
          />
          <Image
            src="/site/app.jpg" alt="The home screen of the app, with the button to scan a leaf"
            width={540} height={1200} unoptimized
          />
        </div>
      </section>

      <DiseaseRail />

      <section className={styles.outbreaks} id="map">
        <div>
          <h2>Every scan helps the next farm</h2>
          <p>
            This is how leaf rust would build up region by region, so that farmers can be warned
            before it reaches them. The figures are examples, not real reports.
          </p>
        </div>
        <OutbreakMap />
      </section>

      <footer className={styles.footer}>
        <div>
          <Logo />
          <p>Final year project, University of Management and Technology</p>
        </div>
        <ul>{TEAM.map((name) => <li key={name}>{name}</li>)}</ul>
        <p>Decision support only. Confirm with a local agriculture officer before spraying.</p>
      </footer>
    </main>
  );
}
