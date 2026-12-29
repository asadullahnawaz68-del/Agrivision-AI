"use client";

import Link from "next/link";

import { ROLE_LABELS, useSession } from "@/lib/session";

export default function OverviewPage() {
  const { state } = useSession();
  if (state.status !== "ready") return null;
  const { user, menu } = state.session;
  const canEditContent = menu.some((item) => item.key === "crops");

  return (
    <>
      <h1>Welcome, {user.name}</h1>
      <p className="muted">You are signed in as {ROLE_LABELS[user.role].toLowerCase()}.</p>
      {canEditContent ? (
        <p>
          Start with the knowledge base: <Link href="/knowledge-base/crops">crops</Link>,{" "}
          <Link href="/knowledge-base/diseases">diseases</Link> and{" "}
          <Link href="/knowledge-base/sources">sources</Link>.
        </p>
      ) : (
        <p>The pages for your role are marked “Soon” in the menu. They open in later sprints.</p>
      )}
    </>
  );
}
