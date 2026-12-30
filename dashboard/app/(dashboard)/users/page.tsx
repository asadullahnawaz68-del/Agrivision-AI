"use client";

import { useCallback, useEffect, useState } from "react";

import { Avatar } from "@/components/dashboard/Avatar";
import { Loading } from "@/components/dashboard/Loading";
import { PageHead } from "@/components/dashboard/PageHead";
import styles from "@/components/knowledge-base/kb.module.css";
import { api } from "@/lib/api";
import { errorText } from "@/lib/knowledge-base";
import { ROLE_LABELS, useSession, type Role } from "@/lib/session";

type User = {
  user_id: string;
  name: string;
  phone: string | null;
  email: string | null;
  role: Role;
  active: boolean;
  created_at: string;
};

const PAGE_SIZE = 50;
const ROLES = Object.entries(ROLE_LABELS) as [Role, string][];

/** AM-07: an administrator finds a user and gives the user a role. */
export default function UsersPage() {
  const { state } = useSession();
  const [search, setSearch] = useState("");
  const [role, setRole] = useState("");
  const [skip, setSkip] = useState(0);
  const [page, setPage] = useState<{ users: User[]; total: number }>();
  const [error, setError] = useState("");
  const [done, setDone] = useState("");

  const load = useCallback(async () => {
    const query = new URLSearchParams({ search, skip: `${skip}`, limit: `${PAGE_SIZE}` });
    if (role) query.set("role", role);
    return api<{ users: User[]; total: number }>(`/users?${query}`);
  }, [search, role, skip]);

  useEffect(() => {
    let latest = true; // an older answer must not replace a newer one
    const timer = setTimeout(async () => {
      try {
        const next = await load();
        if (latest) {
          setPage(next);
          setError("");
        }
      } catch (e) {
        if (latest) setError(errorText(e));
      }
    }, 250);
    return () => {
      latest = false;
      clearTimeout(timer);
    };
  }, [load]);

  async function changeRole(user: User, next: Role) {
    setError("");
    setDone("");
    if (!window.confirm(`Make ${user.name} ${ROLE_LABELS[next].toLowerCase()}?`)) return;
    try {
      await api(`/users/${encodeURIComponent(user.user_id)}/role`, "PATCH", { role: next });
      setDone(`${user.name} is now ${ROLE_LABELS[next].toLowerCase()}.`);
      setPage(await load());
    } catch (e) {
      setError(errorText(e));
    }
  }

  if (state.status !== "ready") return null;
  const me = state.session.user.user_id;

  return (
    <>
      <PageHead
        icon="users" title="Users"
        note="A new role counts from the next time the person signs in."
      />
      <div className={`row ${styles.filters}`} role="search">
        <label>
          Search
          <input
            type="search" placeholder="Name, phone or email" value={search}
            onChange={(event) => {
              setSearch(event.target.value);
              setSkip(0);
            }}
          />
        </label>
        <label>
          Show role
          <select
            value={role}
            onChange={(event) => {
              setRole(event.target.value);
              setSkip(0);
            }}
          >
            <option value="">All roles</option>
            {ROLES.map(([id, name]) => <option key={id} value={id}>{name}</option>)}
          </select>
        </label>
      </div>
      {error && <p className="error" role="alert">{error}</p>}
      {done && <p className="info" role="status">{done}</p>}
      {!page && !error && <Loading />}
      {page && (
        <>
          <div className={styles.wrap}>
            <table>
              <thead>
                <tr><th>Name</th><th>Phone or email</th><th>Status</th><th>Role</th></tr>
              </thead>
              <tbody>
                {page.users.length === 0 && (
                  <tr><td colSpan={4} className="muted">No user was found.</td></tr>
                )}
                {page.users.map((user) => (
                  <tr key={user.user_id}>
                    <td><div className={styles.named}><Avatar name={user.name} />{user.name}</div></td>
                    <td>{user.phone ?? user.email}</td>
                    <td>
                      <span className={`${styles.tag} ${user.active ? "" : styles.off}`}>
                        {user.active ? "Active" : "Deactivated"}
                      </span>
                    </td>
                    <td>
                      <select
                        aria-label={`Role of ${user.name}`}
                        value={user.role}
                        disabled={user.user_id === me}
                        title={user.user_id === me ? "You cannot change your own role" : undefined}
                        onChange={(event) => changeRole(user, event.target.value as Role)}
                      >
                        {ROLES.map(([id, name]) => <option key={id} value={id}>{name}</option>)}
                      </select>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
          <div className={`row ${styles.pages}`}>
            <span className="muted">
              {page.total === 0 ? "0" : `${skip + 1}–${skip + page.users.length}`} of {page.total}
            </span>
            <button disabled={skip === 0} onClick={() => setSkip(skip - PAGE_SIZE)}>Previous</button>
            <button
              disabled={skip + page.users.length >= page.total}
              onClick={() => setSkip(skip + PAGE_SIZE)}
            >
              Next
            </button>
          </div>
        </>
      )}
    </>
  );
}
