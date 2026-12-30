import styles from "./dashboard.module.css";

/** Where low, moderate and high begin, on a line from 0 to 100% of the leaf. */
export function SeverityBar({ low, moderate }: { low: number; moderate: number }) {
  return (
    <div className={styles.severity}>
      <div aria-hidden="true">
        <i style={{ flexGrow: low }} />
        <i style={{ flexGrow: moderate - low }} />
        <i style={{ flexGrow: 100 - moderate }} />
      </div>
      <span>&lt; {low}% / {low}–{moderate}% / &gt; {moderate}%</span>
    </div>
  );
}
