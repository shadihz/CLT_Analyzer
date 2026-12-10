function CLT_Laminate_Analyzer(varargin)
%CLT_LAMINATE_ANALYZER  composite laminate and plate analysis: opens the workflow GUI  (v3)
%
%   Run:   >> CLT_Laminate_Analyzer          ('v3' is still accepted and gives the same window)
%   Needs: MATLAB R2019b or newer (uifigure, uigridlayout), base MATLAB only.
%
%   Workflow (left column of the window): 1 Layup & materials, 2 Loads & environment, 3 Analysis (laminate options, plate,
%   studies, layup optimisation), 4 Results. File: open / save model files, examples, material library, report (Word / PDF),
%   materials CSV, batch run. Code: module gui/ (guiShell, model struct, pure model functions), calculation modules core,
%   failure, plate, study, report, modelio, materials (docs/MODULES.md).
%
%   Conventions
%     * Layer 1 = BOTTOM ply (z = -h/2); last layer = TOP ply
%     * Angle = rotation of fibre axis 1 from laminate x-axis, CCW positive
%     * Units: E,G in GPa | strengths in MPa | t in mm | alpha in 1e-6/K
%              beta = strain per unit moisture MASS FRACTION (m/m per m/m)
%              A in N/mm | B in N | D in N.mm | N in N/mm | M in N.mm/mm
%     * dT = T - Tsf (service minus stress-free temperature), moisture in % mass
%     * Library data are typical literature values - replace with your own.
%     * Tg0 per material (0 = no hot/wet degradation, e.g. metals).
% Module: gui (public)  |  the entry point; the single-function GUI of v2 was replaced in plan W2b (slice S8)
here = fileparts(mfilename('fullpath')); addpath(genpath(here));   % make the module folders visible
guiShell();
end
