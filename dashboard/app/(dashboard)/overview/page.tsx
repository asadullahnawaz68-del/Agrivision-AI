"use client";

import { useEffect, useState, type ReactNode } from "react";

import { Icon, type IconName } from "@/components/Icon";
import kb from "@/components/knowledge-base/kb.module.css";
import { api } from "@/lib/api";
import { CONTROL_TYPES, dateText, LEVELS, type Entry } from "@/lib/kb-entries";
import { errorText, useList, type Crop, type Disease, type Source } from "@/lib/knowledge-base";
import { ROLE_LABELS, useSession, type Role } from "@/lib/session";

import styles from "./overview.module.css";

const ROLES = Object.keys(ROLE_LABELS) as Role[];
const LATEST = 5;

function Figure(props: { icon: IconName; name: string; value?: number; note: string }) {
  return (
    <div className={styles.figure}>
      <span>{props.name}<Icon name={props.icon} /></span>
      <strong>{props.value ?? "…"}</strong>
      <small className="muted">{props.note}</small>
    </div>
  );
}

function Bars({ rows }: { rows: { name: string; value: number }[] }) {
  const most = Math.max(1, ...rows.map((row) => row.value));
  return (
    <ul className={styles.bars}>
      {rows.map(({ name, value }) => (
        <li key={name}>
          <span>{name}</span>
          <div className="meter"><i style={{ transform: `scaleX(${value / most})` }} /></div>
          <b>{value}</b>
        </li>
      ))}
    </ul>
  );
}

function Panel(props: { title: string; note: string; wide?: boolean; children: ReactNode }) {
  return (
    <section className={`${styles.panel} ${props.wide ? styles.wide : ""}`}>
      <h2>{props.title}</h2>
      <p className="muted small">{props.note}</p>
      {props.children}
    </section>
  );
}

/** Number of accounts with each role. Only an administrator may ask for them. */
function useAccounts() {
  const [accounts, setAccounts] = useState<{ role: Role; total: number }[]>();
  const [error, setError] = useState("");

  useEffect(() => {
    Promise.all(
      ROLES.map(async (role) => ({
        role,
        total: (await api<{ total: number }>(`/users?role=${role}&limit=1`)).total,
      })),
    ).then(setAccounts, (e) => setError(errorText(e)));
  }, []);

  return { accounts, error };
}

function AdminPanels({ crops, diseases }: { crops: Crop[]; diseases: Disease[] }) {
  const { accounts, error } = useAccounts();
  const entries = useList<Entry>("/kb-entries");
  const failed = error || entries.error;
  const latest = entries.items
    ?.toSorted((a, b) => b.updated_at.localeCompare(a.updated_at))
    .slice(0, LATEST);

  return (
    <>
      {failed && <p className={`error ${styles.wide}`} role="alert">{failed}</p>}
      <Panel title="Accounts by role" note={accounts
        ? `${accounts.reduce((sum, { total }) => sum + total, 0)} accounts in total`
        : "Loading…"}
      >
        <Bars rows={(accounts ?? []).map(({ role, total }) => ({
          name: ROLE_LABELS[role], value: total,
        }))} />
      </Panel>
      <Panel wide title="Latest advice entries" note={entries.items
        ? `${entries.items.length} entries in total`
        : "Loading…"}
      >
        <ul className={styles.latest}>
          {latest?.map((entry) => (
            <li key={entry.entry_id}>
              <div>
                <strong>
                  {diseases.find((d) => d.disease_id === entry.disease_id)?.name_en
                    ?? entry.disease_id}
                </strong>
                <small className="muted">
                  {crops.find((c) => c.crop_id === entry.crop_id)?.name_en ?? entry.crop_id},{" "}
                  {CONTROL_TYPES[entry.control_type].toLowerCase()} control, {entry.updated_by_name},{" "}
                  {dateText(entry.updated_at)}
                </small>
              </div>
              <span className={kb.tag}>{LEVELS[entry.severity_level]}</span>
            </li>
          ))}
          {latest?.length === 0 && <li className="muted">No advice entry has been added yet.</li>}
        </ul>
      </Panel>
    </>
  );
}

export default function OverviewPage() {
  const { state } = useSession();
  const crops = useList<Crop>("/crops");
  const diseases = useList<Disease>("/diseases");
  const sources = useList<Source>("/sources");
  if (state.status !== "ready") return null;

  const { user } = state.session;
  const error = crops.error || diseases.error || sources.error;
  const active = diseases.items?.filter((disease) => disease.active);

  return (
    <>
      <h1>Welcome, {user.name}</h1>
      <p className="muted">You are signed in as {ROLE_LABELS[user.role].toLowerCase()}.</p>
      {error && <p className="error" role="alert">{error}</p>}
      <div className={styles.figures}>
        <Figure
          icon="crops" name="Crops" note="active in the app"
          value={crops.items?.filter((crop) => crop.active).length}
        />
        <Figure icon="diseases" name="Diseases" note="active in the app" value={active?.length} />
        <Figure
          icon="sources" name="Sources" note="behind the advice" value={sources.items?.length}
        />
      </div>
      <div className={styles.panels}>
        <Panel title="Diseases by crop" note="Active diseases in the knowledge base">
          <Bars rows={(crops.items ?? []).filter((crop) => crop.active).map((crop) => ({
            name: crop.name_en,
            value: active?.filter((disease) => disease.crop_id === crop.crop_id).length ?? 0,
          }))} />
        </Panel>
        {user.role === "administrator" && (
          <AdminPanels crops={crops.items ?? []} diseases={diseases.items ?? []} />
        )}
      </div>
    </>
  );
}
