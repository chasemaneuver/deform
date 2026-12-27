# DeForm · Letter M

[Download the MP4](https://github.com/chasemaneuver/deform/raw/main/media/DeForm-M.mp4) · [Video file in the repository](media/DeForm-M.mp4) · 1280 × 720 · 25 fps · 11 s

![Deformation of the letter M with a fixed viewpoint](media/DeForm-M.gif)

The preview above uses fewer frames than the MP4. The blue profile is the reference geometry, the dashed green profile is the linearised map and the red profile is the finite map. At the start all three profiles coincide. The readout shows the nine inputs and the two determinants.

## Reproduce the final frame

Open the repository folder in MATLAB and run `Funzione_DeForm`. Choose **Finale del filmato**. This switches the finite model and sets the sliders together.

| Final inputs | First | Second | Third |
| --- | ---: | ---: | ---: |
| Rotation (x, y, z) in radians | 0.80 | 0.75 | 0.45 |
| Shear (xy, xz, yz) | 0.90 | −0.35 | 0.25 |
| Normal (xx, yy, zz) | 0.60 | −0.30 | 0.90 |

The animation visits 199 distinct states and holds the first and last states for a total of 26 and 52 frames respectively. At the endpoint the linearised map has determinant **3.978** and the finite map has determinant **1.677125**.

Entering the same values in the default app model gives a finite determinant of about **3.32012** because that model uses exponential stretches and successive simple shears. Select **Ripristina** to return to the default model.

## Play or export in MATLAB

```matlab
Animazione_letteraM
Animazione_letteraM('my-animation.mp4')
```

The second command requires a new file name and MPEG-4 support. The repository already includes the full movie.
