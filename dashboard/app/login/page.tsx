"use client";

import { FirebaseError } from "firebase/app";
import { sendPasswordResetEmail, signInWithEmailAndPassword } from "firebase/auth";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useState, type FormEvent } from "react";

import { Icon } from "@/components/Icon";
import { Logo } from "@/components/Logo";
import { PasswordInput } from "@/components/PasswordInput";
import { WheatScene } from "@/components/WheatScene";
import { firebaseAuth } from "@/lib/firebase";
import { useSession } from "@/lib/session";

function signInMessage(error: unknown): string {
  const code = error instanceof FirebaseError ? error.code : "";
  if (code === "auth/too-many-requests") return "Too many attempts. Wait a few minutes.";
  if (code === "auth/network-request-failed") return "No connection. Try again.";
  if (code === "auth/user-disabled") return "This account is deactivated.";
  if (["auth/invalid-credential", "auth/wrong-password", "auth/user-not-found"].includes(code)) {
    return "Incorrect email or password.";
  }
  console.error(error);
  return "Sign-in failed. Try again.";
}

export default function LoginPage() {
  const router = useRouter();
  const { state } = useSession();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [info, setInfo] = useState("");
  const [busy, setBusy] = useState(false);
  const [capsLock, setCapsLock] = useState(false);
  const [morning, setMorning] = useState(false);

  // Every signed-in state is shown by the dashboard layout, including "access denied".
  const signedIn = state.status !== "loading" && state.status !== "signed-out";
  useEffect(() => {
    if (signedIn) router.replace("/overview");
  }, [signedIn, router]);

  async function signIn(event: FormEvent) {
    event.preventDefault();
    setError("");
    setInfo("");
    setBusy(true);
    try {
      await signInWithEmailAndPassword(firebaseAuth(), email.trim(), password);
    } catch (e) {
      setError(signInMessage(e));
    } finally {
      setBusy(false);
    }
  }

  async function resetPassword() {
    setError("");
    setInfo("");
    if (!email.trim()) return setError("Type your email first, then choose “Forgot password?”.");
    try {
      await sendPasswordResetEmail(firebaseAuth(), email.trim());
      setInfo("If this email has an account, a reset link is on its way.");
    } catch (e) {
      setError(signInMessage(e));
    }
  }

  return (
    <main className="login">
      <section className="login-side">
        <WheatScene day={morning ? 1 : 0.12} />
        <Link href="/" aria-label="AgriVision AI website"><Logo /></Link>
        <div>
          <h1>Crop disease insights, worldwide</h1>
          <p>See where diseases are spreading, publish verified advice and support farmers sooner.</p>
        </div>
      </section>
      <section className="login-main">
        <form onSubmit={signIn}>
          <h2>Sign in</h2>
          <p className="muted">Use your dashboard account.</p>
          <div className="field">
            <Icon name="mail" />
            <input
              id="email" type="email" autoComplete="username" placeholder=" " required
              value={email} onChange={(e) => setEmail(e.target.value)}
            />
            <label htmlFor="email">Email</label>
          </div>
          <div className="field">
            <Icon name="lock" />
            <PasswordInput
              id="password" autoComplete="current-password" placeholder=" " required
              value={password} onChange={(e) => setPassword(e.target.value)} onShow={setMorning}
              onKeyUp={(e) => setCapsLock(e.getModifierState("CapsLock"))}
            />
            <label htmlFor="password">Password</label>
          </div>
          {capsLock && <p className="muted small" role="status">Caps Lock is on.</p>}
          {error && <p className="error shake" role="alert">{error}</p>}
          {info && <p className="info" role="status">{info}</p>}
          <button className="primary" disabled={busy}>
            {busy ? <><i className="spinner" />Signing in…</> : "Sign in"}
          </button>
          <button type="button" className="text" onClick={resetPassword}>
            Forgot password?
          </button>
          <p className="muted small">For agriculture officers, administrators and analysts</p>
          <Link href="/scan">Scan a leaf without signing in</Link>
        </form>
      </section>
    </main>
  );
}
