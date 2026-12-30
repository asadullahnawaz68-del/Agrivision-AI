/** Grey lines in the place of a table that is still loading. */
export function Loading() {
  return (
    <div className="loading-rows">
      <span className="hidden">Loading…</span>
      {[0, 1, 2, 3, 4].map((row) => <div key={row} className="skeleton" aria-hidden="true" />)}
    </div>
  );
}
