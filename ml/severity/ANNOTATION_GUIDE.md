# Drawing the masks in CVAT (S2-15)

The masks are the "true answer" that the severity service is tested against. Two people must draw
the same photo the same way, so follow these rules.

## Set up

1. Make a free account on <https://app.cvat.ai> and create one project with three labels, in this
   order and with exactly these names: `background`, `leaf`, `lesion`.
2. Choose about 100 photos first: at least 10 for every disease and 5 healthy leaves for every crop.
   Take single leaves, field photos and different light. Use our own photos and public photos whose
   licence allows it (`data/disease_register.csv`).
3. Give every photo a unique file name. The file name connects the photo and the mask.

## Draw

1. **Leaf:** mark the one leaf that the photo is about, with its whole outline. Include the diseased
   parts, holes made by the disease and the midrib. Leave out the stem and the leaves behind it.
2. **Lesion:** on top of the leaf, mark everything that the disease changed. This includes the
   yellow ring around a spot. For rust, mark the pustules and not the green between them.
3. **Not a lesion:** shadow, water drops, dust, shine, the midrib and torn edges.
4. Zoom in until you see single pixels at the edge. When you cannot decide, ask the other person and
   write the decision here.

Cotton leaf curl has no lesions, so it is not annotated.

## Check each other

Both people draw the same 10 photos first. Compare the percentages. When they differ by more than
5 points on average, talk about it and draw them again before you go on.

## Export

Tasks > Actions > Export task dataset > **Segmentation mask 1.1**. Unzip it, then:

```
cd ml
python -m severity.import_masks <unzipped export> <folder with the photos>
python -m severity.unet
python -m severity.compare
python -m severity.compare --use
```

A quarter of the photos is kept for the test and is never used for training. The last command copies
the U-Net to the server only when its percentages are closer to yours than the colour rules.
