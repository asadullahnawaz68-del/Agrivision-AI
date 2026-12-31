"use client";

import { sendEmailVerification } from "firebase/auth";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useCallback, useEffect, useState, type FormEvent } from "react";

import { AccountFrame } from "@/components/account/AccountFrame";
import { TermsBox } from "@/components/account/TermsBox";
import { Avatar } from "@/components/dashboard/Avatar";
import { Icon } from "@/components/Icon";
import {
  accountMessage, createProfile, myProfile, rememberTerms, sendTerms, termsAccepted, type Profile,
} from "@/lib/account";
import { ApiError } from "@/lib/api";
import { firebaseAuth } from "@/lib/firebase";
import { useSession } from "@/lib/session";

type Step =
  | { at: "loading" }
  | { at: "verify"; email: string }
  | { at: "name"; name: string }
  | { at: "ready"; profile: Profile }
  | { at: "deactivated" }
  | { at: "error"; message: string };

/** Where this person is: the email not verified, no profile yet, or everything done. */
async function findStep(): Promise<Step> {
  const user = firebaseAuth().currentUser;
  if (!user) return { at: "loading" }; // the page is leaving to the sign-in page
  try {
    const profile = await myProfile();
    await sendTerms();
    return { at: "ready", profile };
  } catch (error) {
    if (!(error instanceof ApiError)) throw error;
    if (error.code === "account_deactivated") return { at: "deactivated" };
    if (error.code !== "profile_not_found") return { at: "error", message: error.message };
  }
  if (!user.emailVerified) return { at: "verify", email: user.email ?? "" };
  const name = user.displayName?.trim() ?? "";
  if (name.length < 2 || !termsAccepted()) return { at: "name", name };
  try {
    return { at: "ready", profile: await createProfile(name) };
  } catch (error) {
    return { at: "error", message: accountMessage(error) };
  }
}

/** The page of an ordinary account. It also finishes a sign-up that was left halfway. */
export default function AccountPage() {
  const router = useRouter();
  const { state, logOut } = useSession();
  const [step, setStep] = useState<Step>({ at: "loading" });
  const [error, setError] = useState("");
  const [info, setInfo] = useState("");
  const [busy, setBusy] = useState(false);

  const status = state.status;
  const open = useCallback(() => void findStep().then(setStep), []);
  useEffect(() => {
    if (status === "signed-out") router.replace("/login");
    else if (status !== "loading") open();
  }, [status, open, router]);

  async function run(action: () => Promise<void>) {
    setError("");
    setInfo("");
    setBusy(true);
    try {
      await action();
    } catch (e) {
      setError(accountMessage(e));
    } finally {
      setBusy(false);
    }
  }

  const check = () => run(async () => {
    const user = firebaseAuth().currentUser;
    if (!user) return;
    await user.reload();
    if (!user.emailVerified) {
      return setError("The link has not been opened yet. Open it, then try again.");
    }
    await user.getIdToken(true); // the old token still says "not verified"
    setStep(await findStep());
  });

  const resend = () => run(async () => {
    const user = firebaseAuth().currentUser;
    if (!user) return;
    await sendEmailVerification(user);
    setInfo("Sent. Look in the spam folder too.");
  });

  function finish(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const name = String(new FormData(event.currentTarget).get("name"));
    void run(async () => {
      rememberTerms();
      setStep({ at: "ready", profile: await createProfile(name) });
    });
  }

  const messages = (
    <>
      {error && <p className="error shake" role="alert">{error}</p>}
      {info && <p className="info" role="status">{info}</p>}
    </>
  );
  const signOut = <button type="button" className="text" onClick={logOut}>Sign out</button>;

  return (
    <AccountFrame
      title="Your AgriVision account"
      text="Use the same email and password in the app."
      morning={step.at === "ready"}
    >
      <div className="card-form">
        {step.at === "loading" && <p className="muted" role="status">Loading…</p>}

        {step.at === "verify" && (
          <>
            <h2>Check your inbox</h2>
            <p>We sent a link to <strong>{step.email}</strong>. Open it, then come back here.</p>
            <p className="muted small">If you do not see it, look in the spam folder.</p>
            {messages}
            <button className="primary" onClick={check} disabled={busy}>I opened the link</button>
            <button onClick={resend} disabled={busy}>Send the email again</button>
            {signOut}
          </>
        )}

        {step.at === "name" && (
          <form onSubmit={finish}>
            <h2>One last step</h2>
            <div className="field">
              <Icon name="users" />
              <input
                id="name" name="name" autoComplete="name" placeholder=" " required
                minLength={2} maxLength={80} defaultValue={step.name}
              />
              <label htmlFor="name">Full name</label>
            </div>
            <TermsBox />
            {messages}
            <button className="primary" disabled={busy}>Finish</button>
            {signOut}
          </form>
        )}

        {step.at === "ready" && (
          <>
            <div className="who">
              <Avatar name={step.profile.name} />
              <div>
                <h2>Welcome, {step.profile.name}</h2>
                <p className="muted">{step.profile.email}</p>
              </div>
            </div>
            <p className="info" role="status">
              Your account is ready. Log in with it in the AgriVision AI app.
            </p>
            <Link className="button primary" href="/scan"><Icon name="camera" />Scan a leaf</Link>
            {status === "ready" ? (
              <Link className="button" href="/overview">Open the dashboard</Link>
            ) : (
              <p className="muted small">
                The dashboard is for agriculture officers, administrators and analysts. If you are
                one, ask an administrator to change your role.
              </p>
            )}
            {signOut}
          </>
        )}

        {step.at === "deactivated" && (
          <>
            <h2>Account deactivated</h2>
            <p>Contact an administrator to turn it on again.</p>
            {signOut}
          </>
        )}

        {step.at === "error" && (
          <>
            <h2>Your account could not open</h2>
            <p className="error" role="alert">{step.message}</p>
            <button className="primary" onClick={open}>Try again</button>
            {signOut}
          </>
        )}
      </div>
    </AccountFrame>
  );
}
