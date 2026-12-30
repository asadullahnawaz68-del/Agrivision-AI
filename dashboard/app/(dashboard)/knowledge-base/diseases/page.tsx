"use client";

import { Fragment, useState } from "react";

import { Loading } from "@/components/dashboard/Loading";
import { DiseasePhoto } from "@/components/dashboard/DiseasePhoto";
import { PageHead } from "@/components/dashboard/PageHead";
import { SeverityBar } from "@/components/dashboard/SeverityBar";
import { Icon } from "@/components/Icon";
import { Citation } from "@/components/knowledge-base/Citation";
import { Drawer } from "@/components/knowledge-base/Drawer";
import styles from "@/components/knowledge-base/kb.module.css";
import { api } from "@/lib/api";
import { errorText, useList, type Crop, type Disease, type Source } from "@/lib/knowledge-base";

/** What the farmer reads about a disease (DD-04), each part in both languages. */
const PARTS = [
  ["symptoms", "Symptoms"],
  ["cause", "Cause"],
  ["spread", "How it spreads"],
] as const;

export default function DiseasesPage() {
  const diseases = useList<Disease>("/diseases");
  const crops = useList<Crop>("/crops");
  const sources = useList<Source>("/sources");
  const [editing, setEditing] = useState<Disease | "new">();
  const [problem, setProblem] = useState("");
  const current = editing === "new" ? undefined : editing;
  const error = diseases.error || crops.error || sources.error || problem;

  async function save(form: FormData) {
    const body = {
      crop_id: current?.crop_id ?? form.get("crop_id"),
      name_en: form.get("name_en"),
      name_ur: form.get("name_ur"),
      ...Object.fromEntries(
        PARTS.flatMap(([part]) => [`${part}_en`, `${part}_ur`]).map((key) => [key, form.get(key)]),
      ),
      low_max: Number(form.get("low_max")),
      moderate_max: Number(form.get("moderate_max")),
      source_ids: form.getAll("source_ids"),
    };
    if (current) await api(`/diseases/${current.disease_id}`, "PUT", body);
    else await api("/diseases", "POST", body);
    await diseases.reload();
  }

  async function toggle(disease: Disease) {
    setProblem("");
    try {
      await api(`/diseases/${disease.disease_id}`, "PATCH", { active: !disease.active });
    } catch (e) {
      setProblem(errorText(e));
    }
    await diseases.reload();
  }

  if (!diseases.items || !crops.items || !sources.items) {
    return error ? <p className="error" role="alert">{error}</p> : <Loading />;
  }
  const cropName = new Map(crops.items.map((crop) => [crop.crop_id, crop.name_en]));

  return (
    <>
      <PageHead
        icon="diseases" title="Diseases"
        note="Names, description, severity limits and sources for each disease."
      >
        <button className="primary" onClick={() => setEditing("new")}>
          <Icon name="add" />Add disease
        </button>
      </PageHead>
      {error && <p className="error" role="alert">{error}</p>}
      <div className={styles.wrap}>
        <table>
          <thead>
            <tr>
              <th>Disease</th><th>Urdu</th><th>Crop</th><th>Low / Moderate / High</th>
              <th>Sources</th><th>Status</th><th />
            </tr>
          </thead>
          <tbody>
            {diseases.items.map((disease) => (
              <tr key={disease.disease_id}>
                <td>
                  <div className={styles.named}>
                    <DiseasePhoto id={disease.disease_id} />{disease.name_en}
                  </div>
                </td>
                <td><span dir="rtl" lang="ur">{disease.name_ur}</span></td>
                <td>{cropName.get(disease.crop_id) ?? disease.crop_id}</td>
                <td><SeverityBar low={disease.low_max} moderate={disease.moderate_max} /></td>
                <td>
                  <div className={styles.citations}>
                    {sources.items
                      ?.filter((source) => disease.source_ids.includes(source.source_id))
                      .map((source) => <Citation key={source.source_id} source={source} />)}
                    {disease.source_ids.length === 0 && <span className="muted">None yet</span>}
                  </div>
                </td>
                <td>
                  <span className={`${styles.tag} ${disease.active ? "" : styles.off}`}>
                    {disease.active ? "Active" : "Inactive"}
                  </span>
                </td>
                <td>
                  <div className={styles.actions}>
                    <button onClick={() => setEditing(disease)}>Edit</button>
                    <button onClick={() => toggle(disease)}>
                      {disease.active ? "Deactivate" : "Activate"}
                    </button>
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      {editing && (
        <Drawer
          title={current ? "Edit disease" : "Add disease"}
          onClose={() => setEditing(undefined)}
          onSave={save}
        >
          <label>
            Crop
            <select name="crop_id" required disabled={!!current} defaultValue={current?.crop_id}>
              {crops.items.map((crop) => (
                <option key={crop.crop_id} value={crop.crop_id}>{crop.name_en}</option>
              ))}
            </select>
          </label>
          <label>Name in English<input name="name_en" required defaultValue={current?.name_en} /></label>
          <label>
            Name in Urdu
            <input name="name_ur" dir="rtl" lang="ur" defaultValue={current?.name_ur} />
          </label>
          <div className={styles.pair}>
            <label>
              Low is below (%)
              <input
                name="low_max" type="number" min={1} max={99} step="any" required
                defaultValue={current?.low_max ?? 10}
              />
            </label>
            <label>
              Moderate is up to (%)
              <input
                name="moderate_max" type="number" min={1} max={99} step="any" required
                defaultValue={current?.moderate_max ?? 25}
              />
            </label>
          </div>
          {PARTS.map(([part, label]) => (
            <Fragment key={part}>
              <label>
                {label} in English
                <textarea
                  name={`${part}_en`} rows={3} maxLength={1000}
                  defaultValue={current?.[`${part}_en`]}
                />
              </label>
              <label>
                {label} in Urdu
                <textarea
                  name={`${part}_ur`} rows={3} maxLength={1000} dir="rtl" lang="ur"
                  defaultValue={current?.[`${part}_ur`]}
                />
              </label>
            </Fragment>
          ))}
          <fieldset>
            <legend>Sources</legend>
            {sources.items.map((source) => (
              <label key={source.source_id} className={styles.check}>
                <input
                  type="checkbox" name="source_ids" value={source.source_id}
                  defaultChecked={current?.source_ids.includes(source.source_id)}
                />
                {source.title}
              </label>
            ))}
          </fieldset>
        </Drawer>
      )}
    </>
  );
}
