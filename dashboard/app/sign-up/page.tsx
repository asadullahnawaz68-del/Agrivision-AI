"use client";

import { createUserWithEmailAndPassword, sendEmailVerification, updateProfile } from "firebase/auth";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useState, type FormEvent } from "react";

import { AccountFrame } from "@/components/account/AccountFrame";
import { TermsBox } from "@/components/account/TermsBox";
import { Icon } from "@/components/Icon";
import { PasswordInput } from "@/components/PasswordInput";
import { accountMessage, rememberTerms } from "@/lib/account";
import { firebaseAuth } from "@/lib/firebase";
import { useSession } from "@/lib/session";

/** The same rule as in the app. */
const isGoodPassword = (text: string) => text.length >= 8 && /\p{L}/u.test(text) && /\d/.test(text);

/** AM-01 on the website: an ordinary account. The email is verified on the next page. */
export default function SignUpPage() {
  const router = useRouter();
  const { state } = useSession();
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [again, setAgain] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);
  const [morning, setMorning] = useState(false);

  // While busy, the account exists already but the email was not sent yet.
  const signedIn = state.status !== "loading" && state.status !== "signed-out";
  useEffect(() => {
    if (signedIn && !busy) router.replace("/account");
  }, [signedIn, busy, router]);

  async function signUp(event: FormEvent) {
    event.preventDefault();
    setError("");
    if (name.trim().length < 2) return setError("Write your name.");
    if (!isGoodPassword(password)) {
      return setError("Use at least 8 characters with a letter and a number.");
    }
    if (password !== again) return setError("The passwords are not the same.");
    setBusy(true);
    try {
      const { user } = await createUserWithEmailAndPassword(firebaseAuth(), email.trim(), password);
      rememberTerms();
      // The next page can send the link again, so a problem here does not stop anything.
      await updateProfile(user, { displayName: name.trim() }).catch(console.error);
      await sendEmailVerification(user).catch(console.error);
      router.replace("/account");
    } catch (e) {
      setError(accountMessage(e));
      setBusy(false);
    }
  }

  return (
    <AccountFrame
      title="Create your account"
      text="One account for the website and the app, free for every farmer."
      morning={morning}
    >
      <form onSubmit={signUp}>
        <h2>Create account</h2>
        <p className="muted">Already have one? <Link href="/login">Sign in</Link></p>
        <div className="field">
          <Icon name="users" />
          <input
            id="name" autoComplete="name" placeholder=" " required maxLength={80}
            value={name} onChange={(e) => setName(e.target.value)}
          />
          <label htmlFor="name">Full name</label>
        </div>
        <div className="field">
          <Icon name="mail" />
          <input
            id="email" type="email" autoComplete="email" placeholder=" " required
            value={email} onChange={(e) => setEmail(e.target.value)}
          />
          <label htmlFor="email">Email</label>
        </div>
        <div className="field">
          <Icon name="lock" />
          <PasswordInput
            id="password" autoComplete="new-password" placeholder=" " required
            value={password} onChange={(e) => setPassword(e.target.value)} onShow={setMorning}
          />
          <label htmlFor="password">Password</label>
        </div>
        <div className="field">
          <Icon name="lock" />
          <PasswordInput
            id="again" autoComplete="new-password" placeholder=" " required
            value={again} onChange={(e) => setAgain(e.target.value)}
          />
          <label htmlFor="again">Confirm password</label>
        </div>
        <TermsBox />
        {error && <p className="error shake" role="alert">{error}</p>}
        <button className="primary" disabled={busy}>
          {busy ? <><i className="spinner" />Creating…</> : "Create account"}
        </button>
        <p className="muted small">
          This is a farmer account. Agriculture officers and analysts create one too, and then an
          administrator opens the dashboard for them.
        </p>
      </form>
    </AccountFrame>
  );
}
