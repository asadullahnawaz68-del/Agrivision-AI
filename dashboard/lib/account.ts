import { FirebaseError } from "firebase/app";

import { api, ApiError } from "./api";
import { firebaseAuth } from "./firebase";

/** What GET /users/me returns, as far as the website needs it. */
export type Profile = { user_id: string; name: string; email: string | null; role: string };

/** The same version as `AppConfig.termsVersion` of the app. Change both together. */
export const TERMS_VERSION = "1.1";

/**
 * The person accepts the terms before the email is verified, and the API needs a profile first.
 * Kept for each account, because two people may share a computer.
 */
const acceptedKey = () => `agrivision-terms-${firebaseAuth().currentUser?.uid}`;

export const rememberTerms = () => localStorage.setItem(acceptedKey(), new Date().toISOString());
export const termsAccepted = () => localStorage.getItem(acceptedKey()) !== null;

/** OH-02. When this fails, it is tried again the next time the account page opens. */
export async function sendTerms() {
  const acceptedAt = localStorage.getItem(acceptedKey());
  if (!acceptedAt) return;
  try {
    await api("/consents", "POST", {
      terms_version: TERMS_VERSION, accepted_at: acceptedAt, share_photos: false,
    });
    localStorage.removeItem(acceptedKey());
  } catch (error) {
    console.error(error);
  }
}

export const myProfile = () => api<Profile>("/users/me");

/** AM-01: the API always makes a farmer. Only an administrator can give another role. */
export async function createProfile(name: string): Promise<Profile> {
  let profile: Profile;
  try {
    profile = await api<Profile>("/users", "POST", { name: name.trim(), language: "en" });
  } catch (error) {
    if (!(error instanceof ApiError) || error.code !== "already_registered") throw error;
    profile = await myProfile(); // made in another tab, or the first answer was lost
  }
  await sendTerms();
  return profile;
}

const MESSAGES: Record<string, string> = {
  "auth/too-many-requests": "Too many attempts. Wait a few minutes.",
  "auth/network-request-failed": "No connection. Try again.",
  "auth/email-already-in-use": "This email already has an account. Sign in instead.",
  "auth/invalid-email": "Type a valid email address.",
  "auth/weak-password": "Use at least 8 characters with a letter and a number.",
  "auth/password-does-not-meet-requirements":
    "Use at least 8 characters with a letter and a number.",
};

export function accountMessage(error: unknown): string {
  const code = error instanceof FirebaseError ? error.code : "";
  if (MESSAGES[code]) return MESSAGES[code];
  if (!(error instanceof FirebaseError) && error instanceof Error) return error.message;
  console.error(error);
  return "Something went wrong. Try again.";
}
