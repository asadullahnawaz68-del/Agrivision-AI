"use client";

import { onAuthStateChanged, signOut, type User } from "firebase/auth";
import { createContext, use, useCallback, useEffect, useState, type ReactNode } from "react";

import { api, ApiError } from "./api";
import { firebaseAuth } from "./firebase";

export type Role = "farmer" | "extension_officer" | "administrator" | "analyst";

export const ROLE_LABELS: Record<Role, string> = {
  farmer: "Farmer",
  extension_officer: "Agriculture officer",
  administrator: "Administrator",
  analyst: "Analyst",
};

export type DashboardSession = {
  user: { user_id: string; name: string; email: string | null; role: Role };
  menu: { key: string; path: string; available: boolean }[];
};

/** One state for each rule of the access decision table (AM-08), plus loading and errors. */
export type SessionState =
  | { status: "loading" }
  | { status: "signed-out" }
  | { status: "deactivated" }
  | { status: "denied" }
  | { status: "error"; message: string }
  | { status: "ready"; session: DashboardSession };

type Value = { state: SessionState; retry: () => void; logOut: () => Promise<void> };

const SessionContext = createContext<Value | null>(null);

async function loadSession(user: User | null): Promise<SessionState> {
  if (!user) return { status: "signed-out" };
  try {
    return { status: "ready", session: await api<DashboardSession>("/dashboard/session") };
  } catch (error) {
    if (!(error instanceof ApiError)) throw error;
    if (error.status === 401) {
      await signOut(firebaseAuth());
      return { status: "signed-out" };
    }
    if (error.code === "account_deactivated") return { status: "deactivated" };
    if (error.code === "access_denied" || error.code === "profile_not_found") {
      return { status: "denied" };
    }
    return { status: "error", message: error.message };
  }
}

export function SessionProvider({ children }: { children: ReactNode }) {
  const [state, setState] = useState<SessionState>({ status: "loading" });

  useEffect(() => {
    let latest = 0;
    return onAuthStateChanged(firebaseAuth(), async (user) => {
      const call = ++latest;
      setState({ status: "loading" });
      const next = await loadSession(user);
      if (call === latest) setState(next); // ignore an answer for a previous user
    });
  }, []);

  const retry = useCallback(() => {
    setState({ status: "loading" });
    void loadSession(firebaseAuth().currentUser).then(setState);
  }, []);
  const logOut = useCallback(() => signOut(firebaseAuth()), []);

  return <SessionContext value={{ state, retry, logOut }}>{children}</SessionContext>;
}

export function useSession(): Value {
  const value = use(SessionContext);
  if (!value) throw new Error("useSession needs a SessionProvider");
  return value;
}
