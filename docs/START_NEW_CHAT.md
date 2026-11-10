# How to start a new chat

In Claude Code (desktop app, Code tab), open the CLT_Analyzer folder and say:

> Read docs/START_NEW_CHAT.md and docs/PROJECT_CONTEXT.md (section 8 is the working protocol). Today's task: <task>.

The code, documents and validation data are all in this git repository; the papers (docs/*.pdf, validation/benchmarks/sources/*.pdf)
stay local. Check the state with `runAll` in MATLAB R2025b (about 30 min; the GUI test about 15 min of it).

## State (2026-11-10)
- Branch main, nothing pushed (the user pushes). Last full run: runValidation 471, runSmokeTest 36, runBenchmarks 39, runGuiTest 98, all PASS.
- Roadmap (docs/ROADMAP.md): phases A, C, D, E, F done; B0-B3, B6 (levels 1-2), B7, B8 done. Open: B4 (triangle meshes, MITC3),
  B5 (9-node MITC9). Planned and confirmed by the user on 2026-11-10 (plan below); "Future possibilities" X1-X48 are the skipped parts.
- docs/reviews/2026-11-05-ub-mode-review.md: all ten findings fixed (outcome table at the end).

## Workflow the user asked for (every roadmap step)
1. ub-mode skill (~/.claude/skills/ub-mode): plan with ecc:plan and WAIT for the user's go-ahead; tests first (a row that fails for the
   right reason, then the code); levers; small commits saying Why / What / Proved; an action log in the final report.
2. Every plan lists helpful papers with DOI and asks the user for them (they put them in validation/benchmarks/sources/).
3. Never invent material data; skipped or unfinished parts go into ROADMAP "Future possibilities" (X rows).
4. No commit attribution lines; do not push.
5. Levers: CRAP (validation/crapReport.m, profiled runAll, gate: every new or touched function complexity <= 9), duplication
   (devtools/dryer.py: no function pair >= 0.8), mutation (validation/mutateRun.m against a fast group script that sets allPass;
   it edits the source temporarily: never commit while it runs), pkgtool (devtools/pkgtool.py check: layering
   materials < core < failure < plate < gui_helpers / GUI; no local functions outside validation, helpers go in private/).
   Run pkgtool with: "/c/Program Files/Calibre2/calibre-debug.exe" -e devtools/pkgtool.py -- check  (modules: regenerates docs/MODULES.md)

## Proof tools for refactors (devtools/pin, devtools/extract.py)
- pinRec_.m: put `pinRec_('name',nargout,nargin,{'arg1',...}); % PINTEMP` as line 2 of a function, set CLT_PIN to a folder, run the
  tests: the inputs (with nargout and rng state) are saved, deduplicated. replayPins(dir,'ref'|'cmp') replays them before and after a
  change and compares with isequaln (firstDiff names the first difference). Remove the hooks (sed '/% PINTEMP$/d') before committing.
- guiLog_.m: append `guiLog_('tag',cellText); %GUITEMP` to a GUI line and set CLT_GUILOG to log texts during runGuiTest (GUI functions
  cannot be replayed); diff the logs before / after with solve times masked.
- extract.py: moves line ranges of a MATLAB file word for word into new nested functions (spec JSON, see the header).
- runValidation(verbose,{'BI','BJ'}) runs single groups (seconds to minutes).

## Practical notes
- Long MATLAB runs: `matlab -batch "run('script.m')" > log` in the background, then read the log; MCP MATLAB calls time out.
- A GateGuard hook asks for facts before the first edit of a file (callers, purpose, user's words) and before the first Bash command:
  state them, then retry.
- Bash heredocs break on MATLAB transposes ('): write files with the Write tool.
- GUI (CLT_Laminate_Analyzer.m) is one function with nested callbacks sharing one workspace: check a new top-level name with grep.
- PDF text: pdftotext -layout; scanned books: "/c/Program Files/Calibre2/app/bin/pdftoppm.exe" -r 75 -gray -f P -l P -png, then read
  the image.

## Plan B4 / B5 (confirmed 2026-11-10; papers supplied: Lee & Bathe 2004 MITC3, Bucalem & Bathe 1993 MITC9, Zienkiewicz & Zhu 1992,
## Bathe Finite Element Procedures 2014, Ochoa & Reddy 1992)
- Shared: mesh object gets m.type ('quad4' | 'tri3' | 'quad9'), m.elems (connectivity), m.faces (corner nodes for plots and edges);
  plateQuadMesh fills them for 4-node meshes; the ~12 files that read m.quads move to elems / faces with a per-type element routine.
  Pin the 4-node path first (pinRec_ on plateSolveQ, plateQuadAssemble, plateRecover, plateProbeQ, plateAccuracyQ).
- B5 first: quad4 -> quad9 upgrade of any quadrilateral mesh (shared mid-side nodes), MITC9 (9-node Lagrange, assumed transverse
  shear at the 2 x 3 tying points, 3 x 3 integration), element-order choice in the GUI. Rows BL: Ochoa & Reddy Table 3.7-2 (two-layer
  antisymmetric cross-ply, uniform load, a/h = 10, material 1: E1/E2 = 25, G12 = G13 = 0.5 E2, G23 = 0.2 E2, nu12 = 0.25, k = 5/6;
  SS1 supports: centre w*E2*h^3*100/(p*a^4) = 1.950 for N = 2, 0.958 for N = 10 with a 2 x 2 nine-node quarter plate = 4 x 4 full),
  convergence to the Navier series, patch tests, no thin-plate locking, better convergence rate than quad4.
- B4: polygon outline + holes (cutout table) -> constrained delaunayTriangulation with interior points at a target size, quality
  report; MITC3 (Lee & Bathe 2004); optional nodal smoothing by SPR (Zienkiewicz & Zhu 1992); GUI 'free outline (triangle mesh)'.
  Rows BK: patch tests, rigid-body modes, convergence to Navier, a/h = 1000 no locking, clamped circular plate w = q a^4/(64 D),
  triangle vs O-grid holed plate, equilibrium.
- Later (X rows): frequencies / buckling on these meshes (Ochoa & Reddy Tables 3.7-3, 3.7-4), mesh advisor level 3 on triangles,
  curved edges (X48), nonlinear shear on these meshes (X44).

## Memory (Claude Code auto-memory, loaded each session)
record-skipped-work-on-roadmap, ask-for-papers, papers-to-obtain, ub-mode-workflow, review-fixes-before-e9 (done).
