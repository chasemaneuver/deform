# From Deformation Theory to Interactive Visualization: Development of an Application for Engineering Education

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=flat-square)](LICENSE)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25696417.svg)](https://doi.org/10.5281/zenodo.25696417)
[![Zenodo views](media/badges/zenodo-views.svg)](https://doi.org/10.5281/zenodo.25696417)
[![Zenodo downloads](media/badges/zenodo-downloads.svg)](https://doi.org/10.5281/zenodo.25696417)
[![ResearchGate paper](media/badges/researchgate.svg)](https://www.researchgate.net/publication/414776694_From_Deformation_Theory_to_Interactive_Visualization_Development_of_an_Application_for_Engineering_Education)
[![ORCID: 0009-0007-3304-8042](media/badges/orcid.svg)](https://orcid.org/0009-0007-3304-8042)

**DeForm** is a MATLAB application for comparing linearised and finite deformation. Change the rotation, shear and normal inputs of a three-dimensional letter **M** and watch how its edges and volume change.

## Previews
### Application preview

![DeForm application interface with interactive deformation and rotation controls](media/app-figura25.png)

*DeForm interface: interactive rotation, shear and normal-deformation controls, with a comparison of the reference, linearised and finite configurations and determinant-based orientation checks.*

### Animation preview

[![The reference M in blue, the linearised map in dashed green and the finite map in red](media/DeForm-M.gif)](Video_animazione_lettera_M.md)

[Download the full MP4](https://github.com/chasemaneuver/deform/raw/main/media/DeForm-M.mp4) · [Animation and model details](Video_animazione_lettera_M.md) · [Run the tests](#tests)

## Quick start

Download or clone this repository. Open its root folder in MATLAB and run

```matlab
Funzione_DeForm
```

Try rotating the M about the z-axis with all other sliders at zero. The finite rotation preserves every edge length. In the linearised view, the eight edges in the two planar profiles lengthen while the five connecting edges remain unchanged. The plot title reports the determinant of each map.

Choose **Finale del filmato** to reproduce the last frame using the same parameters and finite map as the movie. **Ripristina** resets the sliders, view and default model.

### Project scope

I developed DeForm as an individual academic project in Aerospace Engineering at Politecnico di Milano. The accompanying paper discusses structural mechanics through the SpaceX CRS-7 accident, the MATLAB examples illustrate general kinematics and the limits of linearisation.

Start with the square to compare nominal strains along six fibres. The image example applies the same two mapping methods to a colour image. The cube and the extruded **M** extend the comparison to three dimensions. Two further examples use four cubes to explore a spatially varying deformation and the Poisson effect under compression.

### Project context

This repository is associated with an academic aerospace engineering project and is not an official publication of Politecnico di Milano. The codes are shared for documentation, reproducibility, and portfolio purposes.

### Kinematic model and limitations

The displacement gradient has symmetric and skew-symmetric parts.

$$
\mathbf{H}=\nabla_{\!\mathbf{X}}\mathbf{u}
=\boldsymbol{\varepsilon}+\mathbf{W},
$$

where

$$
\boldsymbol{\varepsilon}
=\frac{1}{2}\left(\mathbf{H}+\mathbf{H}^{\mathsf T}\right),
\qquad
\mathbf{W}
=\frac{1}{2}\left(\mathbf{H}-\mathbf{H}^{\mathsf T}\right).
$$

The finite-deformation examples prescribe a deformation mapping through a deformation gradient $\mathbf{F}$ assembled from rotation, stretch, and shear transformations. The associated Green–Lagrange strain tensor is

$$
\mathbf{E}
=\frac{1}{2}\left(\mathbf{F}^{\mathsf T}\mathbf{F}-\mathbf{I}\right).
$$

The finite transformations are intended to illustrate kinematic differences and the limits of the infinitesimal approximation. Their result depends on the selected parameter definitions and on the order in which the transformations are composed. Except for the position-dependent example, the prescribed mappings are spatially homogeneous.

The prescribed rotation angles enter the skew matrix in full. The factor of one half in the skew projection cancels when the two opposite entries are subtracted. The off-diagonal entries of the symmetric input carry half the engineering shear.

The large-input examples for the square, cube and static M deliberately reverse orientation. The finite determinants are −0.22 in the square and −0.39825 in the cube and static M. These cases demonstrate an inadmissible material deformation. A positive determinant alone cannot establish the accuracy of the linearised prediction.

The scripts are educational examples. A structural design assessment would also require a constitutive model, suitable boundary conditions and an equilibrium solution.

## Repository structure

The sixteen MATLAB source files are in the repository root. The [media](media) directory contains the MP4, its animated preview and the app preview. The [tests](tests) directory contains the test suite and reference data.

### MATLAB files

| File | Purpose |
|---|---|
| `Deformazioni_quadrato_2D.m` | Compares infinitesimal and finite deformation of a square and evaluates Green–Lagrange strain, fibre strains, rigid-body rotation, axial deformation, and pure shear. |
| `Deformazione_immagine_2D.m` | Applies the two kinematic descriptions to a user-supplied colour image using inverse coordinate mapping and bilinear interpolation. |
| `Deformazione_cubo_3D.m` | Extends the comparison to a cube and reports the difference between finite and infinitesimal strain measures. |
| `Deformazione_funzione_posizione.m` | Compares the mapped vertices of four cubes with the continuous map in the xy plane. |
| `Effetto_Poisson.m` | Shows axial shortening and lateral expansion of an ideal isotropic solid under uniform compression. |
| `mappaPosizioneDeForm.m` | Evaluates the continuous map, its gradient and the local Jacobian determinant. |
| `confrontoCubiDeForm.m` | Draws the initial and mapped geometry with a companion section or projection. |
| `Deformazione_letteraM_3D.m` | Compares the reference, infinitesimally deformed, and finitely deformed configurations of an extruded letter **M**. |
| `Animazione_letteraM.m` | Plays the deformation of the letter **M** and optionally writes a new MP4 file. |
| `datiMDeForm.m` | Defines the shared geometry, connectivity and final parameters. |
| `cinematicaMDeForm.m` | Evaluates both finite models and the common linear comparison. |
| `scenaMDeForm.m` | Draws all three configurations on a single MATLAB grid with a fixed orthographic view. |
| `pannelloDeForm.m` | Arranges the input values and legend alongside the plotted configurations. |
| `scalaFibreDeForm.m` | Sets the colour scale for the engineering strains of the six fibres. |
| `statoMappaDeForm.m` | Checks the determinants, numerical invertibility and orientation of the two maps and tests the symmetric factor for positive definiteness. |
| `Funzione_DeForm.m` | Provides the interactive DeForm interface, with sliders controlling three rotations, three angular shears, and three normal-deformation parameters. |

### Software requirements

- Tested in MATLAB R2024b Update 6 on Windows.
- The image example uses Image Processing Toolbox. Choose an RGB image when prompted.
- The animation uses MATLAB graphics. Export requires the MPEG-4 profile of `VideoWriter`. The video test uses `VideoReader`.

## Examples

Run any of these commands from the repository root.

```matlab
Deformazioni_quadrato_2D
Deformazione_immagine_2D
Deformazione_cubo_3D
Deformazione_funzione_posizione
Effetto_Poisson
Deformazione_letteraM_3D
Animazione_letteraM
```

The square, cube and image scripts start with the large inputs. Select one input block at a time to try other cases. The image example uses a different set of large inputs, with both maps preserving orientation.

`Deformazione_letteraM_3D` starts with the small inputs. To try the large case, set `casoGrande = true` in the input section of the script. Angles are in radians.

### Four-cube examples

The position-dependent map uses normal parameters 0.2 and −0.1, with shear parameter 0.15. Its gradient includes the spatial derivatives of the mapping coefficients. The 3D panel connects the mapped nodes, while the planar projection samples the continuous field.

The uniaxial example uses a Young's modulus of 1 GPa, a Poisson ratio of 0.35 and a force of −1 MN distributed over 4 m². The factor of 1,000 applies only to displacements in the drawing. The physical shortening of a 1 m specimen is 0.25 mm. Keep the helper functions in the same folder as the scripts.

### Supplementary animation

Run `Animazione_letteraM` to play the sequence or `Animazione_letteraM('new-movie.mp4')` to export to a new file.

The app starts with exponential stretches and ordered simple shears. The movie uses the symmetric factor `I + epsilon` followed by the same rotation `Rz Ry Rx`. Both draw the linear comparison `I + epsilon + w`. A simple shear also has a skew part, so the two finite models generally have different first-order expansions in the presence of shear.

## Tests

In a fresh MATLAB session, open the repository root. Some demonstration scripts close figures. Run the full suite with

```matlab
addpath('tests')
runDeFormTests
```

For the numerical checks alone, run `verificaNumeri` after adding the tests folder. The suite reads reference CSVs from [tests/fixtures](tests/fixtures) and generates its own RGB input. It runs without a local copy of the paper. The full suite also launches the six examples, exercises the app, checks the 199 animation states and decodes all 275 frames in [the supplied MP4](media/DeForm-M.mp4).

## Citation

M. Vrapi, *From Deformation Theory to Interactive Visualization: Development of an Application for Engineering Education*, Zenodo, 2026. [DOI 10.5281/zenodo.25696417](https://doi.org/10.5281/zenodo.25696417).

The DOI above identifies the archived paper. This repository contains subsequent code revisions. For reproducibility, include the Git commit used in your calculations.

## License

The source code in this repository is distributed under the MIT License. See the [`LICENSE`](LICENSE) file for the complete terms. The associated paper and any separately archived supplementary material are distributed under the terms specified in their respective publication records.

## Author

- Michelle Vrapi ([ORCID](https://orcid.org/0009-0007-3304-8042))

Politecnico di Milano, Department of Aerospace Science and Technology (DAER).
