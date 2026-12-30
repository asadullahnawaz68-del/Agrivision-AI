/** The initials of a person in a circle. */
export function Avatar({ name }: { name: string }) {
  const words = name.trim().split(/\s+/);
  const letters = [words[0], words.length > 1 ? words.at(-1) : ""].map((word) => word?.[0] ?? "");
  return <b className="avatar" aria-hidden="true">{letters.join("").toUpperCase()}</b>;
}
