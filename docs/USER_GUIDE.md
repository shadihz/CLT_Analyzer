# CLT Laminate Analyzer 3.0 - user guide

Start MATLAB in the CLT_Analyzer folder and type `CLT_Laminate_Analyzer`. The window has:
- the workflow column on the left: steps 1-4 and a short summary of the laminate;
- the page of the current step;
- the status line at the bottom (green = done, red = a refusal or an error with its reason) and the **Next** button.

The laminate is analysed again after every change, so there is no Analyze button. The plate, the studies and the optimisation
run only when you press their buttons. A plate result from older inputs is not shown as current.

## Step 1 Material & layup
![Step 1](images/step1_layup.png)
- **Materials in this project** lists the materials the layup may use. **Materials...** opens the material library window:
  - search the library and **Add to project** / **Remove from project**;
  - **New**, or edit a material in its form (elastic, strength, thermal and moisture data, Puck parameters, nonlinear shear);
  - **Import (CSV, PDF)...**: a CSV in the format of docs/material_import_template.csv, or NCAMP / CMH-17 PDF tables (needs
    `pdftotext`). The option "import strengths as B-basis" turns mean, SD and n into B-basis values.
- **Layup**: one row per ply (material, angle in degrees, thickness in mm); row 1 is the bottom ply. **Add**, **Delete**,
  **Up**, **Down**, **Mirror** (makes the stack symmetric).
- **Laminate properties**: Ex, Ey, Gxy, nu_xy, thickness, flexural modulus, the laminate type in words, and the stack drawing.

## Step 2 Loads & environment
- **Laminate loads**: Nx, Ny, Nxy [N/mm] and Mx, My, Mxy [N mm/mm] on the laminate.
- **Environment**: switch on temperature and moisture to get residual stresses and warpage (service and cure temperature,
  moisture in % mass). **Advanced** gives a through-thickness temperature gradient, moisture uptake over time and property
  degradation. The per-material data (k3, D3, Mm) are in the material form.

## Step 3 Analysis
The list on the left chooses what to set up.

### Laminate options
Failure criterion (maximum stress, maximum strain, Tsai-Hill, Tsai-Wu with F12*, Hashin, Puck, mechanism-based), in-situ
strengths, nonlinear in-plane shear (progressive damage), the free-edge strip width. **Advanced** holds the settings of the
mechanism-based criterion.

### Plate
![Plate](images/step3_plate.png)

Four tabs; the drawing on the right shows the plate, its supports (C1, C2, ...) and loads. Click tools above the drawing add
supports, loads and outline vertices with the mouse.
- **Shape & mesh**:
  - size a x b and elements nx x ny (uniform or graded);
  - mesh: manual, auto: error target, or auto: scenario;
  - cutouts (rectangles, circles, presets such as L-shape or central hole);
  - an exact mesh around one hole or V-notch (4-node or 9-node elements);
  - a four-sided plate (corner coordinates);
  - a free outline (any polygon, triangle mesh, click to draw vertices).
- **Supports**: a row per edge segment or point. Types:
  - simply supported (hard), pinned / soft SS (w only), clamped, fixed (all DOF);
  - symmetry plane, roller (in-plane normal), in-plane fixed (u, v);
  - rigid edge (prescribed u, v), rigid edge (normal only, the edge free to slide), rigid rail (free rotation, with its pin
    position). The rigid edges take the displacements u0, v0 (also with nonlinear in-plane shear and in the transient analysis,
    where the moving supports carry their inertia). Where a rigid edge and another support hold the same node, the moved value
    is taken (a warning says so); two rigid edges cannot move one node to different places.
- **Loads**: uniform pressure, point loads, patch loads and edge line loads; the in-plane loads of step 2 act on the plate edges.
  **Weight and masses** (X105): tick *self-weight* and give the gravity vector [m/s2] (default gz = -9.81: the plate lies flat;
  gy = -9.81: it stands on its edge y = 0 and its weight is an in-plane load, so the buckling analysis gives the critical multiple of
  its own weight). The weight follows the ply densities (rho of the materials, also of laminate zones). The masses table takes point
  masses [kg] and mass patches [kg/m2, or kg spread over the material inside the rectangle]: in statics they weigh m g (with gravity
  on), in natural frequencies and the transient they are added mass. The transient starts at rest in equilibrium under the weight; the
  load history acts on the other loads only. The report lists the weight, the mass and its centre.
