"use client";

import { useState, type InputHTMLAttributes } from "react";

type Props = Omit<InputHTMLAttributes<HTMLInputElement>, "type"> & {
  onShow?: (shown: boolean) => void;
};

/** A password field with a button that shows and hides what was typed. */
export function PasswordInput({ onShow, ...input }: Props) {
  const [shown, setShown] = useState(false);

  function toggle() {
    setShown(!shown);
    onShow?.(!shown);
  }

  return (
    <>
      <input {...input} type={shown ? "text" : "password"} />
      <button
        type="button" className="eye" aria-pressed={shown}
        aria-label={shown ? "Hide password" : "Show password"} onClick={toggle}
      >
        <svg
          viewBox="0 0 24 24" width="24" height="24" fill="none" stroke="currentColor"
          strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true"
        >
          <path d="M2 12s3.6-6.5 10-6.5S22 12 22 12s-3.6 6.5-10 6.5S2 12 2 12Z" />
          <circle className="pupil" cx="12" cy="12" r="3.2" fill="currentColor" />
          <path className="slash" pathLength="1" d="M4 3.5 20 20.5" />
        </svg>
      </button>
    </>
  );
}
