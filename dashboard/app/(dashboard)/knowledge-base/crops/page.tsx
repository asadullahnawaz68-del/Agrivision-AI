"use client";

import { useState } from "react";

import { Loading } from "@/components/dashboard/Loading";
import { PageHead } from "@/components/dashboard/PageHead";
import { Icon } from "@/components/Icon";
import { Drawer } from "@/components/knowledge-base/Drawer";
import styles from "@/components/knowledge-base/kb.module.css";
import { api } from "@/lib/api";
import { errorText, useList, type Crop } from "@/lib/knowledge-base";

export default function CropsPage() {
  const { items, error, reload } = useList<Crop>("/crops");
  const [editing, setEditing] = useState<Crop | "new">();
  const [problem, setProblem] = useState("");
  const current = editing === "new" ? undefined : editing;

  async function save(form: FormData) {
    const body = {
      name_en: form.get("name_en"),
      name_ur: form.get("name_ur"),
      phase: Number(form.get("phase")),
    };
    if (current) await api(`/crops/${current.crop_id}`, "PUT", body);
    else await api("/crops", "POST", body);
    await reload();
  }

  async function toggle(crop: Crop) {
    setProblem("");
    try {
      await api(`/crops/${crop.crop_id}`, "PATCH", { active: !crop.active });
    } catch (e) {
      setProblem(errorText(e));
    }
    await reload();
  }

  return (
    <>
      <PageHead
        icon="crops" title="Crops"
        note="Changes reach the app with its next content update."
      >
        <button className="primary" onClick={() => setEditing("new")}>
          <Icon name="add" />Add crop
        </button>
      </PageHead>
      {(error || problem) && <p className="error" role="alert">{error || problem}</p>}
      {!items && !error && <Loading />}
      {items && (
        <div className={styles.wrap}>
          <table>
            <thead>
              <tr><th>English</th><th>Urdu</th><th>Phase</th><th>Status</th><th /></tr>
            </thead>
            <tbody>
              {items.map((crop) => (
                <tr key={crop.crop_id}>
                  <td>
                    <div className={styles.named}>
                      <span className="tile"><Icon name="crops" /></span>{crop.name_en}
                    </div>
                  </td>
                  <td><span dir="rtl" lang="ur">{crop.name_ur}</span></td>
                  <td>{crop.phase}</td>
                  <td>
                    <span className={`${styles.tag} ${crop.active ? "" : styles.off}`}>
                      {crop.active ? "Active" : "Inactive"}
                    </span>
                  </td>
                  <td>
                    <div className={styles.actions}>
                      <button onClick={() => setEditing(crop)}>Edit</button>
                      <button onClick={() => toggle(crop)}>
                        {crop.active ? "Deactivate" : "Activate"}
                      </button>
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
      {editing && (
        <Drawer
          title={current ? "Edit crop" : "Add crop"}
          onClose={() => setEditing(undefined)}
          onSave={save}
        >
          <label>Name in English<input name="name_en" required defaultValue={current?.name_en} /></label>
          <label>
            Name in Urdu
            <input name="name_ur" dir="rtl" lang="ur" required defaultValue={current?.name_ur} />
          </label>
          <label>
            Phase
            <select name="phase" defaultValue={current?.phase ?? 1}>
              <option value={1}>1: first release</option>
              <option value={2}>2: coming later</option>
            </select>
          </label>
        </Drawer>
      )}
    </>
  );
}