- **Solve**:
  - **Solve static: pressure and loads, with failure check**;
  - **Natural frequencies**; **Buckling load factor** (the factor multiplies all in-plane loads, or the rigid-edge
    displacement);
  - **Convergence study** (mesh x1, x2, x4 with Richardson extrapolation);
  - **Transient response** (step, pulses, ramp, sine; Newmark average acceleration);
  - **Advanced**: large deflection (von Karman, with an initial imperfection w0, arc-length path past load maxima), finite
    strain, transverse-shear factors (including 3-D matched). The list **bifurcations** reports the load factor of every limit
    point and bifurcation the solve passes ('detect'), or, with the arc-length path, follows the buckled branch of a perfect plate
    without an imperfection ('switch branch'); the status line and the plate report name the points and the switches.

  Every solve writes a report with an accuracy estimate. Results outside the validated range are marked NOT VALIDATED, or NOT
  VALID (for example a linear solve with a deflection near or above the thickness).

### Studies
Pick a question, then a method:

| Question | Methods |
|---|---|
| How does a result change with one input? | Parameter sweep |
| Which inputs matter? | Sensitivity (one at a time); design of experiments (2-level, 3-level, central composite, Box-Behnken) with a response surface |
| How likely is failure, with scatter in the inputs? | Monte Carlo (laminate or plate); reliability (FORM / SORM, laminate or plate) |
| What design values do my test data give? | Basis values from test data; basis values from batches and environments (pooled, CMH-17) |

Random inputs are added in a table; **Random inputs from material SD** fills them from the material scatter. **Run study**
shows the result in step 4.

### Layup optimisation
The goal can be:
- maximum buckling load;
- maximum first-ply failure load;
- the maximum of the smaller of both;
- the stiffest layup (no failure, no buckling);
- the fewest plies.

Set the allowed angles and the total number of plies (a multiple of 4; a range for the fewest plies). Design rules are
optional, for example at least 10 % of the plies in each of 0, +45, -45, 90. The search is exact (branch and bound over
symmetric stacks). **Use this layup** in the results copies the best stack into step 1.

## Step 4 Results
![Step 4](images/step4_results.png)

The list on the left:
- **Laminate pages**: ply strains & stresses; failure (all criteria, envelopes); stiffness against direction; environment
  effects; layup & fibre directions; report; free edge.
- **Plate pages**: report; mode table; transient w(t); convergence; field maps.
- **Studies** and **Layup optimisation**.

![Field map](images/plate_fieldmap.png)

Field maps show any result (deflection, stresses per ply or of the critical ply, failure index, ...) on the 2-D plate and in 3-D
with the deformed shape. The controls above the maps choose the surface, layer, mode, colours and section cut. The controls below
give:
- the plot along a path and the query of a node or element;
- animation of modes and time histories (**Play**, **Export GIF / MP4...**);
- CSV export.

## Menus
- **File**:
  - **Open model...** loads a model file, analyses it again and says on the status line whether the saved results reproduce.
  - **Save model...** stores all inputs, a note, the results and a SHA-256 fingerprint of the inputs; identical fingerprints
    mean identical inputs.
  - **Load example** gives ready laminates.
  - **Materials...** opens the material library; **Export materials (CSV)...** writes the project materials.
  - **Export report...** writes the report (Word / PDF with MATLAB Report Generator, otherwise text).
  - **Batch run model files...** analyses the chosen model files one after the other; the table is on Results > Studies.
- **View**: text size (small, normal, large), maximise window.
- **Help**: plate guide (how to read the plate results), About (version).

## Case studies
case_studies/README.md lists model files of published experiments. The files stay local; they are not in the public
repository. For each one: open it with **File > Open model...**, then press the button named in its note.
- Crawley 1979: natural frequencies of cantilever plates.
- Nemeth 1990: buckling of plates with a central hole, by a uniform edge load or a rigid platen.
- Adams 2003: V-notched rail shear.
- A six-hole shear panel as a design demonstration.

The README gives the measured or published value next to the tool's value.

## Without the window
The calculation modules can be called from scripts; see docs/README.md (examples) and docs/MODULES.md (all public functions).
