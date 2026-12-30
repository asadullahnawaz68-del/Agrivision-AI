/** Line icons on a 24 by 24 grid. */
const PATHS = {
  overview: "M4 4h7v9H4zM13 4h7v5h-7zM13 11h7v9h-7zM4 15h7v5H4z",
  crops: "M12 21v-9M12 12C12 7 8 5 4 5c0 5 3 7 8 7ZM12 15c0-5 4-7 8-7 0 5-3 7-8 7Z",
  diseases: "M12 7a5 5 0 0 1 5 5v2a5 5 0 0 1-10 0v-2a5 5 0 0 1 5-5ZM9 5l1.5 2.2M15 5l-1.5 2.2M3 13h4M17 13h4M4 7l3.5 3M20 7l-3.5 3M4 20l3.5-3M20 20l-3.5-3",
  entries: "M6 3h9l4 4v14H6zM9 11h7M9 15h7M9 7h3",
  sources: "M12 6C9 4 6 4 3 5v13c3-1 6-1 9 1 3-2 6-2 9-1V5c-3-1-6-1-9 1Zm0 0v13",
  analytics: "M4 20V4M4 20h16M8 16v-5M12 16V8M16 16v-7",
  district_map: "m3 6 6-2 6 2 6-2v14l-6 2-6-2-6 2ZM9 4v14M15 6v14",
  cases: "M3 7h18v13H3zM8 7V4h8v3",
  feedback: "M4 4h16v12H9l-5 4zM8 9h8M8 12h5",
  models: "M12 3l8 4.5v9L12 21l-8-4.5v-9zM12 12l8-4.5M12 12v9M12 12 4 7.5",
  users: "M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8ZM2 21c0-5 3-7 7-7s7 2 7 7M16 3.5a4 4 0 0 1 0 7M18 14.5c2.5.8 4 3 4 6.5",
  mail: "M3 6h18v12H3zM3 7l9 6 9-6",
  lock: "M5 11h14v9H5zM8 11V8a4 4 0 0 1 8 0v3",
  search: "M11 4a7 7 0 1 1 0 14 7 7 0 0 1 0-14ZM16 16l4.5 4.5",
  next: "M5 12h14M13 6l6 6-6 6",
  back: "M19 12H5M11 6l-6 6 6 6",
  add: "M12 5v14M5 12h14",
  check: "m5 12.5 4.5 4.5L19 7.5",
  scan: "M4 8V4h4M16 4h4v4M20 16v4h-4M8 20H4v-4M4 12h16",
  camera: "M3 8h4l2-3h6l2 3h4v11H3zM12 10a3.5 3.5 0 1 1 0 7 3.5 3.5 0 0 1 0-7Z",
  photo: "M4 4h16v16H4zM4 16l5-5 4 4 2.5-2.5L20 17M15 8.5h.01",
  swap: "M4 9a8 8 0 0 1 14-3l2 2M20 4v4h-4M20 15a8 8 0 0 1-14 3l-2-2M4 20v-4h4",
  play: "M8 5v14l11-7Z",
  signOut: "M10 4H5v16h5M9 12h11M16 8l4 4-4 4",
} as const;

export type IconName = keyof typeof PATHS;

export function isIcon(name: string): name is IconName {
  return name in PATHS;
}

export function Icon({ name, size = 20 }: { name: IconName; size?: number }) {
  return (
    <svg
      viewBox="0 0 24 24" width={size} height={size} aria-hidden="true" className="icon"
      fill={name === "play" ? "currentColor" : "none"} stroke="currentColor" strokeWidth="1.9"
      strokeLinecap="round" strokeLinejoin="round"
    >
      <path d={PATHS[name]} />
    </svg>
  );
}
