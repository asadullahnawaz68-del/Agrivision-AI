"use client";

import { FirebaseError } from "firebase/app";
import { sendPasswordResetEmail, signInWithEmailAndPassword } from "firebase/auth";
import { useRouter } from "next/navigation";
import { useEffect, useState, type FormEvent } from "react";

import { Logo } from "@/components/Logo";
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

  // Every signed-in state is shown by the dashboard layout, including "access denied".
  const signedIn = state.status !== "loading" && state.status !== "signed-out";
  useEffect(() => {
    if (signedIn) router.replace("/");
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
        <Logo />
        <h1>Crop disease insights for Punjab</h1>
        <p>See where diseases are spreading, publish verified advice and support farmers sooner.</p>
      </section>
      <section className="login-main">
        <form className="card" onSubmit={signIn}>
          <h2>Sign in</h2>
          <p className="muted">Use your dashboard account.</p>
          <label>
            Email
            <input
              type="email"
              autoComplete="username"
              required
              value={email}
              onChange={(e) => setEmail(e.target.value)}
            />
          </label>
          <label>
            Password
            <input
              type="password"
              autoComplete="current-password"
              required
              value={password}
              onChange={(e) => setPassword(e.target.value)}
            />
          </label>
          {error && <p className="error" role="alert">{error}</p>}
          {info && <p className="info" role="status">{info}</p>}
          <button className="primary" disabled={busy}>
            {busy ? "Signing in…" : "Sign in"}
          </button>
          <button type="button" className="text" onClick={resetPassword}>
            Forgot password?
          </button>
          <p className="muted small">For agriculture officers, administrators and analysts</p>
        </form>
      </section>
    </main>
  );
}
