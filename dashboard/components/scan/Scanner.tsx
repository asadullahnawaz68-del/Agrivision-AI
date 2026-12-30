"use client";

import { useCallback, useEffect, useRef, useState, type ChangeEvent } from "react";

import { Icon } from "@/components/Icon";
import site from "@/components/site/site.module.css";
import { api, ApiError } from "@/lib/api";
import { preparePhoto, type PhotoCheck } from "@/lib/leaf-photo";

import styles from "./scan.module.css";

/** The words of the app, so that a farmer reads the same advice in both places. */
const ANSWERS: Record<PhotoCheck["result"], {
  title: string; titleUr: string; text: string; tips: string[];
}> = {
  blurry: {
    title: "Photo is too blurry",
    titleUr: "تصویر دھندلی ہے",
    text: "We cannot see the leaf clearly enough.",
    tips: ["Hold the phone steady with both hands", "Tap the leaf to focus", "Keep about 15 cm from the leaf"],
  },
  too_dark: {
    title: "Photo is too dark",
    titleUr: "تصویر بہت تاریک ہے",
    text: "There is not enough light to see the leaf.",
    tips: ["Go outside or near a window", "Keep your shadow off the leaf"],
  },
  too_bright: {
    title: "Photo is too bright",
    titleUr: "تصویر بہت روشن ہے",
    text: "The light hides the marks on the leaf.",
    tips: ["Move the leaf into the shade", "Do not point the phone at the sun"],
  },
  not_supported_leaf: {
    title: "Leaf not recognised",
    titleUr: "پتا پہچانا نہیں گیا",
    text: "We could not recognise a wheat, rice or cotton leaf. The check can be wrong, so if it is one of these, try another photo.",
    tips: ["Photograph one leaf only", "Let the leaf fill the frame", "Use a plain background"],
  },
  accepted: {
    title: "The photo is good",
    titleUr: "تصویر ٹھیک ہے",
    text: "It is clear enough for a disease check. That check is not on the website yet, so we cannot say if this leaf is healthy or sick.",
    tips: [],
  },
};

const CROPS: Record<string, { name: string; nameUr: string }> = {
  wheat: { name: "Wheat", nameUr: "گندم" },
  rice: { name: "Rice", nameUr: "چاول" },
  cotton: { name: "Cotton", nameUr: "کپاس" },
};

type Photo = { file: Blob; url: string };

function cameraMessage(error: unknown): string {
  const name = error instanceof DOMException ? error.name : "";
  if (name === "NotAllowedError") {
    return "The camera is blocked. Allow it for this website in your browser, or choose a photo.";
  }
  if (name === "NotFoundError") return "No camera was found. Choose a photo instead.";
  if (name === "NotReadableError") {
    return "Another app is using the camera. Close it and try again, or choose a photo.";
  }
  return "The camera could not open. Choose a photo instead.";
}

function Answer({ check }: { check: PhotoCheck }) {
  const answer = ANSWERS[check.result];
  const crop = check.crop_id ? CROPS[check.crop_id] : undefined;
  const box = useRef<HTMLDivElement>(null);
  // On a phone the answer can start below the screen.
  useEffect(() => {
    box.current?.scrollIntoView({ block: "nearest" });
  }, []);
  return (
    <div ref={box} className={styles.answer} data-good={check.result === "accepted"}>
      <h2>{answer.title}</h2>
      <p dir="rtl" lang="ur">{answer.titleUr}</p>
      {crop && <p><b>Looks like: {crop.name}</b> <span dir="rtl" lang="ur">{crop.nameUr}</span></p>}
      <p>{answer.text}</p>
      {answer.tips.length > 0 && <ul>{answer.tips.map((tip) => <li key={tip}>{tip}</li>)}</ul>}
    </div>
  );
}

