"use client";

import Image from "next/image";
import Link from "next/link";
import { useEffect, useState } from "react";

import { CountUp } from "@/components/dashboard/CountUp";
import { Coverage, covered, LEVEL_IDS } from "@/components/dashboard/Coverage";
import styles from "@/components/dashboard/dashboard.module.css";
import { Donut } from "@/components/dashboard/Donut";
import { LeafScene } from "@/components/dashboard/LeafScene";
import { Panel } from "@/components/dashboard/Panel";
import { ScanChart } from "@/components/dashboard/ScanChart";
import { SeverityBar } from "@/components/dashboard/SeverityBar";
import { Icon, type IconName } from "@/components/Icon";
import kb from "@/components/knowledge-base/kb.module.css";
import { WheatScene } from "@/components/WheatScene";
import { api } from "@/lib/api";
import { diseasePhoto } from "@/lib/disease-photos";
import { CONTROL_TYPES, dateText, LEVELS, type Entry } from "@/lib/kb-entries";
import { errorText, useList, type Crop, type Disease, type Source } from "@/lib/knowledge-base";
import { count, type ScanFigures } from "@/lib/scan-figures";
import { ROLE_LABELS, useSession, type Role } from "@/lib/session";

const ROLES = Object.keys(ROLE_LABELS) as Role[];
const LATEST = 5;
const PATHS = {
  crops: "/knowledge-base/crops",
  diseases: "/knowledge-base/diseases",
  entries: "/knowledge-base/entries",
  sources: "/knowledge-base/sources",
};
/** A crop keeps its colour. A crop without one is grey: it is always named beside the chart. */
const COLOURS: Record<string, string> = { wheat: "#c98500", rice: "#2e7d32", cotton: "#2a78d6" };
const OTHER_COLOUR = "#87938a";

/** The greeting and the light of the field follow the clock of the visitor. */
function timeOfDay(now = new Date()) {
  const hour = now.getHours() + now.getMinutes() / 60;
  const sun = Math.sin(((hour - 5.5) / 13) * Math.PI);
  return {
    greeting: hour < 12 ? "Good morning" : hour < 17 ? "Good afternoon" : "Good evening",
    day: hour > 5.5 && hour < 18.5 ? Math.max(0.12, Math.min(1, sun * 1.3)) : 0.12,
    date: now.toLocaleDateString("en-GB", { weekday: "long", day: "numeric", month: "long" }),
  };
}

/** Loads one thing once. `skip` is for a role that may not ask for it. */
function useOnce<T>(load: () => Promise<T>, skip = false) {
  const [value, setValue] = useState<T>();
  const [error, setError] = useState("");
  useEffect(() => {
    if (!skip) load().then(setValue, (e) => setError(errorText(e)));
  }, [load, skip]);
  return { value, error };
}

const loadScans = () => api<ScanFigures>("/scan-figures");
const loadEntries = () => api<Entry[]>("/kb-entries");
/** Number of accounts with each role. */
const loadAccounts = () => Promise.all(ROLES.map(async (role) => ({
  role, total: (await api<{ total: number }>(`/users?role=${role}&limit=1`)).total,
})));

function Figure(props: {
  icon: IconName;
  name: string;
  value?: number;
  note: string;
  path?: string;
}) {
  const inside = (
    <>
      <span className="tile"><Icon name={props.icon} size={22} /></span>
      <span>{props.name}</span>
      <strong><CountUp value={props.value} /></strong>
      <small>{props.note}</small>
    </>
  );
  return props.path
    ? <Link className={styles.figure} href={props.path}>{inside}<Icon name="next" /></Link>
    : <div className={styles.figure}>{inside}</div>;
}

function Bars({ rows }: { rows: { name: string; value: number }[] }) {
  const most = Math.max(1, ...rows.map((row) => row.value));
  return (
    <ul className={styles.bars}>
      {rows.map(({ name, value }, i) => (
        <li key={name}>
          <span title={name}>{name}</span>
          <b>{value}</b>
          <div>
            <i style={{ width: `${(value / most) * 100}%`, transitionDelay: `${i * 80}ms` }} />
          </div>
        </li>
      ))}
    </ul>
  );
}

