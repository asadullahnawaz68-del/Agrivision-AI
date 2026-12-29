"""The classes of the detection model, in the order of its outputs (DD-01, phase 1).

The disease ids are the ids of the knowledge base (`backend/.../seed_data/diseases.json`), so the
app finds the name and the description of a result without a second list.
"""

from typing import NamedTuple


class LeafClass(NamedTuple):
    id: str
    crop_id: str
    disease_id: str | None  # None means healthy


CLASSES = [
    LeafClass("cotton_bacterial_blight", "cotton", "cotton_bacterial_blight"),
    LeafClass("cotton_healthy", "cotton", None),
    LeafClass("cotton_leaf_curl", "cotton", "cotton_leaf_curl"),
    LeafClass("rice_bacterial_leaf_blight", "rice", "rice_bacterial_leaf_blight"),
    LeafClass("rice_blast", "rice", "rice_blast"),
    LeafClass("rice_brown_spot", "rice", "rice_brown_spot"),
    LeafClass("rice_healthy", "rice", None),
    LeafClass("wheat_healthy", "wheat", None),
    LeafClass("wheat_leaf_rust", "wheat", "wheat_leaf_rust"),
    LeafClass("wheat_septoria_leaf_blotch", "wheat", "wheat_septoria_leaf_blotch"),
    LeafClass("wheat_stripe_rust", "wheat", "wheat_stripe_rust"),
]
CLASS_IDS = [c.id for c in CLASSES]
