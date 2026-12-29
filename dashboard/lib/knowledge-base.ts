"use client";

import { useCallback, useEffect, useState } from "react";

import { api } from "./api";

export type Crop = {
  crop_id: string;
  name_en: string;
  name_ur: string;
  phase: number;
  active: boolean;
};

export type Disease = {
  disease_id: string;
  crop_id: string;
  name_en: string;
  name_ur: string;
  symptoms_en: string;
  symptoms_ur: string;
  cause_en: string;
  cause_ur: string;
  spread_en: string;
  spread_ur: string;
  low_max: number;
  moderate_max: number;
  source_ids: string[];
  active: boolean;
};

export type Source = {
  source_id: string;
  title: string;
  organisation: string;
  year: number;
  url: string | null;
  used_by: number;
};

/** Loads a list and gives a `reload` to call after a change. */
export function useList<T>(path: string) {
  const [items, setItems] = useState<T[]>();
  const [error, setError] = useState("");

  const reload = useCallback(async () => {
    try {
      setItems(await api<T[]>(path));
      setError("");
    } catch (e) {
      setError(errorText(e));
    }
  }, [path]);

  useEffect(() => {
    void reload();
  }, [reload]);

  return { items, error, reload };
}

export function errorText(error: unknown): string {
  return error instanceof Error ? error.message : "Something went wrong. Try again.";
}
