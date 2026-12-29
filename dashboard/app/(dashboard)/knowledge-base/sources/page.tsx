"use client";

import { useState } from "react";

import { Drawer } from "@/components/knowledge-base/Drawer";
import styles from "@/components/knowledge-base/kb.module.css";
import { api } from "@/lib/api";
import { errorText, useList, type Source } from "@/lib/knowledge-base";

export default function SourcesPage() {
  const { items, error, reload } = useList<Source>("/sources");
  const [editing, setEditing] = useState<Source | "new">();
  const [problem, setProblem] = useState("");
  const current = editing === "new" ? undefined : editing;

  async function save(form: FormData) {
    const body = {
      title: form.get("title"),
      organisation: form.get("organisation"),
      year: Number(form.get("year")),
      url: form.get("url") || null,
    };
    if (current) await api(`/sources/${current.source_id}`, "PUT", body);
    else await api("/sources", "POST", body);
    await reload();
  }

  async function remove(source: Source) {
    setProblem("");
    if (!window.confirm(`Delete “${source.title}”?`)) return;
    try {
      await api(`/sources/${source.source_id}`, "DELETE");
    } catch (e) {
      setProblem(errorText(e));
    }
    await reload();
  }

  return (
    <>
      <div className={styles.header}>
        <div>
          <h1>Sources</h1>
          <p className="muted">Every piece of advice must come from one of these publications.</p>
        </div>
        <button className="primary" onClick={() => setEditing("new")}>Add source</button>
      </div>
      {(error || problem) && <p className="error" role="alert">{error || problem}</p>}
      {items && (
        <div className={styles.wrap}>
          <table>
            <thead>
              <tr><th>Title</th><th>Organisation</th><th>Year</th><th>Used by</th><th /></tr>
            </thead>
            <tbody>
              {items.map((source) => (
                <tr key={source.source_id}>
                  <td>
                    {source.url ? (
                      <a href={source.url} target="_blank" rel="noreferrer">{source.title}</a>
                    ) : (
                      source.title
                    )}
                  </td>
                  <td>{source.organisation}</td>
                  <td>{source.year}</td>
                  <td>{source.used_by}</td>
                  <td>
                    <div className={styles.actions}>
                      <button onClick={() => setEditing(source)}>Edit</button>
                      <button className="danger" onClick={() => remove(source)}>Delete</button>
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
          title={current ? "Edit source" : "Add source"}
          onClose={() => setEditing(undefined)}
          onSave={save}
        >
          <label>Title<input name="title" required defaultValue={current?.title} /></label>
          <label>
            Organisation
            <input name="organisation" required defaultValue={current?.organisation} />
          </label>
          <label>
            Year
            <input name="year" type="number" min={1950} required defaultValue={current?.year} />
          </label>
          <label>
            Link
            <input name="url" type="url" placeholder="https://" defaultValue={current?.url ?? ""} />
          </label>
        </Drawer>
      )}
    </>
  );
}