function Scans(props: { figures?: ScanFigures; diseases: Disease[]; crops: Crop[] }) {
  const { figures } = props;
  if (!figures) return <p className={styles.waiting}>Loading…</p>;
  if (figures.total === 0) {
    return (
      <div className={styles.noScans}>
        <LeafScene />
        <div>
          <strong>No scan has been saved yet</strong>
          <p>
            When a farmer who is signed in scans a leaf, the scan is counted here, day by day and
            disease by disease.
          </p>
        </div>
      </div>
    );
  }
  const name = (result: ScanFigures["results"][number]) =>
    result.disease_id === null
      ? `Healthy ${props.crops.find((c) => c.crop_id === result.crop_id)?.name_en.toLowerCase() ?? "leaf"}`
      : props.diseases.find((d) => d.disease_id === result.disease_id)?.name_en
        ?? result.disease_id;
  return (
    <div className={styles.scans}>
      <ScanChart days={figures.days} />
      <Bars rows={figures.results.slice(0, 5).map((result) => ({
        name: name(result), value: result.scans,
      }))} />
    </div>
  );
}

function Latest(props: { entries: Entry[]; crops: Crop[]; diseases: Disease[] }) {
  const latest = props.entries
    .toSorted((a, b) => b.updated_at.localeCompare(a.updated_at))
    .slice(0, LATEST);
  if (!latest.length) {
    return (
      <div className={styles.empty}>
        <span className="tile"><Icon name="entries" size={26} /></span>
        <strong>No advice entry has been added yet</strong>
        <p>Write what a farmer should do for one disease and one severity.</p>
        <Link className="button primary" href={`${PATHS.entries}?new`} prefetch={false}>
          <Icon name="add" />Add the first entry
        </Link>
      </div>
    );
  }
  return (
    <ol className={styles.latest}>
      {latest.map((entry) => (
        <li key={entry.entry_id}>
          <div>
            <strong>
              {props.diseases.find((d) => d.disease_id === entry.disease_id)?.name_en
                ?? entry.disease_id}
            </strong>
            <small>
              {props.crops.find((c) => c.crop_id === entry.crop_id)?.name_en ?? entry.crop_id},{" "}
              {CONTROL_TYPES[entry.control_type].toLowerCase()} control, {entry.updated_by_name},{" "}
              {dateText(entry.updated_at)}
            </small>
          </div>
          <span className={kb.tag} data-level={entry.severity_level}>
            {LEVELS[entry.severity_level]}
          </span>
        </li>
      ))}
    </ol>
  );
}

