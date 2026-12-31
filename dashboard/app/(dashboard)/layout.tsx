"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { Fragment, useEffect, useLayoutEffect, useRef, type ReactNode } from "react";

import { Icon, isIcon } from "@/components/Icon";
import { Avatar } from "@/components/dashboard/Avatar";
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

/** A small title stands above the first page of each group. */
const GROUPS: Record<string, string> = {
  crops: "Knowledge base",
  diseases: "Knowledge base",
  entries: "Knowledge base",
  sources: "Knowledge base",
  analytics: "Insights",
  district_map: "Insights",
  cases: "Insights",
  feedback: "Insights",
  models: "Insights",
  users: "Administration",
};

/** Guards every dashboard page and draws the menu that the API returned for the role. */
export default function DashboardLayout({ children }: { children: ReactNode }) {
  const { state, retry, logOut } = useSession();
  const router = useRouter();
  const pathname = usePathname();
  const signedOut = state.status === "signed-out";
  const nav = useRef<HTMLElement>(null);

  // Tells the style where the open page is in the menu, so that the light can slide there.
  useLayoutEffect(() => {
    const open = nav.current?.querySelector<HTMLElement>("[aria-current]");
    nav.current?.style.setProperty("--here", `${open?.offsetTop ?? 0}px`);
    nav.current?.style.setProperty("--here-size", `${open?.offsetHeight ?? 0}px`);
    // On a phone the menu is a row that scrolls sideways.
    nav.current?.scrollTo({ left: (open?.offsetLeft ?? 0) - 60 });
  }, [pathname, state]);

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
        <Link className="button" href="/account">My account</Link>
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
        <nav aria-label="Main menu" ref={nav}>
          {menu.map((item, i) => (
            <Fragment key={item.key}>
              {GROUPS[item.key] && GROUPS[item.key] !== GROUPS[menu[i - 1]?.key ?? ""] && (
                <h2>{GROUPS[item.key]}</h2>
              )}
              {item.available ? (
                <Link href={item.path} aria-current={item.path === pathname ? "page" : undefined}>
                  {isIcon(item.key) && <Icon name={item.key} />}
                  {MENU_LABELS[item.key] ?? item.key}
                </Link>
              ) : (
                <span className="planned">
                  {isIcon(item.key) && <Icon name={item.key} />}
                  {MENU_LABELS[item.key] ?? item.key} <small>Soon</small>
                </span>
              )}
            </Fragment>
          ))}
        </nav>
        <div className="account">
          <Avatar name={user.name} />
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
