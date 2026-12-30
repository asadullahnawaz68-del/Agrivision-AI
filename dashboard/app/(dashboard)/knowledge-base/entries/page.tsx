"use client";

import { useEffect, useState } from "react";

import { Loading } from "@/components/dashboard/Loading";
import { DiseasePhoto } from "@/components/dashboard/DiseasePhoto";
import { PageHead } from "@/components/dashboard/PageHead";
import { Icon } from "@/components/Icon";
import { Citation } from "@/components/knowledge-base/Citation";
import { Drawer } from "@/components/knowledge-base/Drawer";
import { EntryHistory } from "@/components/knowledge-base/EntryHistory";
import styles from "@/components/knowledge-base/kb.module.css";
import { api } from "@/lib/api";
import { CONTROL_TYPES, dateText, LEVELS, type Entry } from "@/lib/kb-entries";
import { useList, type Crop, type Disease, type Source } from "@/lib/knowledge-base";

type Start = { crop?: string; disease?: string; level?: string };

export default function EntriesPage() {
  const entries = useList<Entry>("/kb-entries");
  const crops = useList<Crop>("/crops");
  const diseases = useList<Disease>("/diseases");
  const sources = useList<Source>("/sources");
  const [filter, setFilter] = useState("");
  const [editing, setEditing] = useState<Entry | "new">();
  const [history, setHistory] = useState<Entry>();
  // The overview opens this page with the disease and the severity that need an entry.
  const [start, setStart] = useState<Start>();
  useEffect(() => {
    const query = new URLSearchParams(window.location.search);
    const [crop, disease, level] = ["crop", "disease", "level"].map((key) => query.get(key) ?? "");
    if (!query.has("new") && !disease) return;
    setStart({ crop, disease, level });
    setEditing("new");
    window.history.replaceState(null, "", window.location.pathname);
  }, []);
  const error = entries.error || crops.error || diseases.error || sources.error;

  if (!entries.items || !crops.items || !diseases.items || !sources.items) {
    return error ? <p className="error" role="alert">{error}</p> : <Loading />;
  }
  const current = editing === "new" ? undefined : editing;
  const diseaseName = new Map(diseases.items.map((d) => [d.disease_id, d.name_en]));
  const cropName = new Map(crops.items.map((c) => [c.crop_id, c.name_en]));
  const shown = entries.items.filter((entry) => !filter || entry.crop_id === filter);

  async function save(form: FormData) {
    const body = Object.fromEntries(form);
    if (current) await api(`/kb-entries/${current.entry_id}`, "PUT", body);
    else await api("/kb-entries", "POST", body);
    await entries.reload();
  }

  return (
    <>
      <PageHead
        icon="entries" title="Advice entries"
        note="What a farmer should do for each disease and severity. Drafts are not in the app yet."
      >
        <button className="primary" onClick={() => setEditing("new")}>
          <Icon name="add" />Add entry
        </button>
      </PageHead>
      {error && <p className="error" role="alert">{error}</p>}
      <label className={styles.filter}>
        Show crop
        <select value={filter} onChange={(event) => setFilter(event.target.value)}>
          <option value="">All crops</option>
          {crops.items.map((crop) => (
            <option key={crop.crop_id} value={crop.crop_id}>{crop.name_en}</option>
          ))}
        </select>
      </label>
      <div className={styles.wrap}>
        <table>
          <thead>
            <tr>
              <th>Disease</th><th>Severity</th><th>Control</th><th>Recommendation</th>
              <th>Source</th><th>Status</th><th>Last change</th><th />
            </tr>
          </thead>
          <tbody>
            {shown.length === 0 && (
              <tr>
                <td colSpan={8}>
                  <div className={styles.empty}>
                    <span className="tile"><Icon name="entries" size={26} /></span>
                    <strong>There are no entries yet.</strong>
                    <p className="muted">
                      Write what a farmer should do for one disease and one severity.
                    </p>
                  </div>
                </td>
              </tr>
            )}
            {shown.map((entry) => {
              const source = sources.items?.find((s) => s.source_id === entry.source_id);
              return (
                <tr key={entry.entry_id}>
                  <td>
                    <div className={styles.named}>
                      <DiseasePhoto id={entry.disease_id} />
                      <div>
                        {diseaseName.get(entry.disease_id) ?? entry.disease_id}
                        <div className="muted small">{cropName.get(entry.crop_id)}</div>
                      </div>
                    </div>
                  </td>
                  <td>
                    <span className={styles.tag} data-level={entry.severity_level}>
                      {LEVELS[entry.severity_level]}
                    </span>
                  </td>
                  <td>{CONTROL_TYPES[entry.control_type]}</td>
                  <td>{entry.recommendation_en}</td>
                  <td>{source && <Citation source={source} />}</td>
                  <td><span className={`${styles.tag} ${styles.off}`}>Draft</span></td>
                  <td className="small">
                    {dateText(entry.updated_at)}<br />{entry.updated_by_name}
                  </td>
                  <td>
                    <div className={styles.actions}>
                      <button onClick={() => setEditing(entry)}>Edit</button>
                      <button onClick={() => setHistory(entry)}>History</button>
                    </div>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
      {history && <EntryHistory entry={history} onClose={() => setHistory(undefined)} />}
      {editing && (
        <Drawer
          title={current ? "Edit entry" : "Add entry"}
          onClose={() => {
            setEditing(undefined);
            setStart(undefined);
          }}
          onSave={save}
        >
          <EntryFields
            entry={current} start={start} crops={crops.items} diseases={diseases.items} sources={sources.items}
          />
        </Drawer>
      )}
    </>
  );
}

function EntryFields(props: {
  entry?: Entry;
  start?: Start;
  crops: Crop[];
  diseases: Disease[];
  sources: Source[];
}) {
  const { entry, start } = props;
  const [crop, setCrop] = useState(entry?.crop_id ?? start?.crop ?? "");
  const [control, setControl] = useState<string>(entry?.control_type ?? "");

  return (
    <>
      <label>
        Crop
        <select
          name="crop_id" required value={crop} onChange={(event) => setCrop(event.target.value)}
        >
          <option value="" disabled>Choose</option>
          {props.crops.map((c) => <option key={c.crop_id} value={c.crop_id}>{c.name_en}</option>)}
        </select>
      </label>
      <label>
        Disease
        {/* The key starts the list again when the crop changes. */}
        <select
          key={crop} name="disease_id" required disabled={!crop}
          defaultValue={crop === entry?.crop_id ? entry.disease_id
            : crop === start?.crop ? start.disease : ""}
        >
          <option value="" disabled>{crop ? "Choose" : "Choose the crop first"}</option>
          {props.diseases
            .filter((d) => d.crop_id === crop)
            .map((d) => <option key={d.disease_id} value={d.disease_id}>{d.name_en}</option>)}
        </select>
      </label>
      <div className={styles.pair}>
        <label>
          Severity
          <select name="severity_level" required defaultValue={entry?.severity_level ?? start?.level ?? ""}>
            <option value="" disabled>Choose</option>
            {Object.entries(LEVELS).map(([id, name]) => <option key={id} value={id}>{name}</option>)}
          </select>
        </label>
        <label>
          Control type
          <select
            name="control_type" required value={control}
            onChange={(event) => setControl(event.target.value)}
          >
            <option value="" disabled>Choose</option>
            {Object.entries(CONTROL_TYPES).map(([id, name]) => (
              <option key={id} value={id}>{name}</option>
            ))}
          </select>
        </label>
      </div>
      <label>
        Recommendation in English
        <textarea
          name="recommendation_en" rows={4} required minLength={10} maxLength={2000}
          defaultValue={entry?.recommendation_en}
        />
      </label>
      <label>
        Recommendation in Urdu
        <textarea
          name="recommendation_ur" rows={4} required minLength={10} maxLength={2000}
          dir="rtl" lang="ur" defaultValue={entry?.recommendation_ur}
        />
      </label>
      {control === "chemical" && (
        <>
          <p className="info">Copy the dose and the safety precautions exactly from the source.</p>
          <label>
            Dose
            <input name="dose" maxLength={500} defaultValue={entry?.dose} />
          </label>
          <label>
            Safety precautions
            <textarea
              name="safety_precautions" rows={3} maxLength={2000}
              defaultValue={entry?.safety_precautions}
            />
          </label>
        </>
      )}
      <label>
        Source
        <select name="source_id" required defaultValue={entry?.source_id ?? ""}>
          <option value="" disabled>Choose</option>
          {props.sources.map((s) => (
            <option key={s.source_id} value={s.source_id}>{s.title}</option>
          ))}
        </select>
      </label>
    </>
  );
}