export default function OverviewPage() {
  const { state } = useSession();
  const admin = state.status === "ready" && state.session.user.role === "administrator";
  const crops = useList<Crop>("/crops");
  const diseases = useList<Disease>("/diseases");
  const sources = useList<Source>("/sources");
  const scans = useOnce(loadScans);
  const entries = useOnce(loadEntries, !admin);
  const accounts = useOnce(loadAccounts, !admin);
  if (state.status !== "ready") return null;

  const { user } = state.session;
  const { greeting, day, date } = timeOfDay();
  const error = crops.error || diseases.error || sources.error || scans.error || entries.error
    || accounts.error;
  const activeCrops = crops.items?.filter((crop) => crop.active);
  const active = diseases.items?.filter((disease) => disease.active);
  const places = (active?.length ?? 0) * LEVEL_IDS.length;
  const done = active && entries.value && covered(active, entries.value);
  const cropName = (id: string) => crops.items?.find((crop) => crop.crop_id === id)?.name_en ?? id;
  const link = (key: keyof typeof PATHS, name: string) =>
    admin ? { path: PATHS[key], name } : undefined;

  return (
    <>
      <section className={styles.hero}>
        <WheatScene day={day} sun={0.64} />
        <div>
          <p>{date}</p>
          <h1>{greeting}, {user.name}</h1>
          <p>You are signed in as {ROLE_LABELS[user.role].toLowerCase()}.</p>
          <p className={styles.heroActions}>
            {admin && (
              <>
                <Link className="button gold" href={`${PATHS.entries}?new`} prefetch={false}>
                  <Icon name="add" />Add advice
                </Link>
                <Link className="button glass" href="/users">Manage users</Link>
              </>
            )}
            <Link className="button glass" href="/scan"><Icon name="camera" />Scan a leaf</Link>
          </p>
        </div>
        {admin && (
          <div className={styles.ring}>
            <svg viewBox="0 0 100 100" aria-hidden="true">
              <circle cx="50" cy="50" r="43" />
              <circle
                cx="50" cy="50" r="43" pathLength={100}
                strokeDasharray={`${places && done ? (done / places) * 100 : 0} 100`}
              />
            </svg>
            <p><strong><CountUp value={done} /></strong><small>of {places || "…"}</small></p>
            <span>severities with advice</span>
          </div>
        )}
      </section>

      {error && <p className="error" role="alert">{error}</p>}

      <div className={styles.figures}>
        <Figure
          icon="crops" name="Crops" value={activeCrops?.length}
          path={admin ? PATHS.crops : undefined}
          note={`active, ${crops.items?.length ?? "…"} in the list`}
        />
        <Figure
          icon="diseases" name="Diseases" value={active?.length}
          path={admin ? PATHS.diseases : undefined}
          note={`active, ${diseases.items?.length ?? "…"} in the list`}
        />
        <Figure
          icon="sources" name="Sources" value={sources.items?.length} note="behind the advice"
          path={admin ? PATHS.sources : undefined}
        />
        <Figure icon="scan" name="Leaf scans" value={scans.value?.total} note="in the last 30 days" />
      </div>

      <div className={styles.panels}>
        <Panel dark columns={8} title="Leaf scans" note="Saved scans of the last 30 days">
          <Scans figures={scans.value} diseases={diseases.items ?? []} crops={crops.items ?? []} />
        </Panel>
        <Panel columns={4} title="Diseases by crop" note="Active diseases in the app">
          <Donut unit="diseases" slices={(activeCrops ?? []).map((crop) => ({
            name: crop.name_en,
            value: active?.filter((disease) => disease.crop_id === crop.crop_id).length ?? 0,
            colour: COLOURS[crop.crop_id] ?? OTHER_COLOUR,
          }))} />
        </Panel>

        <Panel
          columns={12} title="Diseases in the app" link={link("diseases", "All diseases")}
          note="With the share of the leaf that counts as low, moderate and high"
        >
          <div className={styles.rail} tabIndex={0} role="group" aria-label="Active diseases">
            {active?.map((disease) => {
              const photo = diseasePhoto(disease.disease_id);
              return (
                <article key={disease.disease_id}>
                  <div>
                    {photo
                      ? <Image src={photo} alt="" width={640} height={800} unoptimized />
                      : <Icon name="diseases" size={40} />}
                    <small>{cropName(disease.crop_id)}</small>
                  </div>
                  <h3>{disease.name_en}</h3>
                  <span dir="rtl" lang="ur">{disease.name_ur}</span>
                  <SeverityBar low={disease.low_max} moderate={disease.moderate_max} />
                </article>
              );
            })}
          </div>
        </Panel>

        {admin && active && entries.value && (
          <>
            <Panel
              columns={7} title="Advice for each severity"
              note={`${done} of ${places} have an entry. Choose an empty box to write one.`}
            >
              <Coverage crops={crops.items ?? []} diseases={active} entries={entries.value} />
            </Panel>
            <Panel
              columns={5} title="Latest advice entries" link={link("entries", "All entries")}
              note={`${count(entries.value.length, "entry", "entries")} in total`}
            >
              <Latest
                entries={entries.value} crops={crops.items ?? []} diseases={diseases.items ?? []}
              />
            </Panel>
          </>
        )}
        <Panel
          columns={admin ? 7 : 12} title="Most used sources" link={link("sources", "All sources")}
          note="How many diseases and entries each publication supports"
        >
          <Bars rows={(sources.items ?? [])
            .toSorted((a, b) => b.used_by - a.used_by)
            .slice(0, 5)
            .map((source) => ({ name: source.title, value: source.used_by }))} />
        </Panel>
        {accounts.value && (
          <Panel
            columns={5} title="Accounts by role" link={{ path: "/users", name: "All users" }}
            note={`${count(accounts.value.reduce((sum, { total }) => sum + total, 0), "account")} in total`}
          >
            <Bars rows={accounts.value.map(({ role, total }) => ({
              name: ROLE_LABELS[role], value: total,
            }))} />
          </Panel>
        )}
      </div>
    </>
  );
}