/** Camera or gallery, then the photo, then the answer of the server. */
export function Scanner() {
  const video = useRef<HTMLVideoElement>(null);
  const gallery = useRef<HTMLInputElement>(null);
  const cameraApp = useRef<HTMLInputElement>(null);
  const stream = useRef<MediaStream>(null);
  const attempt = useRef(0); // a camera that opens after the visitor left must be closed again

  const [camera, setCamera] = useState<"off" | "opening" | "on">("off");
  const [cameras, setCameras] = useState<string[]>([]);
  const [blocked, setBlocked] = useState(false);
  const [photo, setPhoto] = useState<Photo>();
  const [checking, setChecking] = useState(false);
  const [check, setCheck] = useState<PhotoCheck>();
  const [error, setError] = useState("");

  const closeCamera = useCallback(() => {
    attempt.current++;
    stream.current?.getTracks().forEach((track) => track.stop());
    stream.current = null;
    setCamera("off");
  }, []);

  useEffect(() => closeCamera, [closeCamera]);
  useEffect(() => () => {
    if (photo) URL.revokeObjectURL(photo.url);
  }, [photo]);

  function clear() {
    setPhoto(undefined);
    setCheck(undefined);
    setError("");
  }

  async function openCamera(deviceId?: string) {
    // Some browsers inside other apps have no live camera. The camera app of the phone still works.
    if (!navigator.mediaDevices?.getUserMedia) return cameraApp.current?.click();
    clear();
    closeCamera();
    const mine = attempt.current;
    setCamera("opening");
    try {
      const opened = await navigator.mediaDevices.getUserMedia({
        video: {
          ...(deviceId ? { deviceId: { exact: deviceId } } : { facingMode: "environment" }),
          width: { ideal: 1920 },
          height: { ideal: 1440 },
        },
      });
      if (mine !== attempt.current) return opened.getTracks().forEach((track) => track.stop());
      stream.current = opened;
      opened.getVideoTracks()[0]?.addEventListener("ended", () => {
        if (stream.current !== opened) return;
        closeCamera();
        setError("The camera stopped. Open it again.");
      });
      if (video.current) {
        video.current.srcObject = opened;
        await video.current.play();
      }
      const devices = await navigator.mediaDevices.enumerateDevices();
      if (mine !== attempt.current) return;
      setCameras(devices.filter((d) => d.kind === "videoinput").map((d) => d.deviceId));
      setBlocked(false);
      setCamera("on");
    } catch (e) {
      if (mine !== attempt.current) return;
      closeCamera();
      setBlocked(true);
      setError(cameraMessage(e));
    }
  }

  function nextCamera() {
    const now = stream.current?.getVideoTracks()[0]?.getSettings().deviceId ?? "";
    void openCamera(cameras[(cameras.indexOf(now) + 1) % cameras.length]);
  }

  async function use(source: Blob | HTMLVideoElement) {
    try {
      const file = await preparePhoto(source);
      closeCamera();
      clear();
      setPhoto({ file, url: URL.createObjectURL(file) });
    } catch {
      closeCamera();
      clear();
      setError("This photo could not be opened. Choose a JPEG or PNG photo.");
    }
  }

  function choose(event: ChangeEvent<HTMLInputElement>) {
    const file = event.target.files?.[0];
    event.target.value = ""; // so that the same photo can be chosen again
    if (file) void use(file);
  }

  async function send() {
    if (!photo) return;
    setError("");
    setChecking(true);
    const form = new FormData();
    form.append("image", photo.file, "leaf.jpg");
    try {
      setCheck(await api<PhotoCheck>("/photo-checks", "POST", form));
    } catch (e) {
      setError(e instanceof ApiError ? e.message : "The check failed. Try again.");
    } finally {
      setChecking(false);
    }
  }

  const live = camera !== "off";
  return (
    <section className={styles.scanner} aria-label="Leaf photo">
      <div className={styles.stage} data-checking={checking}>
        <video ref={video} hidden={!live} playsInline muted aria-label="Camera" />
        {photo && <img src={photo.url} alt="Your photo" />}
        {!live && !photo && <Icon name="camera" size={64} />}
        {camera === "opening" && <p>Opening the camera… Allow it if your browser asks.</p>}
        {!photo && <i className={styles.frame} />}
        {checking && <i className={styles.beam} />}
        {camera === "on" && cameras.length > 1 && (
          <button className={styles.swap} onClick={nextCamera} aria-label="Change camera">
            <Icon name="swap" />
          </button>
        )}
      </div>

      <div role="status">
        {checking && <p>Checking the photo… The first check can take a few seconds.</p>}
        {check && <Answer check={check} />}
      </div>
      {error && <p className="error" role="alert">{error}</p>}

      <div className={styles.actions}>
        {live && (
          <>
            <button className={site.gold} disabled={camera !== "on"} onClick={() => video.current && use(video.current)}>
              <Icon name="camera" />Take photo
            </button>
            <button className={site.line} onClick={closeCamera}>Cancel</button>
          </>
        )}
        {!live && photo && !check && (
          <button className={site.gold} disabled={checking} onClick={send}>
            <Icon name="check" />Check this photo
          </button>
        )}
        {!live && (
          <>
            <button
              className={photo && !check ? site.line : site.gold}
              disabled={checking} onClick={() => openCamera()}
            >
              <Icon name="camera" />{photo ? "Take another photo" : "Open camera"}
            </button>
            <button className={site.line} disabled={checking} onClick={() => gallery.current?.click()}>
              <Icon name="photo" />Choose from gallery
            </button>
          </>
        )}
        {!live && blocked && !photo && (
          <button className={`${site.line} ${styles.phoneOnly}`} onClick={() => cameraApp.current?.click()}>
            Use the camera app of the phone
          </button>
        )}
      </div>
      <input ref={gallery} type="file" accept="image/*" hidden onChange={choose} aria-label="Photo from gallery" />
      <input ref={cameraApp} type="file" accept="image/*" capture="environment" hidden onChange={choose} aria-label="Photo from the camera app" />
    </section>
  );
}
