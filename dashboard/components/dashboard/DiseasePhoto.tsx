import Image from "next/image";

import { Icon } from "@/components/Icon";
import { diseasePhoto } from "@/lib/disease-photos";

/** A small example photo, or an icon for a disease that was added later. */
export function DiseasePhoto({ id }: { id: string }) {
  const photo = diseasePhoto(id);
  return photo
    ? <Image src={photo} alt="" width={48} height={48} unoptimized />
    : <span className="tile"><Icon name="diseases" /></span>;
}
