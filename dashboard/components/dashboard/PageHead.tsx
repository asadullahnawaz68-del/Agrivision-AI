import type { ReactNode } from "react";

import { Icon, type IconName } from "@/components/Icon";

/** The top of a page: what it is for, and its main action. */
export function PageHead(props: {
  icon: IconName;
  title: string;
  note: string;
  children?: ReactNode;
}) {
  return (
    <div className="page-head">
      <span className="tile"><Icon name={props.icon} size={24} /></span>
      <div>
        <h1>{props.title}</h1>
        <p className="muted">{props.note}</p>
      </div>
      {props.children}
    </div>
  );
}
