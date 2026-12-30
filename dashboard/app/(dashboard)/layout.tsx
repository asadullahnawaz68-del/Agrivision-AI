"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useEffect, type ReactNode } from "react";

import { Icon, isIcon } from "@/components/Icon";
import { Logo } from "@/components/Logo";
import { Notice } from "@/components/Notice";
import { Search } from "@/components/Search";
import { ROLE_LABELS, useSession } from "@/lib/session";

const MENU_LABELS: Record<string, string> = {
  overview: "Overview",
  crops: "Crops",
  diseases: "Diseases",
  entries: "Advice entries",
  sources: "Sources",
  analytics: "Analytics",
  district_map: "Disease map",
  cases: "Cases",
  feedback: "Feedback",
  models: "Models",
  users: "Users",
};

function initials(name: string): string {
  const words = name.trim().split(/\s+/);
  return [words[0], words.length > 1 ? words.at(-1) : ""].map((word) => word?.[0] ?? "").join("");
}

/** Guards every dashboard page and draws the menu that the API returned for the role. */
export default function DashboardLayout({ children }: { children: ReactNode }) {
  const { state, retry, logOut } = useSession();
  const router = useRouter();
  const pathname = usePathname();
  const signedOut = state.status === "signed-out";

  useEffect(() => {
    if (signedOut) router.replace("/login");
  }, [signedOut, router]);

  const signOutButton = <button onClick={logOut}>Sign out</button>;

  if (state.status === "loading" || signedOut) return <p className="loading">Loading…</p>;
  if (state.status === "deactivated") {
    return (
      <Notice title="Account deactivated" text="Contact an administrator to turn it on again.">
        {signOutButton}
      </Notice>
    );
  }
  if (state.status === "denied") {
    return (
      <Notice
        title="Access denied"
        text="The dashboard is for agriculture officers, administrators and analysts."
      >
        {signOutButton}
      </Notice>
    );
  }
  if (state.status === "error") {
    return (
      <Notice title="The dashboard could not open" text={state.message}>
        <button className="primary" onClick={retry}>Try again</button>
        {signOutButton}
      </Notice>
    );
  }

  const { user, menu } = state.session;
  const planned = menu.some((item) => item.path === pathname && !item.available);
  const allowed = menu.some((item) => item.path === pathname && item.available);

  return (
    <div className="shell">
      <aside>
        <Logo />
        <nav aria-label="Main menu">
          {menu.map((item) =>
            item.available ? (
              <Link
                key={item.key}
                href={item.path}
                aria-current={item.path === pathname ? "page" : undefined}
              >
                {isIcon(item.key) && <Icon name={item.key} />}
                {MENU_LABELS[item.key] ?? item.key}
              </Link>
            ) : (
              <span key={item.key} className="planned">
                {isIcon(item.key) && <Icon name={item.key} />}
                {MENU_LABELS[item.key] ?? item.key} <small>Soon</small>
              </span>
            ),
          )}
        </nav>
        <div className="account">
          <b aria-hidden="true">{initials(user.name)}</b>
          <div>
            <strong>{user.name}</strong>
            <small>{ROLE_LABELS[user.role]}</small>
          </div>
          <button onClick={logOut} aria-label="Sign out" title="Sign out">
            <Icon name="signOut" />
          </button>
        </div>
      </aside>
      <main>
        <Search pages={menu.filter((item) => item.available).map(({ key, path }) => ({
          name: MENU_LABELS[key] ?? key, path,
        }))} />
        <div className="page" key={pathname}>
          {allowed ? (
            children
          ) : (
            <>
              <h1>{planned ? "Coming soon" : "Page not available"}</h1>
              <p className="muted">
                {planned
                  ? "This page is planned for a later sprint."
                  : "Your role does not include this page."}
              </p>
            </>
          )}
        </div>
      </main>
    </div>
  );
}
