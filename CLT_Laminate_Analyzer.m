function CLT_Laminate_Analyzer()
%CLT_LAMINATE_ANALYZER  Classical Laminate Theory (CLT) calculator with GUI  (v2)
%
%   Run:   >> CLT_Laminate_Analyzer
%   Needs: MATLAB R2019b or newer (uifigure, uigridlayout, addStyle), base MATLAB only.
%
%   Features
%     * Any number of plies, several materials (elastic, strength, CTE, CME)
%     * Q, Qbar, A, B, D, inv(ABD), effective engineering constants
%     * Automatic recognition: symmetric, antisymmetric, balanced, cross-ply,
%       membrane/bending/fully/specially orthotropic, quasi-isotropic, couplings
%     * Ply strains/stresses (laminate and material axes) for N and M loads
%     * FAILURE: Max stress, Max strain, Tsai-Hill, Tsai-Wu, Hashin (first-ply
%       failure index FI and strength ratio SR per ply), failure envelope Nx-Ny
%     * HYGROTHERMAL: thermal + moisture strains, residual (cure) stresses,
%       warpage of unsymmetric laminates, laminate CTE/CME, hot/wet property
%       degradation (Chamis), strength vs. temperature for several moisture levels
%     * Views: stacking sequence, exploded 3D fibre directions, top view with
%       material axes, stress through thickness, directional stiffness
%     * Embedded MATERIAL LIBRARY (27 materials: carbon, glass, aramid, boron,
%       natural fibre, metals, GLARE ply, thermoplastics) - edit materialLibrary()
%     * PLATE FE (FSDT/MITC4) with editable constraints: edges, segments, points
%       at any coordinates, DOF-level control, click-to-place/delete, reactions
%       + failure SCENARIOS: fibre rupture, kinking, matrix cracking/crushing, shear,
%         delamination (interlaminar stresses), fibre pull-out, per-mechanism criteria
%       + natural frequencies and linear buckling with the same constraints
%       + ply stress / failure-index maps, pressure, patch, edge-line, point loads
%     * 31 ready-made layup EXAMPLES (Load example... menu) incl. hybrids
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

here = fileparts(mfilename('fullpath')); addpath(genpath(here));   % make the module folders visible
S = struct('selM',[],'selL',[],'R',[],'L',[],'M',[],'H',[],'F',[],'libSel',[],'plt',[],'env',[],'selCut',[],'selC',[],'selP',[],'selQ',[],'rec',[],'eig',[]);
S.animF = 1; S.animRes = []; S.animStop = false; S.animAx = []; S.queryLines = {}; S.view3Keep = []; S.rectAB = []; S.adapt = []; S.meshWhy = {};   % rectangle a, b while the four-sided outline is on; mesh advisor result (roadmap B6)        % animation (roadmap C3): displacement factor and, for large deflection, the result of the frame
S.matStats = table(cell(0,1),cell(0,1),zeros(0,1),zeros(0,1),zeros(0,1),cell(0,1),'VariableNames',{'material','property','mean','sd','n','source'});   % imported material statistics (roadmap F4)
deg = char(176);
critNames = {'Maximum stress','Maximum strain','Tsai-Hill','Tsai-Wu','Hashin','Mechanism-based (scenarios)','Puck (action plane)'};

%% ------------------------------------------------------------ main window
scr = get(groot,'ScreenSize');                              % window fits the screen (also with display scaling)
wf = min(1480,round(0.96*scr(3))); hf = min(860,round(0.88*scr(4)));
fig = uifigure('Name','Classical Laminate Theory - Laminate Analyzer v2', ...
    'Position',[max(1,round((scr(3)-wf)/2)) max(1,round((scr(4)-hf)/2)) wf hf]);
root = uigridlayout(fig,[2 2]);                             % row 1 = toolbar, row 2 = inputs | results
root.RowHeight = {'fit','1x'}; root.ColumnWidth = {'0.34x','0.66x'};
root.Padding = [6 6 6 6]; root.RowSpacing = 4;
inputsW = {'0.34x','0.66x'};                                % column widths when the input panel is visible
gTop = uigridlayout(root,[1 7]); gTop.Layout.Row = 1; gTop.Layout.Column = [1 2];
gTop.ColumnWidth = {'fit','fit',110,'fit','fit','fit','1x'}; gTop.Padding = [0 0 0 0];
btnInputs = uibutton(gTop,'state','Text','Hide input panel','Value',false,'ValueChangedFcn',@(~,~)toggleInputs());
uilabel(gTop,'Text','Text size:');
ddScale = uidropdown(gTop,'Items',{'Small','Normal','Large'},'ItemsData',[0.85 1 1.2], ...
    'Value',ternary(scr(4) < 800,0.85,1),'ValueChangedFcn',@(~,~)applyScale());
uibutton(gTop,'Text','Maximise window','ButtonPushedFcn',@(~,~)fitWindow());
uibutton(gTop,'Text','Save model...','ButtonPushedFcn',@(~,~)saveModelGui());
uibutton(gTop,'Text','Load model...','ButtonPushedFcn',@(~,~)loadModelGui());

%% ------------------------------------------------------------ left column
left = uigridlayout(root,[3 1]); left.Layout.Row = 2; left.Layout.Column = 1;
left.RowHeight = {'1x','fit','fit'};
left.Padding = [0 0 0 0]; left.RowSpacing = 4;
inTabs = uitabgroup(left);
tIn1 = uitab(inTabs,'Title','Laminate');
tIn2 = uitab(inTabs,'Title','Loads & environment');
tIn3 = uitab(inTabs,'Title','Failure settings');

% ---- tab 1: materials + library + layers
libAll = materialLibrary(); matSch = materialSchema();               % material table columns after the name (one definition)
libCats = [{'All categories'}, unique(libAll(:,1),'stable')'];
g1 = uigridlayout(tIn1,[8 1]);
g1.RowHeight = {'fit',135,'fit','fit','fit','fit','1x','fit'};
g1.Padding = [4 4 4 4]; g1.RowSpacing = 4;

uilabel(g1,'Text','1) Project materials  (scroll right: strengths, expansion data, Tg0)','FontWeight','bold');
tblM = uitable(g1,'ColumnName',[{'Name'} {matSch.header}], ...
    'ColumnEditable',true(1,numel(matSch) + 1), ...
    'ColumnFormat',[{'char'},repmat({'numeric'},1,numel(matSch))], ...
    'ColumnWidth',[{190} {matSch.width}], ...
    'CellEditCallback',@onEditM,'CellSelectionCallback',@(~,ev)setSel('selM',ev));

gM = uigridlayout(g1,[2 3]); gM.Padding = [0 0 0 0]; gM.RowHeight = {'fit','fit'};
uibutton(gM,'Text','New blank material','ButtonPushedFcn',@(~,~)addMat());
uibutton(gM,'Text','Delete selected material','ButtonPushedFcn',@(~,~)delMat());
uibutton(gM,'Text','Import materials...','ButtonPushedFcn',@(~,~)importMats(), ...
    'Tooltip',['Materials with mean, SD, n and source (roadmap F4): a CSV file (long or wide layout, US or SI units; see docs/material_import_template.csv), ' ...
    'or an NCAMP statistical analysis report or CMH-17 Vol. 2 as PDF or layout text (one material per environment).']);
cbMatB = uicheckbox(gM,'Text','strengths as B-basis','Tag','matBasis','Tooltip','Import strengths as normal B-basis values (mean - kB SD, STAT17 factors) where SD and n are given.');
uibutton(gM,'Text','Export materials (CSV)...','ButtonPushedFcn',@(~,~)exportMats());
uibutton(gM,'Text','Save to my library','ButtonPushedFcn',@(~,~)saveUserLib(),'Tooltip','Save the imported materials (those with statistics) to your user library: they appear in the library under User library at every start.');

gLib = uigridlayout(g1,[2 2]);
gLib.ColumnWidth = {'0.8x','1.2x'}; gLib.RowHeight = {'fit','fit'}; gLib.Padding = [0 0 0 0];
ddCat = uidropdown(gLib,'Items',libCats,'ValueChangedFcn',@(~,~)refreshLibList());
ddLib = uidropdown(gLib,'Items',{'-'},'ItemsData',1,'ValueChangedFcn',@(~,~)updateLibInfo());
uibutton(gLib,'Text','Add library material to project','FontWeight','bold', ...
    'ButtonPushedFcn',@(~,~)addFromLibrary(ddLib.Value));
uibutton(gLib,'Text','Browse full library...','ButtonPushedFcn',@(~,~)openLibrary());
libInfo = uilabel(g1,'Text','','WordWrap','on','FontAngle','italic','FontSize',11);

uilabel(g1,'Text','2) Layers   (row 1 = bottom ply)','FontWeight','bold');
tblL = uitable(g1,'ColumnName',{'Material','Angle [deg]','Thickness [mm]'}, ...
    'ColumnEditable',true(1,3), ...
    'ColumnFormat',{{'x'},'numeric','numeric'}, ...
    'ColumnWidth',{220,'auto','auto'}, ...
    'CellEditCallback',@(~,~)analyze(),'CellSelectionCallback',@onSelL);

gL = uigridlayout(g1,[1 5]); gL.Padding = [0 0 0 0];
uibutton(gL,'Text','Add','ButtonPushedFcn',@(~,~)addLayer());
uibutton(gL,'Text','Delete','ButtonPushedFcn',@(~,~)delRows(tblL,'selL','a layer row',@analyze));
uibutton(gL,'Text','Up','ButtonPushedFcn',@(~,~)moveLayer(-1));
uibutton(gL,'Text','Down','ButtonPushedFcn',@(~,~)moveLayer(+1));
uibutton(gL,'Text','Mirror','Tooltip','Append a mirrored copy of the stack on top (makes it symmetric)', ...
    'ButtonPushedFcn',@(~,~)mirrorLayers());

% ---- tab 2: loads and environment;  tab 3 (further down): failure criterion and mechanisms
g2 = uigridlayout(tIn2,[8 1]);
g2.RowHeight = {'fit','fit','fit','fit','fit','fit','fit','1x'};
g2.Padding = [6 6 6 6]; g2.RowSpacing = 6;

uilabel(g2,'Text','3) Applied mechanical loads   (N in N/mm, M in N.mm/mm)','FontWeight','bold');
gLoad = uigridlayout(g2,[2 6]);
gLoad.RowHeight = {'fit','fit'}; gLoad.Padding = [0 0 0 0];
loadNames = {'Nx','Ny','Nxy','Mx','My','Mxy'};
for ii = 1:6
    uilabel(gLoad,'Text',loadNames{ii},'HorizontalAlignment','center');
end
ef = gobjects(1,6);
for ii = 1:6
    ef(ii) = uieditfield(gLoad,'numeric','Value',0,'ValueChangedFcn',@(~,~)analyze());
end
ef(1).Value = 100;

uilabel(g2,'Text','4) Temperature & humidity (hygrothermal environment)','FontWeight','bold');
cbHT = uicheckbox(g2,'Text','Include thermal / moisture strains (residual stresses, warpage)', ...
    'Value',false,'ValueChangedFcn',@(~,~)analyze());
gEnv = uigridlayout(g2,[11 2]);
gEnv.ColumnWidth = {'1x',90}; gEnv.RowHeight = repmat({'fit'},1,11); gEnv.Padding = [0 0 0 0];
uilabel(gEnv,'Text','Service temperature T [C]  (bottom face if a gradient is set)');
edT = uieditfield(gEnv,'numeric','Value',23,'ValueChangedFcn',@(~,~)analyze());
uilabel(gEnv,'Text','Stress-free temperature Tsf [C]  (cure)');
edTsf = uieditfield(gEnv,'numeric','Value',177,'ValueChangedFcn',@(~,~)analyze());
uilabel(gEnv,'Text','Moisture content M [% mass]');
edM = uieditfield(gEnv,'numeric','Value',0,'Limits',[0 10],'ValueChangedFcn',@(~,~)analyze());
uilabel(gEnv,'Text','Top minus bottom face temperature [K]  (0 = uniform)');                  % roadmap E5
edDTz = uieditfield(gEnv,'numeric','Value',0,'Tag','envDTz','ValueChangedFcn',@(~,~)analyze());
uilabel(gEnv,'Text','Through-thickness conductivity k3 per material [W/mK], in material order (empty = equal)');
edK3 = uieditfield(gEnv,'text','Value','','Tag','envK3','ValueChangedFcn',@(~,~)analyze());
uilabel(gEnv,'Text','Moisture through the thickness');                                      % roadmap E5 stage B
edMoist = uidropdown(gEnv,'Items',{'uniform (M above)','diffusion (M above = initial)'},'ItemsData',{'uniform','diffusion'},'Value','uniform','Tag','envMoist','ValueChangedFcn',@(~,~)analyze());
uilabel(gEnv,'Text','Relative humidity of the exposure [%]');
edRH = uieditfield(gEnv,'numeric','Value',85,'Limits',[0 100],'Tag','envRH','ValueChangedFcn',@(~,~)analyze());
uilabel(gEnv,'Text','Exposure time [days]');
edDays = uieditfield(gEnv,'numeric','Value',365,'Limits',[0 Inf],'Tag','envDays','ValueChangedFcn',@(~,~)analyze());
uilabel(gEnv,'Text','Wet faces (the others sealed)');
edFaces = uidropdown(gEnv,'Items',{'both','top','bottom'},'Value','both','Tag','envFaces','ValueChangedFcn',@(~,~)analyze());
uilabel(gEnv,'Text','Diffusivity D3 per material [mm^2/s], in material order (empty = published data: T300/Fiberite 1034 only)');
edD3 = uieditfield(gEnv,'text','Value','','Tag','envD3','ValueChangedFcn',@(~,~)analyze());
uilabel(gEnv,'Text','Saturation moisture Mm per material [% mass] at this humidity (empty = published data)');
edMm = uieditfield(gEnv,'text','Value','','Tag','envMm','ValueChangedFcn',@(~,~)analyze());
cbDeg = uicheckbox(g2,'Text','Degrade matrix-dominated properties (E2,G12,G13,G23,Yt,Yc,S) with T and M (per-material Tg0)', ...
    'Value',true,'ValueChangedFcn',@(~,~)analyze());
envInfo = uilabel(g2,'Text','','WordWrap','on','FontAngle','italic');

g3 = uigridlayout(tIn3,[7 1]); g3.RowHeight = {'fit','fit','fit','fit','fit','fit','1x'}; g3.Padding = [6 6 6 6]; g3.RowSpacing = 6;
uilabel(g3,'Text','5) Failure criterion  (used for envelopes and summary plots)','FontWeight','bold');
gCrit = uigridlayout(g3,[1 4]);
gCrit.ColumnWidth = {'1x','fit',70,'fit'}; gCrit.Padding = [0 0 0 0];
ddCrit = uidropdown(gCrit,'Items',critNames,'ItemsData',1:7,'Value',4, ...
    'ValueChangedFcn',@(~,~)analyze());
uilabel(gCrit,'Text','Tsai-Wu F12* =');
edF12 = uieditfield(gCrit,'numeric','Value',-0.5,'ValueChangedFcn',@(~,~)analyze());
cbInSitu = uicheckbox(gCrit,'Text','In-situ strengths','Value',false,'Tag','inSitu','ValueChangedFcn',@(~,~)analyze(), ...
    'Tooltip','Transverse tensile and shear strengths of each ply as it sits in the laminate (Camanho et al. 2006): unidirectional plies with measured GIc / GIIc (library column in-situ = 1); the report lists the values.');

uilabel(g3,'Text','6) Failure mechanisms  (criterion "Mechanism-based")','FontWeight','bold');
mechNm = mechNames();
mechOpts = {{'Max stress','Max strain','Hashin (stress + shear)'}, ...
            {'Max stress','Max strain','Kinking (Budiansky-Fleck)'}, ...
            {'Max stress','Max strain','Hashin (stress + shear)'}, ...
            {'Max stress','Max strain','Quadratic (stress + shear)'}, ...
            {'Max stress','Max strain'}, ...
            {'Quadratic interlaminar (Brewer-Lagace)','Max interlaminar stress','Linear interaction','Fracture mechanics: G vs Gc (Benzeggagh-Kenane)'}, ...
            {'Shear-lag development length'}};
gMech = uigridlayout(g3,[7 3]); gMech.ColumnWidth = {26,'1x','1.3x'}; gMech.Padding = [0 0 0 0];
gMech.RowHeight = repmat({'fit'},1,7); gMech.RowSpacing = 2;
cbMech = gobjects(1,7); ddMech = gobjects(1,7);
for ii = 1:7
    cbMech(ii) = uicheckbox(gMech,'Text','','Value',true,'ValueChangedFcn',@(~,~)analyze());
    uilabel(gMech,'Text',mechNm{ii},'WordWrap','on');
    ddMech(ii) = uidropdown(gMech,'Items',mechOpts{ii},'ItemsData',1:numel(mechOpts{ii}),'ValueChangedFcn',@(~,~)analyze());
end
gMP = uigridlayout(g3,[6 3]); gMP.Padding = [0 0 0 0]; gMP.RowHeight = {'fit','fit','fit','fit','fit','fit'}; gMP.RowSpacing = 2;
uilabel(gMP,'Text','kink phi0 [deg]'); uilabel(gMP,'Text','fibre d [um]'); uilabel(gMP,'Text','IFSS [MPa]');
edPhi = uieditfield(gMP,'numeric','Value',2,'ValueChangedFcn',@(~,~)analyze());
edD = uieditfield(gMP,'numeric','Value',7,'ValueChangedFcn',@(~,~)analyze());
edIfss = uieditfield(gMP,'numeric','Value',60,'ValueChangedFcn',@(~,~)analyze());
uilabel(gMP,'Text','Vf [-]'); uilabel(gMP,'Text','l_e [mm]'); uilabel(gMP,'Text','plate: geometric l_e');
edVf = uieditfield(gMP,'numeric','Value',0.6,'ValueChangedFcn',@(~,~)analyze());
edLe = uieditfield(gMP,'numeric','Value',0.1,'ValueChangedFcn',@(~,~)analyze());
cbGeo = uicheckbox(gMP,'Text','','Value',false,'ValueChangedFcn',@(~,~)analyze());
lbZl = uilabel(gMP,'Text','process zone [mm]'); lbZl.Layout.Row = 5; lbZl.Layout.Column = 1;
lbEta = uilabel(gMP,'Text','BK exponent [-]'); lbEta.Layout.Row = 5; lbEta.Layout.Column = 2;
edZl = uieditfield(gMP,'numeric','Value',0,'ValueChangedFcn',@(~,~)analyze()); edZl.Layout.Row = 6; edZl.Layout.Column = 1;
edEta = uieditfield(gMP,'numeric','Value',1.45,'ValueChangedFcn',@(~,~)analyze()); edEta.Layout.Row = 6; edEta.Layout.Column = 2;
gNl = uigridlayout(g3,[1 2]); gNl.ColumnWidth = {'1x','fit'}; gNl.Padding = [0 0 0 0];
cbNlShear = uicheckbox(gNl,'Text','7) Nonlinear in-plane shear (Ramberg-Osgood, K and n of each material in the material table, 0 = linear): progressive damage and +-45 test in the report', ...
    'Value',false,'Tag','nlShear','WordWrap','on','ValueChangedFcn',@(~,~)analyze());   % roadmap E3, E8
uibutton(gNl,'Text','Fit shear law...','ButtonPushedFcn',@(~,~)fitShearGui(), ...
    'Tooltip','K, n of a material from a pasted shear curve (gamma tau) or a +-45 tension test (sx ex ey, ASTM D3518); two points give the law through both.');

% ---- bottom buttons + status
gB = uigridlayout(left,[1 3]); gB.Padding = [0 0 0 0]; gB.ColumnWidth = {90,'1x',100};
uibutton(gB,'Text','Analyze','FontWeight','bold','ButtonPushedFcn',@(~,~)analyze());
exs0 = exampleLibrary();
exItems = cell(1,numel(exs0)+1); exItems{1} = 'Load example...';
for ii = 1:numel(exs0), exItems{ii+1} = sprintf('%d  %s',ii,exs0{ii}.title); end
ddEx = uidropdown(gB,'Items',exItems,'ItemsData',0:numel(exs0),'ValueChangedFcn',@onExample);
uibutton(gB,'Text','Export report','ButtonPushedFcn',@(~,~)exportReport());
status = uilabel(left,'Text','Ready','WordWrap','on');

%% ------------------------------------------------------------ right column
tabs = uitabgroup(root); tabs.Layout.Row = 2; tabs.Layout.Column = 2;
tabs.SelectionChangedFcn = @(~,~)onTabChange();
tRes  = uitab(tabs,'Title','Results');
tVis  = uitab(tabs,'Title','Layup / Fibre directions');
tStr  = uitab(tabs,'Title','Ply strains & stresses');
tFail = uitab(tabs,'Title','Failure analysis');
tHyg  = uitab(tabs,'Title','Temperature & humidity effects');
tSti  = uitab(tabs,'Title','Stiffness vs. direction');
tPlt  = uitab(tabs,'Title','Plate & constraints');
tFE   = uitab(tabs,'Title','Free edge');                       % roadmap E6 (after the plate tab, so that tab stays in view)
tStd  = uitab(tabs,'Title','Studies');                         % roadmap F2 stage A
tLo   = uitab(tabs,'Title','Layup optimisation');              % roadmap F3

% Results
gr = uigridlayout(tRes,[1 1]); gr.Padding = [4 4 4 4];
txt = uitextarea(gr,'Editable','off','FontName','Courier New','FontSize',12);

% Visualisation
gv = uigridlayout(tVis,[3 2]);
gv.RowHeight = {'fit','1x','1x'}; gv.ColumnWidth = {'1.5x','1x'};
gc = uigridlayout(gv,[1 3]);
gc.Layout.Row = 1; gc.Layout.Column = [1 2];
gc.ColumnWidth = {'fit','1x','2x'}; gc.Padding = [0 0 0 0];
uilabel(gc,'Text','Highlight layer:');
ddSel = uidropdown(gc,'Items',{'All layers'},'ItemsData',0,'ValueChangedFcn',@(~,~)drawAll());
uilabel(gc,'Text','Colour = fibre angle. Tip: click a row in the layer table to highlight it.', ...
    'FontAngle','italic','WordWrap','on');
ax3 = uiaxes(gv); ax3.Layout.Row = [2 3]; ax3.Layout.Column = 1;
axS = uiaxes(gv); axS.Layout.Row = 2;      axS.Layout.Column = 2;
axT = uiaxes(gv); axT.Layout.Row = 3;      axT.Layout.Column = 2;

% Stresses
gs = uigridlayout(tStr,[2 2]); gs.RowHeight = {'1x','1x'};
tblS = uitable(gs); tblS.Layout.Row = 1; tblS.Layout.Column = [1 2];
tblS.ColumnName = {'Layer','theta [deg]','Surface','z [mm]','eps_x','eps_y','gam_xy', ...
    'sig_x [MPa]','sig_y [MPa]','tau_xy [MPa]','sig_1 [MPa]','sig_2 [MPa]','tau_12 [MPa]'};
axSG = uiaxes(gs); axSG.Layout.Row = 2; axSG.Layout.Column = 1;
axSM = uiaxes(gs); axSM.Layout.Row = 2; axSM.Layout.Column = 2;

% Failure
gf = uigridlayout(tFail,[5 2]); gf.RowHeight = {28,46,'0.7x','0.55x','1.2x'};
gEnvCtl = uigridlayout(gf,[1 2]); gEnvCtl.Layout.Row = 1; gEnvCtl.Layout.Column = [1 2];
gEnvCtl.ColumnWidth = {'fit','1x'}; gEnvCtl.Padding = [0 0 0 0];
uilabel(gEnvCtl,'Text','Envelope view (laminate loads of the input panel):');
ddEnv = uidropdown(gEnvCtl,'Items',{'All criteria (stacked strokes)','Selected criterion only', ...
    'Difference to the selected criterion [%]','All criteria, zoomed to the selected one'},'ItemsData',1:4,'ValueChangedFcn',@(~,~)drawFailEnvelope());
envNote = uilabel(gf,'Text','Criteria that agree give identical curves (they overlap).','FontAngle','italic','WordWrap','on', ...
    'VerticalAlignment','top'); envNote.Layout.Row = 2; envNote.Layout.Column = [1 2];
tblF = uitable(gf); tblF.Layout.Row = 3; tblF.Layout.Column = [1 2];
tblF.ColumnName = {'Layer','theta [deg]','FI MaxStress','SR MaxStress','FI MaxStrain', ...
    'SR MaxStrain','FI Tsai-Hill','SR Tsai-Hill','FI Tsai-Wu','SR Tsai-Wu','FI Hashin', ...
    'SR Hashin','FI Mechanism','SR Mechanism','FI Puck','SR Puck','Critical mode (selected criterion)','Status (selected)'};
tblMF = uitable(gf); tblMF.Layout.Row = 4; tblMF.Layout.Column = [1 2];
tblMF.ColumnName = {'Layer','theta [deg]','Fibre tension','Fibre kinking/compr.','Matrix tension', ...
    'Matrix compr.','In-plane shear','Fibre pull-out','Governing mechanism'};
axFB = uiaxes(gf); axFB.Layout.Row = 5; axFB.Layout.Column = 1;
axFE = uiaxes(gf); axFE.Layout.Row = 5; axFE.Layout.Column = 2;

% Hygrothermal
gh = uigridlayout(tHyg,[4 2]); gh.RowHeight = {28,40,'1x','1x'};
gHc = uigridlayout(gh,[1 2]); gHc.Layout.Row = 1; gHc.Layout.Column = [1 2];
gHc.ColumnWidth = {'fit','1x'}; gHc.Padding = [0 0 0 0];
uilabel(gHc,'Text','Bottom-left plot:');
ddHyg = uidropdown(gHc,'Items',{'Residual hygrothermal stress per ply','Failure mechanism indices vs temperature (applied load)', ...
    'Failure mechanism indices vs moisture (applied load)','Moisture profile through the thickness (diffusion)','Moisture uptake over time (diffusion)'},'ItemsData',1:5,'ValueChangedFcn',@(~,~)drawHygro3());
hyNote = uilabel(gh,'Text','Mechanism indices use the failure mechanisms set on the Failure settings tab; delamination is evaluated in the plate analysis only.', ...
    'FontAngle','italic','WordWrap','on','VerticalAlignment','top'); hyNote.Layout.Row = 2; hyNote.Layout.Column = [1 2];
axH1 = uiaxes(gh); axH1.Layout.Row = 3; axH1.Layout.Column = 1;
axH2 = uiaxes(gh); axH2.Layout.Row = 3; axH2.Layout.Column = 2;
axH3 = uiaxes(gh); axH3.Layout.Row = 4; axH3.Layout.Column = 1;
axH4 = uiaxes(gh); axH4.Layout.Row = 4; axH4.Layout.Column = 2;

% Free-edge interlaminar stresses (roadmap E6): quasi-3-D strip model under the applied Nx and the environment
gFE = uigridlayout(tFE,[3 1]); gFE.RowHeight = {'fit','1x',150};
gFEc = uigridlayout(gFE,[1 5]); gFEc.ColumnWidth = {'fit',70,'fit','1x','fit'}; gFEc.Padding = [0 0 0 0];
uilabel(gFEc,'Text','strip half width / laminate thickness');
edFB = uieditfield(gFEc,'numeric','Value',10,'Limits',[2 100],'Tag','feB');
uilabel(gFEc,'Text','interface');
ddFI = uidropdown(gFEc,'Items',{'(analyse first)'},'ItemsData',0,'Tag','feIf');
uibutton(gFEc,'Text','Compute free-edge stresses','ButtonPushedFcn',@(~,~)computeFreeEdge());
axFE2 = uiaxes(gFE); axFE2.Tag = 'feAx';
txFE = uitextarea(gFE,'Value',{'Uses the applied Nx (Loads & environment) and the environment; Ny, Nxy and moments are not included.'},'Editable','off','Tag','feTxt','FontName','Consolas');

% Parametric study and one-at-a-time sensitivity of the analysed laminate (roadmap F2 stage A)
gSt = uigridlayout(tStd,[4 1]); gSt.RowHeight = {'fit',178,'1x',170};   % row 2: Monte Carlo inputs and controls (six rows)
gStc = uigridlayout(gSt,[2 1]); gStc.RowHeight = {'fit','fit'}; gStc.Padding = [0 0 0 0];
gSt1 = uigridlayout(gStc,[1 5]); gSt1.ColumnWidth = {'fit','fit','fit','1x','fit'}; gSt1.Padding = [0 0 0 0];
ddStK = uidropdown(gSt1,'Items',{'Parameter sweep','Sensitivity (one at a time)','Monte Carlo','Monte Carlo (plate)','Reliability (FORM / SORM)', ...
    'Reliability (plate)','Basis values from test data','Basis values (batches, environments)','Design of experiments (2-level factorial)', ...
    'Design of experiments (3-level factorial)','Design of experiments (central composite)','Design of experiments (Box-Behnken)'},'Tag','stKind', ...
    'Tooltip',['Monte Carlo / Reliability (plate): the random inputs of the table through the last solved plate (a load row = one scale factor on all plate loads). ' ...
    'Design of experiments: the rows of the table are the factors, low / high = current value -/+ CoV (face-centred composite design).']);
ddStP = uidropdown(gSt1,'Items',{'Ply angle (group)','Ply thickness','Material property','Load component','Temperature','Moisture'},'Tag','stPar');
uilabel(gSt1,'Text','plies / material and property / component');
edStT = uieditfield(gSt1,'Value','1','Tag','stTarget','Tooltip',['Ply angle or thickness: ply numbers, e.g. 2 3 6 7 (angles keep their signs). ' ...
    'Material property: material row and property, e.g. 1 Xt (units as in the material table). Load component: 1 to 6 = Nx Ny Nxy Mx My Mxy. Not used for temperature and moisture.']);
uibutton(gSt1,'Text','Run study','ButtonPushedFcn',@(~,~)runStudy());
gSt2 = uigridlayout(gStc,[1 9]); gSt2.ColumnWidth = {'fit',60,60,50,'fit','fit','fit',50,'fit'}; gSt2.Padding = [0 0 0 0];
uilabel(gSt2,'Text','from / to / points');
edStF = uieditfield(gSt2,'numeric','Value',0,'Tag','stFrom'); edStTo = uieditfield(gSt2,'numeric','Value',90,'Tag','stTo');
edStN = uieditfield(gSt2,'numeric','Value',13,'Limits',[2 200],'RoundFractionalValues','on','Tag','stN');
uilabel(gSt2,'Text','result');
ddStO = uidropdown(gSt2,'Items',{'Ex [MPa]','Ey [MPa]','Gxy [MPa]','nuxy','first-ply failure (load factor)','ultimate (load factor)'}, ...
    'ItemsData',{'Ex','Ey','Gxy','nuxy','fpf','ult'},'Tag','stOut');
uilabel(gSt2,'Text','sensitivity step [%]');
edStD = uieditfield(gSt2,'numeric','Value',5,'Limits',[0.1 50],'Tag','stDelta');
uibutton(gSt2,'Text','Export study CSV...','ButtonPushedFcn',@(~,~)exportStudy());
gSt3 = uigridlayout(gSt,[1 3]); gSt3.ColumnWidth = {'1x','fit',230}; gSt3.Padding = [0 0 0 0];  % Monte Carlo inputs (stage B), test data (stage C)
tbRv = uitable(gSt3,'Tag','stRv','ColumnName',{'Monte Carlo: random input','target','distribution','CoV [%]'},'ColumnEditable',true, ...
    'ColumnFormat',{{'Material property','Load component','Ply thickness','Ply angle'},'char',{'normal','lognormal','weibull'},'numeric'}, ...
    'Data',{'Material property','1 Xt','weibull',8; 'Material property','1 Yt','weibull',10; 'Load component','1','lognormal',10}, ...
    'Tooltip','Mean = the current value. Target as for the sweep: material row and property (1 Xt), load component (1 = Nx), ply numbers. Independent unless correlations are given.');
gSt4 = uigridlayout(gSt3,[6 4]); gSt4.ColumnWidth = {'fit',70,'fit',50}; gSt4.RowHeight = {'fit','fit','fit','fit','fit','fit'}; gSt4.Padding = [0 0 0 0];
uilabel(gSt4,'Text','samples'); edMcN = uieditfield(gSt4,'numeric','Value',2000,'Limits',[10 1e6],'RoundFractionalValues','on','Tag','stMcN');
uilabel(gSt4,'Text','seed'); edSeed = uieditfield(gSt4,'numeric','Value',1,'Limits',[0 2^31],'RoundFractionalValues','on','Tag','stSeed');
cbUlt = uicheckbox(gSt4,'Text','ultimate too (slower)','Tag','stUlt'); cbUlt.Layout.Column = [1 4];
uibutton(gSt4,'Text','Add random input','ButtonPushedFcn',@(~,~)addRv());
bRvD = uibutton(gSt4,'Text','Delete random input','ButtonPushedFcn',@(~,~)deleteRv()); bRvD.Layout.Column = [3 4];
bBat = uibutton(gSt4,'Text','Batch run model files...','ButtonPushedFcn',@(~,~)batchRun(), ...
    'Tooltip','Analyse saved model files one after the other: one table row each (input hash, stiffness, largest failure index); this window keeps its inputs.');
bBat.Layout.Column = [1 4];
bSD = uibutton(gSt4,'Text','Random inputs from material SD','ButtonPushedFcn',@(~,~)rvFromSD(),'Tooltip','One random input per imported property with an SD (strengths Weibull, others normal), CoV = SD / mean.'); bSD.Layout.Column = [1 4];
uilabel(gSt4,'Text','correlations'); edCorr = uieditfield(gSt4,'text','Value','','Tag','stCorr','Placeholder','e.g. 1 2 0.7; 1 3 -0.3', ...
    'Tooltip','Correlated random inputs (roadmap F4 stage B): triples ''row row rho'' of the table above, separated by ;. Gaussian copula: rho is the correlation of the normal scores.');
edCorr.Layout.Column = [2 4];
gSt5 = uigridlayout(gSt3,[3 1]); gSt5.RowHeight = {'fit','1x','fit'}; gSt5.Padding = [0 0 0 0]; gSt5.RowSpacing = 2;
uilabel(gSt5,'Text','Test data for basis values (one sample):');
edDat = uitextarea(gSt5,'Value',{''},'Tag','stData','Tooltip',['Paste the test values (spaces, commas or new lines). CMH-17 single-sample procedure: batches are not considered. ' ...
    'For "Basis values (batches, environments)": one line per specimen, environment batch value (CMH-17 pooling across environments).']);
cbMod = uicheckbox(gSt5,'Text','also modified CV (CMH-17 8.4.4)','Tag','stModCV');
axSt = uiaxes(gSt); axSt.Tag = 'stAx';
tbSt = uitable(gSt,'Tag','stTab');

% Layup optimisation (roadmap F3): exact branch and bound over symmetric stacks of 0_2, +-45, 90_2; plate a x b and the in-plane loads of this window
gLo = uigridlayout(tLo,[5 1]); gLo.RowHeight = {'fit','fit','1x',170,'fit'};
gLo1 = uigridlayout(gLo,[1 10]); gLo1.ColumnWidth = {260,'fit',60,'fit',40,'fit',55,'fit',45,'fit'}; gLo1.Padding = [0 0 0 0];
ddLoO = uidropdown(gLo1,'Items',{'Maximum buckling load','Maximum first-ply failure load','Maximum of the smaller (buckling, failure)','Fewest plies (both >= 1)', ...
    'Stiffest (minimum strain energy, no failure, no buckling)'},'ItemsData',{'buckling','failure','both','minplies','stiffness'},'Value','both','Tag','loObj');
uilabel(gLo1,'Text','plies (min max)'); edLoN = uieditfield(gLo1,'Value','16','Tag','loPlies','Tooltip','Total plies, a multiple of 4; for the fewest plies: the range, e.g. 16 64.');
uilabel(gLo1,'Text','material row'); edLoM = uieditfield(gLo1,'numeric','Value',1,'Limits',[1 Inf],'RoundFractionalValues','on','Tag','loMat');
uilabel(gLo1,'Text','ply t [mm]'); edLoT = uieditfield(gLo1,'numeric','Value',0.125,'Limits',[1e-3 10],'Tag','loT');
uilabel(gLo1,'Text','safety factor'); edLoSF = uieditfield(gLo1,'numeric','Value',1,'Limits',[0.1 10],'Tag','loSF');
uibutton(gLo1,'Text','Run optimisation','ButtonPushedFcn',@(~,~)runLayupOpt());
gLo2 = uigridlayout(gLo,[1 11]); gLo2.ColumnWidth = {'fit',70,'fit',35,'fit','fit','fit','fit',35,'fit',35}; gLo2.Padding = [0 0 0 0];
uilabel(gLo2,'Text','angles'); edLoA = uieditfield(gLo2,'Value','0 45 90','Tag','loAng','Tooltip','Allowed angles: 0 and 90 as 2-ply stacks, any other theta as a +-theta pair (balanced).');
uilabel(gLo2,'Text','max contiguous (0 = off)'); edLoC = uieditfield(gLo2,'numeric','Value',4,'Limits',[0 100],'RoundFractionalValues','on','Tag','loContig');
cbLo10 = uicheckbox(gLo2,'Text','10 % rule','Tag','loMin10','Tooltip','At least 10 % of the plies in each of 0, +45, -45, 90 (CMH-17-3H B-5, NASA guideline 4).');
cbLoOut = uicheckbox(gLo2,'Text','+-45 outside','Tag','loOuter','Tooltip','A +-45 pair at each surface (CMH-17-3H B-12, NASA guideline 7).');
cbLo09 = uicheckbox(gLo2,'Text','no 0/90 contact','Tag','lo090');
uilabel(gLo2,'Text','max share [%] (0 = off)'); edLoS = uieditfield(gLo2,'numeric','Value',0,'Limits',[0 100],'Tag','loShare','Tooltip','Most plies in one direction: 60 % (NASA guideline 17), 40 % where fastened (CMH-17-3H B-8).');
uilabel(gLo2,'Text','half-waves'); edLoMN = uieditfield(gLo2,'numeric','Value',10,'Limits',[1 30],'RoundFractionalValues','on','Tag','loMN');
axLo = uiaxes(gLo); axLo.Tag = 'loAx';
tbLo = uitable(gLo,'Tag','loTab','ColumnName',{'#','layup (bottom to top)','objective','buckling factor','failure factor','governs','stiffness index', ...
    'max stress','max strain','Tsai-Hill','Tsai-Wu','Hashin','critical ply (mode)','ply t for factor 1 [mm]'});
gLo3 = uigridlayout(gLo,[1 3]); gLo3.ColumnWidth = {'fit','fit','1x'}; gLo3.Padding = [0 0 0 0];
uibutton(gLo3,'Text','Use this layup','ButtonPushedFcn',@(~,~)useLayup(),'Tooltip','Writes the selected (or first) design into the layer table and analyses it.');
uibutton(gLo3,'Text','Export optimisation CSV...','ButtonPushedFcn',@(~,~)exportLayup());

% Directional stiffness
gt = uigridlayout(tSti,[2 2]); gt.RowHeight = {'1.1x','1x'}; gt.ColumnWidth = {'1x','0.8x'};
axE = uiaxes(gt); axE.Layout.Row = 1; axE.Layout.Column = [1 2];
axP = uiaxes(gt); axP.Layout.Row = 2; axP.Layout.Column = 1;
tblK = uitable(gt); tblK.Layout.Row = 2; tblK.Layout.Column = 2;
tblK.ColumnName = {'Effective constant','Value'}; tblK.ColumnWidth = {'1x',90}; tblK.RowName = {};

%% ------------------------------------------------------------ plate & constraints tab
% LAYOUT   left: model definition in sub-tabs (Geometry & mesh | Supports | Loads | Analysis) with a fixed SOLVE bar;
%          right: results (display toolbar, 2D map with its click tools, path row, 3D view with its own toolbar, report).
% EXTENDING  a new capability gets its own section here (a sub-tab, or a block inside one) and one reader function
%          (readGeometry / readSupports / readLoads / readAnalysis, further down) that returns the plate-input fields it
%          owns; buildPlateInput merges the readers, so nothing else has to change. Keep labels short and never use
%          WordWrap labels in rows with 'fit' height (they inflate the row in a narrow window).
ctypes = {'Simply supported (hard)','Pinned / soft SS (w only)','Clamped','Fixed (all DOF)', ...
    'Symmetry plane','Roller (in-plane normal)','In-plane fixed (u,v)','Free (no constraint)', ...
    'Custom (use DOF flags)'};
cregions = {'Left edge (x=0)','Right edge (x=a)','Bottom edge (y=0)','Top edge (y=b)','Segment / point'};
presetNames = {'All edges simply supported (SSSS)','All edges clamped (CCCC)', ...
    'Cantilever: left edge fixed','Left & right edges simply supported', ...
    'Left clamped, right simply supported','Four corner point supports'};

gp = uigridlayout(tPlt,[1 2]); gp.ColumnWidth = {'0.44x','0.56x'}; gp.Padding = [4 4 4 4];

% ---- left column: model definition (sub-tabs) + fixed solve bar
gPlM = uigridlayout(gp,[2 1]); gPlM.RowHeight = {'1x',68}; gPlM.Padding = [0 0 0 0]; gPlM.RowSpacing = 4;
plTabs = uitabgroup(gPlM);
tGeoP = uitab(plTabs,'Title','Geometry & mesh'); tSupP = uitab(plTabs,'Title','Supports');
tLodP = uitab(plTabs,'Title','Loads');           tAnaP = uitab(plTabs,'Title','Analysis');
gFoot = uigridlayout(gPlM,[2 1]); gFoot.Padding = [0 0 0 0]; gFoot.RowHeight = {30,'1x'}; gFoot.RowSpacing = 2;
uibutton(gFoot,'Text','SOLVE PLATE','FontWeight','bold','ButtonPushedFcn',@(~,~)solvePlate());
plStatus = uilabel(gFoot,'Text','Define supports and loads, then solve.','WordWrap','on');

% ---- sub-tab 1: geometry & mesh (size, mesh, grading, cutouts)
gG = uigridlayout(tGeoP,[12 1]); gG.RowHeight = {'fit','fit',36,'fit',120,'fit','fit','fit','fit','fit','fit','fit'};
gG.Padding = [4 4 4 4]; gG.RowSpacing = 4; gG.Scrollable = 'on';
uilabel(gG,'Text','Plate and mesh (uses the current laminate and environment)','FontWeight','bold');
gGeo = uigridlayout(gG,[5 4]); gGeo.Padding = [0 0 0 0]; gGeo.RowHeight = {'fit','fit','fit','fit','fit'};
gGeo.ColumnWidth = {'fit','1x','fit','1x'};
gradeItems = {'uniform','fine at start','fine at end','fine at both ends','fine in the middle'};
gradeData = {'uniform','start','end','ends','centre'};
uilabel(gGeo,'Text','a (x) [mm]');
edA  = uieditfield(gGeo,'numeric','Value',300,'Limits',[1 Inf],'Tag','plateA','ValueChangedFcn',@(~,~)onGeoChange());
uilabel(gGeo,'Text','b (y) [mm]');
edB  = uieditfield(gGeo,'numeric','Value',200,'Limits',[1 Inf],'Tag','plateB','ValueChangedFcn',@(~,~)onGeoChange());
uilabel(gGeo,'Text','elements nx');
edNx = uieditfield(gGeo,'numeric','Value',24,'Limits',[2 100],'RoundFractionalValues','on', ...
    'ValueChangedFcn',@(~,~)onGeoChange());
uilabel(gGeo,'Text','elements ny');
edNy = uieditfield(gGeo,'numeric','Value',16,'Limits',[2 100],'RoundFractionalValues','on', ...
    'ValueChangedFcn',@(~,~)onGeoChange());
uilabel(gGeo,'Text','grading in x');
ddGx = uidropdown(gGeo,'Items',gradeItems,'ItemsData',gradeData,'Value','uniform','ValueChangedFcn',@(~,~)onGeoChange());
uilabel(gGeo,'Text','grading in y');
ddGy = uidropdown(gGeo,'Items',gradeItems,'ItemsData',gradeData,'Value','uniform','ValueChangedFcn',@(~,~)onGeoChange());
uilabel(gGeo,'Text','size ratio');
edGr = uieditfield(gGeo,'numeric','Value',3,'Limits',[1 50],'ValueChangedFcn',@(~,~)onGeoChange());
uilabel(gGeo,'Text','mesh');
ddMesh = uidropdown(gGeo,'Items',{'manual','auto: scenario','auto: error target'},'ItemsData',{'manual','scenario','error'}, ...
    'Value','manual','Tag','meshMode','ValueChangedFcn',@(~,~)invalidatePlate());
uilabel(gGeo,'Text','target error [%]');
edTarget = uieditfield(gGeo,'numeric','Value',5,'Limits',[0.5 50],'Tag','meshTarget','ValueChangedFcn',@(~,~)invalidatePlate());
lblMesh = uilabel(gG,'Text','','FontAngle','italic','WordWrap','on','VerticalAlignment','top');
uilabel(gG,'Text','Cutouts (elements whose centre lies inside are removed)','FontWeight','bold');
cutShapes = [{'Rectangle','Circle','V-notch','V-notch left','V-notch right','V-notch bottom','V-notch top'} compose('V-notch on outline edge %d',1:8)];   % 'V-notch' = opens to the nearest edge; outline edge k: free outline, any slope (X60)
tblCut = uitable(gG,'Data',cell(0,6),'ColumnName',{'On','Shape','x1 | xc | root x','y1 | yc | root y','x2 | radius | angle [deg]','y2 | root rad.'}, ...
    'ColumnEditable',true(1,6),'ColumnFormat',{'logical',cutShapes,'numeric','numeric','numeric','numeric'}, ...
    'ColumnWidth',{28,108,62,62,72,62},'CellEditCallback',@onEditCut,'CellSelectionCallback',@(~,ev)setSel('selCut',ev));
gCut = uigridlayout(gG,[2 2]); gCut.Padding = [0 0 0 0]; gCut.RowHeight = {'fit','fit'};
uibutton(gCut,'Text','Add rectangular cutout','ButtonPushedFcn',@(~,~)addCutout(1));
uibutton(gCut,'Text','Add circular hole','ButtonPushedFcn',@(~,~)addCutout(2));
uibutton(gCut,'Text','Delete selected cutout','ButtonPushedFcn',@(~,~)delRows(tblCut,'selCut','a cutout row',@invalidatePlate));
ddCutPre = uidropdown(gCut,'Items',{'Cutout presets...','L-shaped plate','Plate with central opening', ...
    'Plate with central circular hole','Notch at the left edge','V-notch at the left edge'},'ItemsData',0:5,'ValueChangedFcn',@(~,~)cutPreset());
uilabel(gG,'Text','Mapped mesh around a circular hole or V-notch','FontWeight','bold');
gMap = uigridlayout(gG,[6 4]); gMap.Padding = [0 0 0 0]; gMap.RowHeight = {'fit','fit','fit','fit','fit','fit'}; gMap.ColumnWidth = {'fit','1x','fit','1x'};
cbMap = uicheckbox(gMap,'Text','Exact mesh (one hole or one V-notch, no other cutout)','Value',false, ...
    'Tooltip','Quadrilateral mesh that follows the circle or the notch exactly. A V-notch needs a root radius > 0. V-notch: the first two numbers below mean elements per flank and around the root. Results are plotted, probed and checked like the standard mesh. Natural frequencies and buckling run on this mesh too. Not available yet: edge line loads, in-plane patch loads.', ...
    'ValueChangedFcn',@(~,~)onGeoChange());
cbMap.Layout.Column = [1 4];
uilabel(gMap,'Text','element order'); ddOrder = uidropdown(gMap,'Items',{'4-node (MITC4)','9-node (MITC9)'},'ItemsData',[4 9],'Value',4, ...
    'Tooltip','Element of the exact hole / notch mesh and the four-sided plate: 9-node MITC9 (roadmap B5) is more accurate per node, also with large deflection (roadmap X50)','ValueChangedFcn',@(~,~)onGeoChange());
uilabel(gMap,'Text','elements per x-side');
edMn1 = uieditfield(gMap,'numeric','Value',24,'Limits',[4 200],'RoundFractionalValues','on','ValueChangedFcn',@(~,~)onGeoChange());
uilabel(gMap,'Text','elements per y-side');
edMn2 = uieditfield(gMap,'numeric','Value',16,'Limits',[4 200],'RoundFractionalValues','on','ValueChangedFcn',@(~,~)onGeoChange());
uilabel(gMap,'Text','radial layers');
edMnr = uieditfield(gMap,'numeric','Value',12,'Limits',[2 100],'RoundFractionalValues','on','ValueChangedFcn',@(~,~)onGeoChange());
uilabel(gMap,'Text','radial grading');
edMgr = uieditfield(gMap,'numeric','Value',1.5,'Limits',[0 10],'Tooltip','0 = uniform radial layers, larger values make the layers at the hole thinner','ValueChangedFcn',@(~,~)onGeoChange());
uilabel(gMap,'Text','notched strength: s0 [MPa]');
edNs0 = uieditfield(gMap,'numeric','Value',0,'Limits',[0 Inf],'Tooltip','Unnotched laminate strength along x. 0 = no notched strength estimate. For a circular hole under tension along x (Whitney-Nuismer).','ValueChangedFcn',@(~,~)invalidatePlate());
uilabel(gMap,'Text','d0 [mm]');
edNd0 = uieditfield(gMap,'numeric','Value',1,'Limits',[1e-3 Inf],'Tooltip','Point-stress characteristic distance: fit it to a test, it is not a material constant.','ValueChangedFcn',@(~,~)invalidatePlate());
uilabel(gMap,'Text','a0 [mm]');
edNa0 = uieditfield(gMap,'numeric','Value',4,'Limits',[1e-3 Inf],'Tooltip','Average-stress characteristic distance: fit it to a test, it is not a material constant.','ValueChangedFcn',@(~,~)invalidatePlate());
uilabel(gG,'Text','Quadrilateral outline (parallelogram, trapezoid, any four straight edges)','FontWeight','bold');
gQd = uigridlayout(gG,[4 4]); gQd.Padding = [0 0 0 0]; gQd.RowHeight = {'fit','fit','fit','fit'}; gQd.ColumnWidth = {'fit','1x','fit','1x'};
cbQuad = uicheckbox(gQd,'Text','Four-sided plate: corner 1 = (0,0); corners counter-clockwise (uses nx, ny above, uniform)','Value',false, ...
    'Tooltip','Structured quadrilateral mesh of the outline. Inclined edges: the support flags of that row refer to the edge frame [u_t u_n w b_t b_n] (t along the edge, n normal). Not available yet: cutouts, edge line loads, in-plane patch loads, large deflection with inclined supports. Natural frequencies and buckling run on this mesh too.', ...
    'ValueChangedFcn',@(~,~)onGeoChange());
cbQuad.Layout.Column = [1 4];
uilabel(gQd,'Text','corner 2 x [mm]'); edQ2x = uieditfield(gQd,'numeric','Value',300,'Limits',[0 Inf],'ValueChangedFcn',@(~,~)onGeoChange());
uilabel(gQd,'Text','corner 2 y [mm]'); edQ2y = uieditfield(gQd,'numeric','Value',0,'Limits',[0 Inf],'ValueChangedFcn',@(~,~)onGeoChange());
uilabel(gQd,'Text','corner 3 x [mm]'); edQ3x = uieditfield(gQd,'numeric','Value',360,'Limits',[0 Inf],'ValueChangedFcn',@(~,~)onGeoChange());
uilabel(gQd,'Text','corner 3 y [mm]'); edQ3y = uieditfield(gQd,'numeric','Value',200,'Limits',[0 Inf],'ValueChangedFcn',@(~,~)onGeoChange());
uilabel(gQd,'Text','corner 4 x [mm]'); edQ4x = uieditfield(gQd,'numeric','Value',60,'Limits',[0 Inf],'ValueChangedFcn',@(~,~)onGeoChange());
uilabel(gQd,'Text','corner 4 y [mm]'); edQ4y = uieditfield(gQd,'numeric','Value',200,'Limits',[0 Inf],'ValueChangedFcn',@(~,~)onGeoChange());
uilabel(gG,'Text','Free outline (any polygon, holes from the cutout table; triangle mesh)','FontWeight','bold');
gFo = uigridlayout(gG,[3 4]); gFo.Padding = [0 0 0 0]; gFo.RowHeight = {'fit','fit',110}; gFo.ColumnWidth = {'fit','1x','fit','1x'};
cbTri = uicheckbox(gFo,'Text','Free outline: vertices below (straight edges); circles and rectangles of the cutout table become holes','Value',false, ...
    'Tooltip','Triangle mesh of the polygon (roadmap X51). Supports: the edge rows act on the lines x = 0, x = a, y = 0, y = b of the bounding box, a Segment / point row on any segment (an inclined segment uses the edge frame). V-notches of the cutout table are cut into the outline edge they open on. Vertices can also be added by clicking (click mode on the plate view). Not available yet: large deflection.', ...
    'ValueChangedFcn',@(~,~)onTriToggle());
cbTri.Layout.Column = [1 4];
uilabel(gFo,'Text','element size h [mm]'); edTriH = uieditfield(gFo,'numeric','Value',12,'Limits',[0.01 Inf],'Tooltip','Target edge length of the triangles; long outline edges are split at h, circles get vertices spaced at most h','ValueChangedFcn',@(~,~)onGeoChange());
uilabel(gFo,'Text','element'); ddTri = uidropdown(gFo,'Items',{'MITC3+ (bubble, recommended)','MITC3'},'ItemsData',[1 0],'Value',1, ...
    'Tooltip','MITC3+ (Lee, Lee and Bathe 2014) is far more accurate on thin plates; MITC3 is stiff on coarse meshes','ValueChangedFcn',@(~,~)onGeoChange());
tblOut = uitable(gFo,'Data',{0 0; 300 0; 300 120; 180 200; 0 200},'ColumnName',{'x [mm]','y [mm]'},'ColumnEditable',[true true], ...
    'Tooltip','Outline vertices in order (first vertex not repeated); add or delete rows with the buttons','CellEditCallback',@(~,~)onGeoChange());
tblOut.Layout.Column = [1 2];
gFoB = uigridlayout(gFo,[3 1]); gFoB.Padding = [0 0 0 0]; gFoB.RowHeight = {'fit','fit','fit'}; gFoB.Layout.Column = [3 4];
uibutton(gFoB,'Text','Add vertex','ButtonPushedFcn',@(~,~)triVertex(1));
uibutton(gFoB,'Text','Delete last vertex','ButtonPushedFcn',@(~,~)triVertex(-1));
uibutton(gFoB,'Text','New outline','Tooltip','Empty the vertex table and click the vertices on the plate view in order (roadmap X60)','ButtonPushedFcn',@(~,~)triNewOutline());

% ---- sub-tab 2: supports (presets, constraint table, buttons)
gS = uigridlayout(tSupP,[5 1]); gS.RowHeight = {'fit','fit','fit','1x','fit'}; gS.Padding = [4 4 4 4]; gS.RowSpacing = 4;
uilabel(gS,'Text','Presets','FontWeight','bold');
gPre = uigridlayout(gS,[1 3]); gPre.Padding = [0 0 0 0]; gPre.ColumnWidth = {'1x','fit','fit'};
ddPre = uidropdown(gPre,'Items',presetNames,'ItemsData',1:numel(presetNames));
uibutton(gPre,'Text','Apply','ButtonPushedFcn',@(~,~)applyPreset(ddPre.Value));
uibutton(gPre,'Text','Clear all','ButtonPushedFcn',@(~,~)clearC());
uilabel(gS,'Text','Constraints (table, buttons, or click on the map)','FontWeight','bold');
tblC = uitable(gS,'Data',cell(0,12), ...
    'ColumnName',{'On','Type','Region','x1 [mm]','y1 [mm]','x2 [mm]','y2 [mm]','u: x-disp','v: y-disp','w: z-disp','bx: rot-y','by: rot-x'}, ...
    'ColumnEditable',true(1,12), ...
    'ColumnFormat',{'logical',ctypes,cregions,'numeric','numeric','numeric','numeric', ...
        'logical','logical','logical','logical','logical'}, ...
    'ColumnWidth',{32,170,125,55,55,55,55,62,62,62,62,62}, ...
    'CellEditCallback',@onEditC,'CellSelectionCallback',@onSelC);
gCb = uigridlayout(gS,[2 3]); gCb.Padding = [0 0 0 0]; gCb.RowHeight = {'fit','fit'};
uibutton(gCb,'Text','Add edge','ButtonPushedFcn',@(~,~)addEdgeC());
uibutton(gCb,'Text','Add point','ButtonPushedFcn',@(~,~)addPointC());
uibutton(gCb,'Text','Duplicate','ButtonPushedFcn',@(~,~)dupC());
uibutton(gCb,'Text','Delete selected','ButtonPushedFcn',@(~,~)delRows(tblC,'selC','constraint row(s)',@invalidatePlate));
uibutton(gCb,'Text','Guide ?','ButtonPushedFcn',@(~,~)showGuide());

% ---- sub-tab 3: loads
gLd = uigridlayout(tLodP,[8 1]); gLd.RowHeight = {'fit','fit','fit',110,'fit','fit',130,'fit'};
gLd.Padding = [4 4 4 4]; gLd.RowSpacing = 4; gLd.Scrollable = 'on';
uilabel(gLd,'Text','Plate loads: pressure and thermal (not the laminate loads)','FontWeight','bold');
gPr = uigridlayout(gLd,[1 5]); gPr.Padding = [0 0 0 0]; gPr.ColumnWidth = {'fit','1x','fit','fit',60};
uilabel(gPr,'Text','Pressure [MPa] (+z):');
edP = uieditfield(gPr,'numeric','Value',0.001,'ValueChangedFcn',@(~,~)invalidatePlate());
cbPHT = uicheckbox(gPr,'Text','add hygrothermal load','Value',false,'ValueChangedFcn',@(~,~)invalidatePlate());
uilabel(gPr,'Text','contact width [mm]:','Tooltip','Sandwich only: width over which a point load is applied, for indentation and core crushing. 0 = not checked.');
edCW = uieditfield(gPr,'numeric','Value',0,'Limits',[0 Inf],'Tooltip','CONTACT width of a point load on a sandwich: indentation and core crushing. 0 = not checked.','ValueChangedFcn',@(~,~)invalidatePlate());
uilabel(gLd,'Text','Point loads','FontWeight','bold');
tblP = uitable(gLd,'Data',cell(0,7),'ColumnName',{'x [mm]','y [mm]','Fx [N]','Fy [N]','Fz [N]','Mbx [N.mm]','Mby [N.mm]'}, ...
    'ColumnEditable',true(1,7),'ColumnFormat',repmat({'numeric'},1,7), ...
    'CellEditCallback',@(~,~)invalidatePlate(),'CellSelectionCallback',@(~,ev)setSel('selP',ev));
gPb = uigridlayout(gLd,[1 2]); gPb.Padding = [0 0 0 0];
uibutton(gPb,'Text','Add point load','ButtonPushedFcn',@(~,~)addPointLoad());
uibutton(gPb,'Text','Delete selected load','ButtonPushedFcn',@(~,~)delRows(tblP,'selP','a load row',@invalidatePlate));
uilabel(gLd,'Text','Patch and edge line loads','FontWeight','bold');
qtypes = {'Pressure patch (qz [MPa])','In-plane patch (qx,qy [MPa])','Edge line load (q [N/mm])'};
tblQ = uitable(gLd,'Data',cell(0,10),'ColumnName',{'On','Type','Edge','x1 | s1','y1','x2 | s2','y2','qx','qy','qz'}, ...
    'ColumnEditable',true(1,10), ...
    'ColumnFormat',{'logical',qtypes,{'Left','Right','Bottom','Top'},'numeric','numeric','numeric','numeric', ...
        'numeric','numeric','numeric'}, ...
    'ColumnWidth',{32,190,65,55,55,55,55,55,55,55}, ...
    'CellEditCallback',@(~,~)invalidatePlate(),'CellSelectionCallback',@(~,ev)setSel('selQ',ev));
gQb = uigridlayout(gLd,[1 3]); gQb.Padding = [0 0 0 0];
uibutton(gQb,'Text','Add patch load','ButtonPushedFcn',@(~,~)addPatchLoad());
uibutton(gQb,'Text','Add edge line load','ButtonPushedFcn',@(~,~)addEdgeLoad());
uibutton(gQb,'Text','Delete selected','ButtonPushedFcn',@(~,~)delRows(tblQ,'selQ','a distributed-load row',@invalidatePlate));

% ---- sub-tab 4: analysis (static, eigen, solver options)
gA = uigridlayout(tAnaP,[16 1]); gA.RowHeight = [repmat({'fit'},1,14) {160 '1x'}];
gA.Padding = [4 4 4 4]; gA.RowSpacing = 4;
uilabel(gA,'Text','Static analysis','FontWeight','bold');
uibutton(gA,'Text','Solve static: pressure and loads, with failure check','ButtonPushedFcn',@(~,~)solvePlate());
uilabel(gA,'Text','Eigen-analysis (supports; buckling uses the loads as reference)','FontWeight','bold');
gEig = uigridlayout(gA,[2 2]); gEig.Padding = [0 0 0 0]; gEig.RowHeight = {'fit','fit'};
uilabel(gEig,'Text','modes:');
edNm = uieditfield(gEig,'numeric','Value',6,'Limits',[1 20],'RoundFractionalValues','on');
uibutton(gEig,'Text','Natural frequencies','ButtonPushedFcn',@(~,~)runModal());
uibutton(gEig,'Text','Buckling load factor','ButtonPushedFcn',@(~,~)runBuckling());
uilabel(gA,'Text','Mesh convergence (static)','FontWeight','bold');
uibutton(gA,'Text','Convergence study: current mesh x1, x2, x4 (Richardson)','Tooltip', ...
    'Solves the model on the current mesh and on meshes with every element split in 2 x 2 and 4 x 4, and estimates the remaining discretisation error of deflection, strain energy and failure index. The finest mesh is limited to 40000 elements.', ...
    'ButtonPushedFcn',@(~,~)runConvergence());
uilabel(gA,'Text','Solver options','FontWeight','bold');
cbStab = uicheckbox(gA,'Text','stabilise in-plane','Value',true,'ValueChangedFcn',@(~,~)invalidatePlate());
gSh = uigridlayout(gA,[1 2]); gSh.Padding = [0 0 0 0]; gSh.ColumnWidth = {'fit','1x'}; uilabel(gSh,'Text','transverse shear:');
ddShear = uidropdown(gSh,'Items',{'5/6 (sandwich cores: equilibrium)','equilibrium (cylindrical bending)','ABAQUS rule (Theory Guide 3.6.8)'},'ItemsData',{'k','equilibrium','abaqus'},'Value','k', ...
    'Tooltip','Transverse shear stiffness of the section. 5/6: homogeneous factor. Equilibrium: shear stress of cylindrical bending. ABAQUS rule: bending about one axis with the other section forces zero (softer for angle plies; Hu''s ABAQUS buckling loads follow it, roadmap X85). For thick laminates (side / h below about 20; 3-D check, roadmap X89): ABAQUS rule for pure +-theta laminates, equilibrium otherwise; 5/6 is too stiff (deflection up to 13 % low at side / h = 10).','ValueChangedFcn',@(~,~)invalidatePlate());
gTh = uigridlayout(gA,[1 2]); gTh.Padding = [0 0 0 0]; gTh.ColumnWidth = {'fit','1x'};
uilabel(gTh,'Text','plate theory:');
ddTheory = uidropdown(gTh,'Items',{'first-order shear (FSDT)','refined zigzag (RZT, thick sandwich and laminates)'},'ItemsData',{'fsdt','rzt'}, ...
    'Value','fsdt','Tag','plateTheory','ValueChangedFcn',@(~,~)invalidatePlate());   % roadmap D5
cbNL = uicheckbox(gA,'Text','large deflection (geometric nonlinearity, von Karman)','Value',false,'ValueChangedFcn',@(~,~)invalidatePlate());
gNL = uigridlayout(gA,[1 4]); gNL.Padding = [22 0 0 0]; gNL.ColumnWidth = {'fit','1x','fit','1x'};
uilabel(gNL,'Text','load steps:');
edNLsteps = uieditfield(gNL,'numeric','Value',10,'Limits',[1 200],'RoundFractionalValues','on','ValueChangedFcn',@(~,~)invalidatePlate());
uilabel(gNL,'Text','imperfection w0 [mm]:');
edNLimp = uieditfield(gNL,'numeric','Value',0,'Limits',[0 Inf],'Tag','nlImp','ValueChangedFcn',@(~,~)invalidatePlate());   % roadmap X79
cbGreen = uicheckbox(gA,'Text','finite membrane strain (Green-Lagrange; for membrane strains above about 2 %)','Value',false,'Tag','nlGreen', ...
    'Tooltip','Adds the in-plane quadratic terms 1/2 (u,x^2 + v,x^2) etc. to the von Karman strain (roadmap X86). Needed when the large-deflection result warns about the small-strain range. Validated before buckling (Hu 1995 Fig. 5 within 0.3 %); after buckling at large strain the curve may reach a load maximum, which the load-controlled solve cannot pass: it then stops with a convergence message (roadmap X90).','ValueChangedFcn',@(~,~)invalidatePlate());
uilabel(gA,'Text','Transient response (time history, linear; Newmark average acceleration)','FontWeight','bold');   % roadmap E7
gTr = uigridlayout(gA,[2 6]); gTr.Padding = [0 0 0 0]; gTr.ColumnWidth = {'fit','1x','fit','1x','fit','1x'};
uilabel(gTr,'Text','load history');
ddTrH = uidropdown(gTr,'Items',{'step','rectangular pulse','ramp','half-sine pulse','sine','triangular pulse'},'ItemsData',{'step','pulse','ramp','halfsine','sine','triangle'},'Value','step','Tag','trHist');
uilabel(gTr,'Text','duration / period [s]');
edTrTd = uieditfield(gTr,'numeric','Value',0.01,'Limits',[0 Inf],'Tag','trTd');
uilabel(gTr,'Text','end time [s] (0 = auto)');
edTrT = uieditfield(gTr,'numeric','Value',0,'Limits',[0 Inf],'Tag','trT');
uilabel(gTr,'Text','time step [s] (0 = T1/40)');
edTrDt = uieditfield(gTr,'numeric','Value',0,'Limits',[0 Inf],'Tag','trDt');
uilabel(gTr,'Text','damping ratio [%]');
edTrZ = uieditfield(gTr,'numeric','Value',0,'Limits',[0 50],'Tag','trZeta');
uilabel(gTr,'Text','');
uibutton(gTr,'Text','Transient response','ButtonPushedFcn',@(~,~)runTransient());
axTr = uiaxes(gA); axTr.Tag = 'trAx'; title(axTr,'w(t) at the plate centre'); xlabel(axTr,'time [s]'); ylabel(axTr,'w [mm]');

% ---- right column: results
gpr = uigridlayout(gp,[10 1]); gpr.RowHeight = {'fit','fit','fit','1.2x','fit','fit','fit','fit','1.1x','0.55x'};
gpr.Padding = [0 0 0 0]; gpr.RowSpacing = 4;
gFld = uigridlayout(gpr,[1 5]); gFld.Padding = [0 0 0 0]; gFld.ColumnWidth = {'fit','2x','fit','1.3x','1x'};
uilabel(gFld,'Text','Show:');
ddField = uidropdown(gFld,'Items',{'w (deflection) [mm]','u [mm]','v [mm]','beta_x [rad]','beta_y [rad]', ...
    'Nx [N/mm]','Ny [N/mm]','Nxy [N/mm]','Mx [N.mm/mm]','My [N.mm/mm]','Mxy [N.mm/mm]', ...
    'sigma_1 (fibre) [MPa]','sigma_2 (transverse) [MPa]','tau_12 [MPa]', ...
    'sigma_x [MPa]','sigma_y [MPa]','tau_xy [MPa]', ...
    'Failure index of selected ply','Failure index - max over all plies','Critical ply number', ...
    'Strength ratio SR (min, cap 10)','Eigen mode shape (normalised)', ...
    'Delamination index (max over interfaces)','tau_xz at critical interface [MPa]', ...
    'tau_yz at critical interface [MPa]','sigma_z (peel) at critical interface [MPa]', ...
    'Governing mechanism no. (1-7, mechanism criterion)', ...
    'Energy release rate G at critical interface [J/m2]','Mode mixity GII/G at critical interface [-]','Shear secant ratio G12s/G12 (option 7) [-]'}, ...
    'ItemsData',1:30,'ValueChangedFcn',@(~,~)refreshPlateAll());
uilabel(gFld,'Text','Ply:');
ddPly = uidropdown(gFld,'Items',{'Critical ply (per element)'},'ItemsData',0,'ValueChangedFcn',@(~,~)refreshPlateAll());
ddSurf = uidropdown(gFld,'Items',{'Bottom surface','Top surface'},'ItemsData',[1 2],'ValueChangedFcn',@(~,~)refreshPlateAll());
gFld2 = uigridlayout(gpr,[1 3]); gFld2.Padding = [0 0 0 0]; gFld2.ColumnWidth = {'1.5x','fit','1.5x'};
ddCS = uidropdown(gFld2,'Items',{'Colours: consistent','Colours: full range','Colours: symmetric about 0'}, ...
    'ItemsData',1:3,'ValueChangedFcn',@(~,~)refreshPlateAll());
uilabel(gFld2,'Text','Eigen mode:');
ddEig = uidropdown(gFld2,'Items',{'(run Natural frequencies or Buckling first)'},'ItemsData',1,'Enable','off', ...
    'ValueChangedFcn',@(~,~)onEigMode());
gClk = uigridlayout(gpr,[1 3]); gClk.Padding = [0 0 0 0]; gClk.ColumnWidth = {'1.7x','1.2x','fit'};
ddMode = uidropdown(gClk,'Items',{'Click on plate: read value (probe)','Click on plate: place point constraint', ...
    'Click on plate: delete nearest constraint','Click on plate: add point load','Click on plate: query node and element', ...
    'Click on plate: add outline vertex (free outline)','Click on plate: move outline vertex (press, drag, release)'},'ItemsData',1:7,'Value',1,'Tag','clickMode');
ddPlace = uidropdown(gClk,'Items',ctypes([2 3 4 7]),'Value',ctypes{2});
cbSnap = uicheckbox(gClk,'Text','snap to node','Value',true);
axPl  = uiaxes(gpr);
gFld3 = uigridlayout(gpr,[1 6]); gFld3.Padding = [0 0 0 0]; gFld3.ColumnWidth = {'fit',50,50,50,50,'1x'};
uilabel(gFld3,'Text','Path (x1,y1)-(x2,y2):');
edPx1 = uieditfield(gFld3,'numeric','Value',0); edPy1 = uieditfield(gFld3,'numeric','Value',50);
edPx2 = uieditfield(gFld3,'numeric','Value',100); edPy2 = uieditfield(gFld3,'numeric','Value',50);
uibutton(gFld3,'Text','Plot field along path','ButtonPushedFcn',@(~,~)plotAlongPath());
gFld4 = uigridlayout(gpr,[1 6]); gFld4.Padding = [0 0 0 0]; gFld4.ColumnWidth = {'fit','1x','fit',55,'fit','fit'};
uilabel(gFld4,'Text','3D view:');
ddView3 = uidropdown(gFld4,'Items',{'True deformed shape (z vertical)','Height map (z = field)','Real thickness (layers)'},'ItemsData',1:3,'Tag','view3','ValueChangedFcn',@(~,~)drawDeformed());
uilabel(gFld4,'Text','Scale (0 = auto):');
edScale3 = uieditfield(gFld4,'numeric','Value',0,'Limits',[0 Inf],'Tag','scale3','ValueChangedFcn',@(~,~)drawDeformed());
chkBands = uicheckbox(gFld4,'Text','Bands','Value',true,'ValueChangedFcn',@(~,~)drawDeformed());
chkMark  = uicheckbox(gFld4,'Text','Min/max','Value',true,'ValueChangedFcn',@(~,~)drawDeformed());
gFld5 = uigridlayout(gpr,[1 8]); gFld5.Padding = [0 0 0 0]; gFld5.ColumnWidth = {'fit','1x','fit',55,'fit',55,'fit',55};   % real thickness view (roadmap C2)
uilabel(gFld5,'Text','Layers:');
ddSolidCol = uidropdown(gFld5,'Items',{'Ply','Fibre angle','Field (top at z)'},'Tooltip','Colour of the layers','ItemsData',1:3,'Tag','solidColour','ValueChangedFcn',@(~,~)drawDeformed());
uilabel(gFld5,'Text','z [mm]:');
edSolidZ = uieditfield(gFld5,'numeric','Value',[],'AllowEmpty','on','Tag','solidZ','Tooltip','Depth from the mid-plane shown on the top face (field colouring); empty = the top surface','ValueChangedFcn',@(~,~)drawDeformed());
uilabel(gFld5,'Text','Thick x:','Tooltip','Thickness factor; 0 = auto (thickness drawn as 5 % of the plate size)');
edExag = uieditfield(gFld5,'numeric','Value',0,'Limits',[0 Inf],'Tag','solidExag','ValueChangedFcn',@(~,~)drawDeformed());
ddCut = uidropdown(gFld5,'Items',{'No cut','Cut: keep x <=','Cut: keep y <='},'ItemsData',1:3,'Tag','solidCut','ValueChangedFcn',@(~,~)drawDeformed());
edCut = uieditfield(gFld5,'numeric','Value',0,'Tag','solidCutAt','ValueChangedFcn',@(~,~)drawDeformed());
gFld6 = uigridlayout(gpr,[1 8]); gFld6.Padding = [0 0 0 0]; gFld6.ColumnWidth = {'fit','fit','fit',45,'fit',45,'fit','1x'};   % animation (roadmap C3)
uibutton(gFld6,'Text','Play','Tag','animPlay','Tooltip','Mode: one cycle; buckling: growth; static: load ramp (large deflection: through the solved steps)','ButtonPushedFcn',@(~,~)playAnim(false));
uibutton(gFld6,'Text','Stop','Tag','animStop','ButtonPushedFcn',@(~,~)stopAnim());
uilabel(gFld6,'Text','Frames:'); edAnimN = uieditfield(gFld6,'numeric','Value',24,'Limits',[2 400],'RoundFractionalValues','on','Tag','animFrames');
uilabel(gFld6,'Text','fps:'); edAnimFps = uieditfield(gFld6,'numeric','Value',12,'Limits',[1 60],'Tag','animFps');
uibutton(gFld6,'Text','Export GIF / MP4...','Tag','animExport','ButtonPushedFcn',@(~,~)exportAnim());
ddView3p = uidropdown(gFld6,'Items',{'View: iso','View: top','View: front (x-z)','View: side (y-z)','View: keep mine'},'ItemsData',1:5,'Tag','view3preset','ValueChangedFcn',@(~,~)onViewPreset());   % roadmap C5
axPl3 = uiaxes(gpr,'Tag','plate3d');
txtPl = uitextarea(gpr,'Editable','off','Tag','plateText','FontName','Courier New','FontSize',11);
axPl.ButtonDownFcn = @(~,evt)onPlateClick(evt); axPl.Tag = 'plate2d';
try, disableDefaultInteractivity(axPl); catch, end %#ok<NOCOMMA>

%% ------------------------------------------------------------ start-up data
lib0 = materialLibrary(); nm0 = matNames();
tblM.Data = [lib0(strcmp(lib0(:,2),nm0.T300),[2 matSch.lib]); lib0(strcmp(lib0(:,2),nm0.Egl),[2 matSch.lib])];
updateFormats();
refreshLibList();
updateMeshInfo();
loadExample(1);
applyPreset(1);
applyTooltips();
tidyAxes();
applyScale();

%% =========================================================== nested helpers
    function updateFormats()
        nm = tblM.Data(:,1)';
        tblL.ColumnFormat = {nm,'numeric','numeric'};
    end

    function onSelL(~,event)
        if isempty(event.Indices), S.selL = []; else, S.selL = unique(event.Indices(:,1)); end
        if ~isempty(S.R) && isscalar(S.selL) && S.selL <= numel(S.L.t) ...
                && numel(ddSel.ItemsData) > S.selL
            ddSel.Value = S.selL;
            drawAll();
        end
    end

    function onEditM(~,event)
        r = event.Indices(1);
        if event.Indices(2) == 1
            oldName = event.PreviousData; newName = event.NewData;
            dm = tblM.Data;
            if isempty(newName) || sum(strcmp(dm(:,1),newName)) > 1
                dm{r,1} = oldName; tblM.Data = dm;
                uialert(fig,'Material names must be unique and non-empty.','Name');
                return
            end
            updateFormats();
            dl = tblL.Data;
            if ~isempty(dl)
                dl(strcmp(dl(:,1),oldName),1) = {newName};
                tblL.Data = dl;
            end
        end
        analyze();
    end

    function importMats()
        % materials with mean, SD, n and source from a CSV file or an NCAMP / CMH-17 table document (roadmap F4); names already in the table get a suffix
        [f,p] = uigetfile({'*.csv;*.txt;*.pdf','CSV, layout text or PDF (*.csv, *.txt, *.pdf)'},'Import materials'); if isequal(f,0), return; end
        fp = fullfile(p,f); [~,~,ext] = fileparts(f);
        [rw,st,inf_,ok_] = importRead(fp,ext); if ~ok_, return; end
        [rw,st,ok_] = importPick(rw,st); if ~ok_, return; end
        dm = tblM.Data; nbB = 0;
        for k = 1:size(rw,1)
            nm0 = rw{k,1}; nm = uniqueName(nm0,dm(:,1));
            st.material(strcmp(st.material,nm0)) = {nm}; rw{k,1} = nm;
            if cbMatB.Value, [rw(k,:),nb_] = basisStrengths(rw(k,:),nm0,nm,st,inf_.B); nbB = nbB + nb_; end
            dm(end+1,:) = rw(k,:); %#ok<AGROW>
        end
        tblM.Data = dm; updateFormats(); S.matStats = [S.matStats; st];
        importStatus(rw,f,inf_,nbB);
    end

    function [rw,st,inf_,ok] = importRead(fp,ext)
        % read a CSV, or an NCAMP / CMH-17 table document (PDF or its layout text); the status line says why it failed (importMats)
        ok = false; rw = {}; st = []; inf_ = struct();
        try
            if strcmpi(ext,'.pdf'), [rw,st,inf_] = importMaterialPDF(fp); else, [rw,st,inf_] = importMaterialCSV(fp); end
        catch ME
            ok_ = false;
            if ~strcmpi(ext,'.pdf')                                              % a .txt may be the layout text of a table document
                try [rw,st,inf_] = importMaterialPDF(fp); ok_ = true; catch ME2, if ~strcmp(ME2.identifier,'importMaterialPDF:format'), ME = ME2; end, end
            end
            if ~ok_, status.Text = ['Import failed: ' ME.message]; status.FontColor = [0.75 0 0]; return; end
        end
        if ~isfield(inf_,'B'), inf_.B = []; inf_.format = 'CSV'; inf_.skipped = {}; end   % CSV: no document B-basis
        ok = true;
    end

    function [rw,st,ok] = importPick(rw,st)
        % a whole CMH-17 volume: the user chooses the materials (importMats)
        ok = false;
        if size(rw,1) > 6                                                        % a whole CMH-17 volume: choose
            [sl_,ok_] = listdlg('ListString',rw(:,1),'SelectionMode','multiple','ListSize',[460 320],'Name','Import materials', ...
                'PromptString',sprintf('%d complete materials found. Import:',size(rw,1)));
            if ~ok_ || isempty(sl_), return; end
            rw = rw(sl_,:); st = st(ismember(st.material,rw(:,1)),:);
        end
        ok = true;
    end

    function importStatus(rw,f,inf_,nbB)
        % status line of an import: count, document tables, B-basis strengths, estimated and missing values, warnings (importMats)
        msg = sprintf('Imported %d material(s) from %s',size(rw,1),f);
        if ~strcmp(inf_.format,'CSV'), msg = sprintf('%s (%s tables; %d incomplete environment(s) left out)',msg,inf_.format,numel(inf_.skipped)); end
        if nbB > 0, msg = sprintf('%s; %d strengths set to B-basis',msg,nbB); end
        if ~isempty(inf_.estimated), msg = sprintf('%s; estimated: %s',msg,strjoin(inf_.estimated,', ')); end
        if ~isempty(inf_.notGiven), msg = sprintf('%s; not given (0): %s',msg,strjoin(inf_.notGiven,', ')); end
        if ~isempty(inf_.warnings), msg = sprintf('%s; WARNINGS: %s',msg,strjoin(inf_.warnings,'; ')); end
        status.Text = msg; status.FontColor = [0 0.5 0]; if ~isempty(inf_.warnings), status.FontColor = [0.8 0.4 0]; end
    end

    function exportMats()
        [f,p] = uiputfile('*.csv','Export materials','materials.csv'); if isequal(f,0), return; end
        try
            exportMaterialCSV(fullfile(p,f),tblM.Data,S.matStats);
        catch ME
            status.Text = ['Warning: materials not saved (' ME.message ')']; status.FontColor = [0.75 0 0]; return
        end
        status.Text = ['Materials saved to ' fullfile(p,f)]; status.FontColor = [0 0.5 0];
    end

    function saveUserLib()
        % imported materials (those with statistics) into the user library file, read by materialLibrary at every start
        uf = getappdata(0,'cltUserLibrary'); if isempty(uf), uf = fullfile(prefdir,'CLT_Analyzer_user_materials.csv'); end
        dm = tblM.Data; sel = ismember(dm(:,1),S.matStats.material);
        if ~any(sel), status.Text = 'No imported material in the table to save.'; status.FontColor = [0.75 0 0]; return; end
        try
            r0 = cell(0,numel(matSch) + 1); s0 = S.matStats([],:); if isfile(uf), [r0,s0] = importMaterialCSV(uf); end
            keep = ~ismember(r0(:,1),dm(sel,1));
            exportMaterialCSV(uf,[r0(keep,:); dm(sel,:)],[s0(ismember(s0.material,r0(keep,1)),:); S.matStats(ismember(S.matStats.material,dm(sel,1)),:)]);
        catch ME
            status.Text = ['Warning: library not saved (' ME.message ')']; status.FontColor = [0.75 0 0]; return
        end
        libAll = materialLibrary(); ddCat.Items = [{'All categories'}, unique(libAll(:,1),'stable')']; refreshLibList();
        status.Text = sprintf('Saved %d material(s) to your library (%s)',nnz(sel),uf); status.FontColor = [0 0.5 0];
    end

    function rvFromSD()
        rvS = rvFromStats(S.matStats,tblM.Data(:,1)');
        if isempty(rvS), status.Text = 'No imported material statistics with an SD.'; status.FontColor = [0.75 0 0]; return; end
        tbRv.Data = [repmat({'Material property'},numel(rvS),1) arrayfun(@(r) sprintf('%d %s',r.mat,r.prop),rvS(:),'UniformOutput',false) ...
            {rvS.dist}' num2cell(100*[rvS.cov]')];
        status.Text = sprintf('Monte Carlo: %d random inputs from the imported SDs.',numel(rvS)); status.FontColor = [0 0.5 0];
    end

    function Mr = withSource(Mx)
        % material set with the source of each imported material (report only)
        Mr = Mx; Mr.source = repmat({''},numel(Mx.name),1);
        for k = 1:numel(Mx.name)
            s_ = S.matStats.source(strcmp(S.matStats.material,Mx.name{k}) & ~cellfun(@isempty,S.matStats.source)); if ~isempty(s_), Mr.source{k} = s_{1}; end
        end
    end

    function fitShearGui()
        % Ramberg-Osgood K, n of one material from a pasted shear curve (roadmap E8): gamma tau, or sx ex ey of a +-45 test
        r0f = 1; if ~isempty(S.selM), r0f = S.selM(1); end
        aw = inputdlg({sprintf('Material row (1 to %d)',size(tblM.Data,1)),'Strain unit: - or %', ...
            'Data, one point per line: gamma tau [MPa], or sx [MPa] ex ey of a [+-45]s tension test (ASTM D3518)'},'Fit shear law',[1 40; 1 40; 12 70],{num2str(r0f),'-',''});
        if isempty(aw), return; end
        try
            rw_ = materialRow(aw{1}); dt_ = shearPoints(aw);
            G_ = tblM.Data{rw_,4}*1e3; [roF,inF] = fitShearLaw(dt_,G_);
        catch ME
            status.Text = ['Fit shear law: ' ME.message]; status.FontColor = [0.75 0 0]; return
        end
        tblM.Data(rw_,25:26) = {roF(1),roF(2)};
        if size(dt_,2) == 3, dt_ = [dt_(:,2) - dt_(:,3), dt_(:,1)/2]; end
        fF = findall(0,'Type','figure','Tag','shearFitFig'); if isempty(fF), fF = uifigure('Name','Shear law fit','Tag','shearFitFig','Position',[200 200 520 380]); end
        axF = findall(fF,'Type','axes'); if isempty(axF), axF = uiaxes(fF,'Position',[10 10 500 360]); end
        gp_ = linspace(0,max(dt_(:,1))*1.05,200)'; plot(axF,100*dt_(:,1),dt_(:,2),'o',100*gp_,shearLaw(gp_,G_,roF),'-',100*gp_,G_*gp_,':','LineWidth',1.4);
        ylim(axF,[0 1.15*max(dt_(:,2))]); xlabel(axF,'shear strain gamma_{12} [%]'); ylabel(axF,'tau_{12} [MPa]'); grid(axF,'on');
        legend(axF,{'data',sprintf('Ramberg-Osgood K = %.1f MPa, n = %.2f',roF),'linear (G12)'},'Location','southeast'); title(axF,tblM.Data{rw_,1},'Interpreter','none');
        status.Text = sprintf('Shear law of %s: K = %.1f MPa, n = %.2f (%s, %d points, RMS %.2f MPa, largest error %.2f MPa); used when 7) Nonlinear in-plane shear is on.', ...
            tblM.Data{rw_,1},roF,inF.method,inF.N,inF.rms,inF.maxErr);
        status.FontColor = [0 0.5 0];
    end

    function rw_ = materialRow(s)
        % material row number typed in the shear-fit dialog, checked against the material table (fitShearGui)
        rw_ = str2double(s); if ~(rw_ >= 1 && rw_ <= size(tblM.Data,1) && rw_ == round(rw_)), error('Material row must be 1 to %d.',size(tblM.Data,1)); end
    end

    function dt_ = shearPoints(aw)
        % pasted shear curve of the dialog: gamma tau, or sx ex ey of a +-45 test; strains in % are converted (fitShearGui)
        ln_ = strtrim(splitlines(strjoin(cellstr(aw{3}),newline))); ln_ = ln_(~cellfun(@isempty,ln_));
        dt_ = cellfun(@(x) str2double(regexp(x,'[-+]?[0-9]*\.?[0-9]+([eE][-+]?[0-9]+)?','match')),ln_,'UniformOutput',false);
        nc_ = cellfun(@numel,dt_); if isempty(nc_) || any(nc_ ~= nc_(1)) || ~ismember(nc_(1),[2 3]), error('Each line needs the same 2 (gamma tau) or 3 (sx ex ey) numbers.'); end
        dt_ = vertcat(dt_{:}); if strcmp(strtrim(aw{2}),'%'), if nc_(1) == 2, dt_(:,1) = dt_(:,1)/100; else, dt_(:,2:3) = dt_(:,2:3)/100; end, end
    end

    function addMat()
        dm = tblM.Data; n = size(dm,1)+1;
        while any(strcmp(dm(:,1),sprintf('Material %d',n))), n = n+1; end
        dm(end+1,:) = [{sprintf('Material %d',n)} {matSch.def}];
        tblM.Data = dm; updateFormats();
    end

    function [r,nb] = basisStrengths(r,nm0,nm,st,TB)
        % strengths of one imported table row as B-basis: the document's value (TB), else normal from mean, SD, n (roadmap F4)
        nb = 0;
        for p_ = {'Xt','Xc','Yt','Yc','S'}
            c_ = find(strcmp({matSch.prop},p_{1})) + 1; bv = NaN;
            if ~isempty(TB), bv = TB.B(strcmp(TB.material,nm0) & strcmp(TB.property,p_{1})); end
            i_ = find(strcmp(st.material,nm) & strcmp(st.property,p_{1}),1);
            if (isempty(bv) || isnan(bv)) && ~isempty(i_), bv = basisFromStats(st.mean(i_),st.sd(i_),st.n(i_)); end
            if ~isempty(bv) && isfinite(bv), r{c_} = bv; nb = nb + 1; end
        end
    end

    function nm = uniqueName(nm0,names)
        % nm0, or 'nm0 (2)', 'nm0 (3)' ... when the name is taken
        nm = nm0; q_ = 2; while any(strcmp(names,nm)), nm = sprintf('%s (%d)',nm0,q_); q_ = q_ + 1; end
    end

    function delRows(tbl,sel,what,after)
        % delete the rows of table tbl selected in S.(sel), then after() (analysis or plate invalidation)
        if isempty(S.(sel)), uialert(fig,sprintf('Select %s first.',what),'Delete'); return; end
        d = tbl.Data; d(S.(sel),:) = []; tbl.Data = d; S.(sel) = []; after();
    end

    function setSel(fld,ev)
        % rows selected in a table (row vector) into S.(fld)
        if isempty(ev.Indices), S.(fld) = []; else, S.(fld) = unique(ev.Indices(:,1))'; end
    end

    function delMat()
        dm = tblM.Data; rows = S.selM;
        if isempty(rows), uialert(fig,'Select a material row first.','Delete'); return; end
        if numel(rows) >= size(dm,1), uialert(fig,'At least one material is required.','Delete'); return; end
        if any(ismember(dm(rows,1),tblL.Data(:,1)))
            uialert(fig,'That material is used by one or more layers.','Delete'); return;
        end
        dm(rows,:) = []; tblM.Data = dm; S.selM = []; updateFormats(); analyze();
    end

    function addLayer()
        dl = tblL.Data;
        if isempty(dl)
            dl = {tblM.Data{1,1},0,0.125};
        else
            if isempty(S.selL), pos = size(dl,1); else, pos = max(S.selL); end
            new = {dl{pos,1},0,dl{pos,3}};
            dl = [dl(1:pos,:); new; dl(pos+1:end,:)];
        end
        tblL.Data = dl; analyze();
    end

    function moveLayer(dirn)
        dl = tblL.Data;
        if ~isscalar(S.selL), uialert(fig,'Select exactly one layer row.','Move'); return; end
        r1 = S.selL; r2 = r1 + dirn;
        if r2 < 1 || r2 > size(dl,1), return; end
        dl([r1 r2],:) = dl([r2 r1],:);
        tblL.Data = dl;
        try, tblL.Selection = [r2 1]; S.selL = r2; catch, S.selL = []; end %#ok<NOCOMMA>
        analyze();
    end

    function mirrorLayers()
        dl = tblL.Data;
        if isempty(dl), return; end
        tblL.Data = [dl; flipud(dl)]; analyze();
    end

    function onExample(~,~)
        k = ddEx.Value;
        if k > 0, loadExample(k); end
        ddEx.Value = 0;
    end

    function loadExample(k)
        exs = exampleLibrary(); e = exs{k}; n = numel(e.ang);
        nms = e.mats; if ischar(nms), nms = repmat({nms},1,n); end
        un = unique(nms);
        for q = 1:numel(un), ensureMaterial(un{q}); end
        if numel(nms) ~= n, error('Example definition: material list length mismatch.'); end
        tt = e.t; if isscalar(tt), tt = repmat(tt,1,n); end
        dl = cell(n,3);
        for q = 1:n, dl(q,:) = {nms{q},e.ang(q),tt(q)}; end
        tblL.Data = dl; S.selL = [];
        for q = 1:6, ef(q).Value = e.loads(q); end
        cbHT.Value = logical(e.env(1)); edT.Value = e.env(2); edTsf.Value = e.env(3);
        edM.Value = e.env(4); cbDeg.Value = logical(e.env(5));
        analyze();
    end

    function ensureMaterial(name)
        % add a library material to the project if it is not already there
        dm = tblM.Data;
        if any(strcmp(dm(:,1),name)), return; end
        id = find(strcmp(libAll(:,2),name),1);
        if isempty(id), error('Library material not found: %s',name); end
        dm(end+1,:) = libAll(id,[2 matSch.lib]); tblM.Data = dm; updateFormats();
    end

    function refreshLibList()
        cg = ddCat.Value;
        if strcmp(cg,libCats{1}), ids = 1:size(libAll,1); else, ids = find(strcmp(libAll(:,1),cg))'; end
        ddLib.ItemsData = []; ddLib.Items = libAll(ids,2)'; ddLib.ItemsData = ids;
        ddLib.Value = ids(1);
        updateLibInfo();
    end

    function updateLibInfo()
        libInfo.Text = libSummary(libAll(ddLib.Value,:));
    end

    function addFromLibrary(ids)
        dm = tblM.Data; added = 0; skipped = 0;
        for id = ids(:)'
            if any(strcmp(dm(:,1),libAll{id,2})), skipped = skipped + 1; continue; end
            dm(end+1,:) = libAll(id,[2 matSch.lib]); added = added + 1; %#ok<AGROW>
        end
        tblM.Data = dm; updateFormats();
        analyze();
        status.Text = sprintf('%d material(s) added from library (%d already in project). Check Tg0 and strengths.',added,skipped);
        status.FontColor = [0 0.5 0];
    end

    function openLibrary()
        S.libSel = [];
        dlg = uifigure('Name','Material library (typical / illustrative data)','Position',figPos(1250,540));
        gd = uigridlayout(dlg,[3 1]); gd.RowHeight = {'fit','1x','fit'};
        uilabel(gd,'Text',['Select rows (Ctrl/Shift for several) and press "Add selected". Values are typical ' ...
            'literature/datasheet-level numbers - verify with supplier or test data before real design.'],'WordWrap','on');
        lc = cell(1,size(libAll,2)); lc(1:2) = {'Category','Name'}; lc{24} = 'Notes'; lc([matSch.lib]) = {matSch.prop};   % library row layout (materialSchema)
        lw = repmat({60},1,numel(lc)); lw(1:2) = {150,250}; lw{24} = 420;
        uitable(gd,'Data',libAll,'ColumnEditable',false,'ColumnName',lc,'ColumnWidth',lw, ...
            'CellSelectionCallback',@(~,ev)setSel('libSel',ev));
        uibutton(gd,'Text','Add selected to project','FontWeight','bold', ...
            'ButtonPushedFcn',@(~,~)addSelectedClose(dlg));
    end

    function addSelectedClose(dlg)
        if isempty(S.libSel), return; end
        addFromLibrary(S.libSel);
        delete(dlg);
    end

    function exportReport()
        if S.bad, status.Text = 'Warning: report not saved, the inputs have an error: the report belongs to older inputs.'; status.FontColor = [0.75 0 0]; return; end
        [f,p] = uiputfile({'*.docx','Word document (*.docx)';'*.pdf','PDF (*.pdf)';'*.txt','Text only (*.txt)'},'Save report','CLT_report.docx');
        if isequal(f,0), return; end
        file = fullfile(p,f); [~,~,e] = fileparts(f); fp = {}; ax = []; note = '';
        if ~strcmpi(e,'.txt')                             % roadmap F1: Word / PDF with the model fingerprint and the plots
            if exist('mlreportgen.dom.Document','class') ~= 8, file = fullfile(p,[erase(f,e) '.txt']); note = ' (MATLAB Report Generator not installed: text only)';
            else
                m = collectModel(); m.meta = modelMeta(m.inputs); m.results = collectResults();
                answ = inputdlg('Note for this report (specimen, data source, purpose):','Export report',[3 60],{''});
                m.notes = ''; if ~isempty(answ), m.notes = strjoin(cellstr(answ{1}),' '); end
                fp = modelSummary(m); ax = findall(fig,'Type','axes'); ax = ax(arrayfun(@(a) ~isempty(a.Children),ax));
            end
        end
        status.Text = 'Writing the report...'; status.FontColor = [0 0 0]; drawnow;
        try
            exportReportDoc(file,txt.Value,fp,ax);
        catch ME
            status.Text = ['Warning: report not saved, cannot write ' file ' (' ME.message ')']; status.FontColor = [0.75 0 0]; return
        end
        status.Text = ['Report saved to ' file note]; status.FontColor = [0 0.5 0];
    end

%% ------------------------------------------------------------ main analysis
    function analyze()
        S.bad = true;                                  % until this analysis succeeds, S.R belongs to older inputs
        try
            [Mt,Lt] = readInputs();
            Hc = readEnv(); Fc = readFail();
            if Hc.on && strcmp(edMoist.Value,'diffusion'), Hc.Mprof = diffusionProfile(Mt,Lt,Hc); end   % roadmap E5 stage B
            Ld = zeros(6,1);
            for q = 1:6, Ld(q) = ef(q).Value; end
            Rs = cltAnalyze(Mt,Lt,Ld,0,Hc);
            Rs.cls = classifyLaminate(Rs,Lt);
            Rs.fail = failAll(Rs,Fc);
            S.R = Rs; S.L = Lt; S.M = Mt; S.H = Hc; S.F = Fc;
            roS = shearLaws(Mt);                                                % nonlinear in-plane shear (roadmap E3, E8)
            txt.Value = splitlines(buildReport(Rs,Lt,withSource(Mt),roS)); S.bad = false;      % results and report match the inputs; a plotting error below must not block the plate
            updateEnvInfo();
            fillLayerDropdown(ddSel,'All layers');
            drawAll();
            fillStressTab();
            fillFailTab();
            drawHygro();
            drawStiffness();
            plateAfterAnalysis();
            if Rs.H.on && Rs.H.aboveTg
                status.Text = 'Analysis OK - WARNING: service T is above the (wet) glass transition temperature!';
                status.FontColor = [0.8 0.4 0];
            else
                status.Text = 'Analysis OK'; status.FontColor = [0 0.5 0];
            end
        catch ME
            status.Text = ['Warning: ' ME.message]; status.FontColor = [0.75 0 0];
        end
    end

    function updateEnvInfo()
        Hr = S.R.H;
        if Hr.on
            used = unique(S.L.mat);
            txt1 = sprintf('dT = %+.1f K,  moisture = %.2f %%',Hr.dT,Hr.Mc);
            if Hr.degrade
                [fm,im] = min(Hr.factor(used));
                txt1 = [txt1 sprintf(',  lowest matrix-property retention = %.3f (%s)',fm,S.M.name{used(im)})];
            end
            envInfo.Text = txt1;
        else
            envInfo.Text = 'Environment OFF: dry, nominal properties, no thermal/moisture strains.';
        end
    end

    function [Mt,Lt] = readInputs()
        dm = tblM.Data; dl = tblL.Data;
        if isempty(dm), error('Define at least one material.'); end
        if isempty(dl), error('Define at least one layer.'); end
        col = @(j) cell2mat(dm(:,j));
        Mt.name = dm(:,1);
        if numel(unique(Mt.name)) ~= numel(Mt.name), error('Material names must be unique.'); end
        for jS = 1:numel(matSch), Mt.(matSch(jS).prop) = col(jS + 1)*matSch(jS).toStruct; end   % table units -> struct units (materialSchema)
        checkMatRanges(Mt);
        n = size(dl,1);
        Lt.mat = zeros(n,1);
        Lt = layerMaterials(Lt,Mt,dl,n);
        Lt.th = cell2mat(dl(:,2)); Lt.t = cell2mat(dl(:,3));
        if numel(Lt.th) ~= n || numel(Lt.t) ~= n || any(~isfinite([Lt.th;Lt.t])) || any(Lt.t <= 0)
            error('Angles must be numeric and thicknesses positive.');
        end
    end

    function ro = shearLaws(Mx)
        % Ramberg-Osgood [K n] per material when option 7 is on ([] when off); K = 0 in the table: linear (NaN row)
        ro = []; if ~cbNlShear.Value, return; end
        ro = [Mx.K12 Mx.n12]; ro(ro(:,1) <= 0,:) = NaN;
    end

    function Hc = readEnv()
        Hc = struct('on',logical(cbHT.Value),'T',edT.Value,'Tsf',edTsf.Value, ...
            'Mc',edM.Value,'Tref',23,'degrade',logical(cbDeg.Value),'insitu',logical(cbInSitu.Value));
        if Hc.Mc < 0, error('Moisture content must be >= 0.'); end
        Hc.dTz = edDTz.Value; Hc.k3 = numList(edK3.Value,'Conductivities k3');    % temperature gradient (roadmap E5)
    end

    function v = numList(s,what)
        % positive numbers separated by commas, spaces or semicolons ('' = none); parsed, not evaluated
        v = []; s = strtrim(s);
        if ~isempty(s), v = str2double(regexp(s,'[,;\s]+','split')); end
        if any(~(v > 0)), error('%s: positive numbers separated by commas, one per material.',what); end
    end

    function P = diffusionProfile(Mt,Lt,Hc)
        % moisture profile after the exposure (roadmap E5 stage B): D3, Mm typed per material, else published data (moistureData)
        [Dk,Mk] = moistureData(Mt.name,Hc.T + 273.15,edRH.Value); nmt = numel(Mt.name);
        d = numList(edD3.Value,'Diffusivities D3'); m = numList(edMm.Value,'Saturation moisture Mm');
        if ~isempty(d), if numel(d) ~= nmt, error('Give one diffusivity D3 per material (%d).',nmt); end, Dk = d(:); end
        if ~isempty(m), if numel(m) ~= nmt, error('Give one saturation moisture Mm per material (%d).',nmt); end, Mk = m(:); end
        if any(isnan([Dk; Mk])), error('Moisture diffusion: give D3 and Mm for every material (published data only for T300/Fiberite 1034).'); end
        rho = Mt.rho(:); P = fickSolve(Lt.t,Dk(Lt.mat),Mk(Lt.mat),rho(Lt.mat),Hc.Mc,edFaces.Value,max(edDays.Value,1e-6)*86400);
    end

    function Fc = readFail()
        Fc.crit = ddCrit.Value; Fc.f12 = edF12.Value;
        if abs(Fc.f12) >= 1, error('Tsai-Wu F12* must satisfy |F12*| < 1.'); end
        Fc.mech = struct('on',arrayfun(@(h) logical(h.Value),cbMech),'crit',arrayfun(@(h) h.Value,ddMech), ...
            'phi0',edPhi.Value,'d',edD.Value,'ifss',edIfss.Value,'vf',edVf.Value,'le',edLe.Value,'geo',logical(cbGeo.Value),'zl',edZl.Value,'eta',edEta.Value);
        checkScenario(Fc);
    end

    function checkScenario(Fc)
        % parameters of the mechanism scenarios must be physical (readFail)
        if Fc.mech.d <= 0 || Fc.mech.ifss <= 0 || Fc.mech.le <= 0 || Fc.mech.vf <= 0 || Fc.mech.vf > 1 || Fc.mech.phi0 < 0 || Fc.mech.zl < 0 || Fc.mech.eta <= 0
            error('Scenario parameters: d, IFSS, l_e > 0, 0 < Vf <= 1, phi0 >= 0, process zone >= 0, BK exponent > 0.');
        end
    end

    function fillLayerDropdown(dd,first)
        % layer dropdown: item 0 = first ('All layers', 'Critical ply ...'), then one item per layer; keeps the choice when it still exists
        n = numel(S.L.t); old = dd.Value;
        items = [{first}, arrayfun(@(q) sprintf('Layer %d (%g%s)',q,S.L.th(q),deg),1:n,'UniformOutput',false)];
        dd.ItemsData = []; dd.Items = items; dd.ItemsData = 0:n;
        if isnumeric(old) && old <= n, dd.Value = old; else, dd.Value = 0; end
    end

%% ------------------------------------------------------------ drawing
    function drawAll()
        if isempty(S.R), return; end
        drawStack(); draw3D(); drawTop();
    end

    function drawStack()
        ax = axS; cla(ax); hold(ax,'on');
        Lt = S.L; z = S.R.z; n = numel(Lt.t);
        fs = max(6,min(10,180/n));
        for q = 1:n
            rectangle(ax,'Position',[0 z(q) 1 Lt.t(q)],'FaceColor',angColor(Lt.th(q)), ...
                'EdgeColor',[.2 .2 .2]);
            text(ax,0.5,z(q)+Lt.t(q)/2,sprintf('L%d: %g%s (m%d)',q,Lt.th(q),deg,Lt.mat(q)), ...
                'HorizontalAlignment','center','FontSize',fs);
        end
        plot(ax,[0 1],[0 0],'k--');
        text(ax,1.02,0,'mid-plane','FontSize',8);
        ax.XLim = [0 1.3]; ax.YLim = [z(1)-0.05*S.R.h, z(end)+0.05*S.R.h];
        ax.XTick = []; box(ax,'on');
        ylabel(ax,'z [mm]'); title(ax,'Stacking sequence (side view)');
        hold(ax,'off');
    end

    function draw3D()
        ax = ax3; cla(ax); hold(ax,'on');
        Lt = S.L; n = numel(Lt.t); sel = ddSel.Value;
        gap = min(0.25,2/n);
        for q = 1:n
            zk = (q-1)*gap; c = angColor(Lt.th(q));
            isSel = (sel == 0) || (sel == q);
            if isSel, fa = 0.55; ec = [.15 .15 .15]; else, fa = 0.06; ec = [.7 .7 .7]; c = [.8 .8 .8]; end
            patch(ax,'XData',[-.5 .5 .5 -.5],'YData',[-.5 -.5 .5 .5],'ZData',zk*ones(1,4), ...
                'FaceColor',c,'FaceAlpha',fa,'EdgeColor',ec,'LineWidth',1+(sel==q));
            if isSel
                XY = fibreLines(Lt.th(q),0.1);
                if ~isempty(XY)
                    plot3(ax,XY(:,1),XY(:,2),(zk+0.004)*ones(size(XY,1),1),'Color',0.45*c,'LineWidth',1.1);
                end
                quiver3(ax,0,0,zk+0.006,0.38*cosd(Lt.th(q)),0.38*sind(Lt.th(q)),0,0, ...
                    'Color','k','LineWidth',2,'MaxHeadSize',0.6);
                text(ax,0.62,-0.5,zk,sprintf('L%d  %g%s',q,Lt.th(q),deg),'FontSize',9);
            end
        end
        quiver3(ax,-.8,-.8,0,.35,0,0,0,'r','LineWidth',2,'MaxHeadSize',.6);
        quiver3(ax,-.8,-.8,0,0,.35,0,0,'Color',[0 .5 0],'LineWidth',2,'MaxHeadSize',.6);
        text(ax,-.42,-.8,0,'x','Color','r','FontWeight','bold');
        text(ax,-.8,-.42,0,'y','Color',[0 .5 0],'FontWeight','bold');
        ax.DataAspectRatio = [1 1 1];
        ax.XLim = [-.95 .95]; ax.YLim = [-.95 .95]; ax.ZLim = [-0.1 (n-1)*gap+0.15];
        ax.ZTick = (0:n-1)*gap;
        ax.ZTickLabel = arrayfun(@(q) sprintf('L%d',q),1:n,'UniformOutput',false);
        xlabel(ax,'x'); ylabel(ax,'y'); zlabel(ax,'layer (exploded, not to scale)');
        title(ax,'Exploded view - fibre direction of each layer (arrow = axis 1)');
        grid(ax,'on'); box(ax,'on'); view(ax,-35,28);
        hold(ax,'off');
    end

    function drawTop()
        ax = axT; cla(ax); hold(ax,'on');
        Lt = S.L; n = numel(Lt.t); sel = ddSel.Value;
        rectangle(ax,'Position',[-.5 -.5 1 1],'EdgeColor','k','LineWidth',1.5);
        if sel == 0
            for q = 1:n
                c = 0.6*angColor(Lt.th(q)); L0 = 0.45;
                quiver(ax,0,0,L0*cosd(Lt.th(q)),L0*sind(Lt.th(q)),0,'Color',c,'LineWidth',2,'MaxHeadSize',.4);
                text(ax,0.5*cosd(Lt.th(q)),0.5*sind(Lt.th(q)),sprintf('L%d',q),'Color',c,'FontSize',8, ...
                    'HorizontalAlignment','center');
            end
            title(ax,'All fibre directions (top view)');
        else
            th = Lt.th(sel); c = angColor(th);
            XY = fibreLines(th,0.06);
            if ~isempty(XY), plot(ax,XY(:,1),XY(:,2),'Color',0.6*c,'LineWidth',1); end
            quiver(ax,0,0,.45*cosd(th),.45*sind(th),0,'r','LineWidth',2.5,'MaxHeadSize',.5);
            quiver(ax,0,0,-.3*sind(th),.3*cosd(th),0,'b','LineWidth',2.5,'MaxHeadSize',.5);
            text(ax,.47*cosd(th),.47*sind(th),'1 (fibre)','Color','r','FontWeight','bold');
            text(ax,-.32*sind(th),.32*cosd(th),'2','Color','b','FontWeight','bold');
            title(ax,sprintf('Layer %d: %g%s   (%s, t = %g mm)',sel,th,deg, ...
                S.M.name{Lt.mat(sel)},Lt.t(sel)));
        end
        quiver(ax,-.75,-.75,.3,0,0,'k','LineWidth',1.5,'MaxHeadSize',.6);
        quiver(ax,-.75,-.75,0,.3,0,'k','LineWidth',1.5,'MaxHeadSize',.6);
        text(ax,-.42,-.75,'x','FontWeight','bold'); text(ax,-.75,-.42,'y','FontWeight','bold');
        axis(ax,'equal'); ax.XLim = [-.85 .85]; ax.YLim = [-.85 .85];
        ax.XTick = []; ax.YTick = []; box(ax,'on');
        hold(ax,'off');
    end

    function fillStressTab()
        Rs = S.R; Lt = S.L; n2 = 2*numel(Lt.t);
        sg = @(x) sprintf('%.5g',x*(abs(x) > 1e-10));   % text cells (numeric cells show 4 decimals everywhere); noise below 1e-10 shown as 0
        data = cell(n2,13);
        for r = 1:n2
            k = Rs.layer(r);
            data(r,:) = {sprintf('%d',k),sprintf('%g',Lt.th(k)),Rs.surf{r},sg(Rs.zpts(r)), ...
                sg(Rs.epsG(r,1)),sg(Rs.epsG(r,2)),sg(Rs.epsG(r,3)), ...
                sg(Rs.sigG(r,1)),sg(Rs.sigG(r,2)),sg(Rs.sigG(r,3)), ...
                sg(Rs.sigM(r,1)),sg(Rs.sigM(r,2)),sg(Rs.sigM(r,3))};
        end
        tblS.Data = data;
        try, removeStyle(tblS); addStyle(tblS,uistyle('HorizontalAlignment','right'),'column',[1 2 4:13]); catch, end %#ok<NOCOMMA>
        plotThrough(axSG,Rs,Rs.sigG,{'sigma_x','sigma_y','tau_xy'},'Total stresses in laminate axes (x,y)');
        plotThrough(axSM,Rs,Rs.sigM,{'sigma_1','sigma_2','tau_12'},'Total stresses in ply axes (1,2)');
    end

    function plotThrough(ax,Rs,Sg,names,ttl)
        cla(ax); hold(ax,'on');
        n = numel(Rs.layer)/2; cols = lines(3);
        for q = 1:3
            sb = Sg(1:2:end,q)'; st = Sg(2:2:end,q)';
            X = [sb; st; nan(1,n)]; Y = [Rs.z(1:end-1)'; Rs.z(2:end)'; nan(1,n)];
            plot(ax,X(:),Y(:),'Color',cols(q,:),'LineWidth',1.6,'DisplayName',names{q});
        end
        h0 = yline(ax,0,'k:'); h0.HandleVisibility = 'off';
        styleLegend(ax,3); grid(ax,'on'); box(ax,'on');
        xlabel(ax,'Stress [MPa]'); ylabel(ax,'z [mm]'); title(ax,ttl);
        hold(ax,'off');
    end

%% ------------------------------------------------------------ failure tab
    function fillFailTab()
        Fa = S.R.fail; Lt = S.L; Fc = S.F; n = numel(Lt.t); c = Fc.crit;
        sg = @(x) sprintf('%.4g',x*(abs(x) > 1e-10)); mn = mechNames();
        data = cell(n,18); failRows = []; mdata = cell(n,9);
        for k = 1:n
            rr = 2*(k-1)+[1 2];
            [~,jj] = max(Fa.FI(rr,c)); cr = rr(jj);
            isF = Fa.plyFI(k,c) >= 1;
            if isF, failRows(end+1) = k; end %#ok<AGROW>
            vals = cell(1,14);
            for cc = 1:7, vals{2*cc-1} = sg(Fa.plyFI(k,cc)); vals{2*cc} = sg(Fa.plySR(k,cc)); end
            data(k,:) = [{sprintf('%d',k),sprintf('%g',Lt.th(k))},vals,{Fa.mode{cr,c},ternary(isF,'FAILED','ok')}];
            mIds = [1 2 3 4 5 7]; mc = repmat({'off'},1,numel(mIds));
            for q = find(Fc.mech.on(mIds)), mc{q} = sg(Fa.mechPly(k,mIds(q))); end
            [mx,im] = max(Fa.mechPly(k,:)); lastC = '-'; if mx > 0, lastC = mn{im}; end
            mdata(k,:) = [{sprintf('%d',k),sprintf('%g',Lt.th(k))},mc,{lastC}];
        end
        tblF.Data = data; tblMF.Data = mdata;
        try
            removeStyle(tblF); removeStyle(tblMF);
            addStyle(tblF,uistyle('HorizontalAlignment','right'),'column',1:16); addStyle(tblMF,uistyle('HorizontalAlignment','right'),'column',1:8);
            if ~isempty(failRows)
                addStyle(tblF,uistyle('BackgroundColor',[1 .78 .78]),'row',failRows);
            end
        catch
        end
        cla(axFB); hold(axFB,'on');
        barSafe(axFB,Fa.plyFI);
        h1 = yline(axFB,1,'r-','FI = 1','LabelHorizontalAlignment','left','LabelVerticalAlignment','bottom'); h1.HandleVisibility = 'off';
        axFB.XTick = 1:n; ylim(axFB,anchoredLimits(Fa.plyFI,1.2));
        legend(axFB,Fa.names); styleLegend(axFB,3);
        xlabel(axFB,'Layer'); ylabel(axFB,'Failure index FI');
        title(axFB,'Failure index per ply (FI >= 1: failed)'); grid(axFB,'on'); box(axFB,'on');
        hold(axFB,'off');
        envs = cell(1,7);
        for cc = 1:7
            [X,Y,psi,rad] = failEnvelope(S.M,S.L,S.H,Fc,cc);
            envs{cc} = struct('X',X,'Y',Y,'psi',psi,'rad',rad);
        end
        S.env = envs;
        drawFailEnvelope();
    end

    function drawFailEnvelope()
        % views: 1 all criteria (stacked strokes), 2 selected only, 3 % difference to the selected one,
        %        4 all criteria zoomed to the selected one
        if isempty(S.env) || isempty(S.R), return; end
        Fa = S.R.fail; c = S.F.crit; ax = axFE; cla(ax); hold(ax,'on'); view_ = ddEnv.Value;
        names = Fa.names; cols = lines(7); styles = {'-','--',':','-.','-','--',':'}; mk = {'o','s','^','d','v','p','h'};
        rad = zeros(7,numel(S.env{1}.rad));
        for cc = 1:7, rad(cc,:) = S.env{cc}.rad(:)'; end
        lbl = coincidenceLabels(rad,names); notes = lbl(~strcmp(lbl,names));
        if isempty(notes)
            envNote.Text = 'No two criteria coincide.';
        else
            envNote.Text = ['Overlapping curves: ' strjoin(notes,'   |   ')];
        end
        if view_ == 3, drawEnvDiff(ax,c,names,cols,styles); return; end
        if view_ == 2, order = c; else, order = [setdiff(1:7,c), c]; end
        w = linspace(6,1.5,numel(order));
        for q = 1:numel(order)
            cc = order(q); e = S.env{cc};
            plot(ax,e.X,e.Y,styles{cc},'Color',cols(cc,:),'LineWidth',w(q),'DisplayName',names{cc});
            ind = 1:10:numel(e.X);
            plot(ax,e.X(ind),e.Y(ind),mk{cc},'Color',cols(cc,:),'MarkerSize',5,'HandleVisibility','off');
        end
        plot(ax,S.R.loads(1),S.R.loads(2),'kp','MarkerFaceColor','y','MarkerSize',12,'DisplayName','Applied (Nx,Ny)');
        h2 = xline(ax,0,'k:'); h2.HandleVisibility = 'off';
        h3 = yline(ax,0,'k:'); h3.HandleVisibility = 'off';
        axis(ax,'equal'); grid(ax,'on'); box(ax,'on');
        if view_ == 4
            e = S.env{c}; rx = [min(e.X) max(e.X)]; ry = [min(e.Y) max(e.Y)];
            px = max(0.15*diff(rx),1); py = max(0.15*diff(ry),1);
            xlim(ax,rx + [-px px]); ylim(ax,ry + [-py py]);
        end
        styleLegend(ax,3);
        xlabel(ax,'Nx at first-ply failure [N/mm]'); ylabel(ax,'Ny at first-ply failure [N/mm]');
        title(ax,'First-ply failure envelope (Nxy = M = 0)');
        hold(ax,'off');
    end

    function drawEnvDiff(ax,c,names,cols,styles)
        % envelope view 3: capacity of every criterion relative to the selected one c, over the load direction (drawFailEnvelope)
        psi = S.env{1}.psi; ref = S.env{c}.rad;
        for cc = [1:c-1, c+1:7]
            plot(ax,psi,100*(S.env{cc}.rad./ref - 1),styles{cc},'Color',cols(cc,:),'LineWidth',1.8, ...
                'DisplayName',names{cc});
        end
        h0 = yline(ax,0,'k-'); h0.HandleVisibility = 'off';
        axis(ax,'normal'); xlim(ax,[0 360]); grid(ax,'on'); box(ax,'on'); styleLegend(ax,3);
        xlabel(ax,'load direction angle in the (Nx,Ny) plane [deg]');
        ylabel(ax,'capacity relative to the selected criterion [%]');
        title(ax,sprintf('Difference to "%s" (0 %% = identical)',names{c}),'Interpreter','none');
        hold(ax,'off');
    end

%% ------------------------------------------------------------ temperature & humidity tab
    function drawHygro()
        Hc = S.H; Mt = S.M; Lt = S.L; Fc = S.F;
        Ms = unique([0 0.5 1 1.5 Hc.Mc]); cols = lines(numel(Ms));

        % (1) matrix-property retention vs T and M (most critical material of the layup)
        ax = axH1; cla(ax); hold(ax,'on');
        used = unique(Lt.mat); okm = used(Mt.Tg0(used) > Hc.Tref);
        if isempty(okm)
            text(ax,0.5,0.5,'No material in the layup has Tg0 > 23 C - degradation model not applicable', ...
                'Units','normalized','HorizontalAlignment','center');
            ax.XTick = []; ax.YTick = []; Tmax = 150; title(ax,'Matrix-dominated property retention');
        else
            ax.XTickMode = 'auto'; ax.YTickMode = 'auto';
            [Tgc,ic] = min(Mt.Tg0(okm)); Tmax = Tgc - 10;
            Tv = linspace(-50,Tgc+20,120);
            for q = 1:numel(Ms)
                f = zeros(size(Tv));
                for j = 1:numel(Tv), f(j) = retention(Tv(j),Ms(q),Tgc,Hc.Tref); end
                plot(ax,Tv,f,'Color',cols(q,:),'LineWidth',1.8,'DisplayName',sprintf('M = %g %%',Ms(q)));
            end
            if Hc.on, xl = xline(ax,Hc.T,'k:','current T'); xl.HandleVisibility = 'off'; end
            grid(ax,'on'); box(ax,'on'); styleLegend(ax,4);
            xlabel(ax,sprintf('Temperature [C]   (%s, Tg0 = %g C)',Mt.name{okm(ic)},Tgc),'Interpreter','none');
            ylabel(ax,'Retention of E2, G12, G13, G23, Yt, Yc, S [-]'); title(ax,'Hot/wet retention (Chamis)');
            ylim(ax,[0 1.05]);
        end
        hold(ax,'off');

        % (2) first-ply failure laminate strength vs T for several moisture levels
        ax = axH2; cla(ax); hold(ax,'on');
        allv = []; Ts = linspace(-50,Tmax,14);
        for q = 1:numel(Ms)
            tens = zeros(size(Ts)); comp = tens;
            for j = 1:numel(Ts)
                Hx = Hc; Hx.on = true; Hx.T = Ts(j); Hx.Mc = Ms(q);
                R1 = cltAnalyze(Mt,Lt,[1;0;0;0;0;0],0,Hx);
                [~,sp] = failCalc(R1.sigMm,R1.sigMh,R1.epsMm,R1.epsMh,R1.mrow,R1.Me,Fc,Fc.crit);
                [~,sn] = failCalc(-R1.sigMm,R1.sigMh,-R1.epsMm,R1.epsMh,R1.mrow,R1.Me,Fc,Fc.crit);
                tens(j) = min(sp)/R1.h; comp(j) = min(sn)/R1.h;
            end
            plot(ax,Ts,tens,'-','Color',cols(q,:),'LineWidth',1.8,'DisplayName',sprintf('M = %g %%',Ms(q)));
            plot(ax,Ts,comp,'--','Color',cols(q,:),'LineWidth',1.8,'HandleVisibility','off');
            allv = [allv tens comp]; %#ok<AGROW>
        end
        grid(ax,'on'); box(ax,'on'); styleLegend(ax,4); ylim(ax,anchoredLimits(allv,1));
        xlabel(ax,'Temperature [C]   (solid: tension, dashed: compression)'); ylabel(ax,'First-ply failure strength Nx / h [MPa]');
        title(ax,sprintf('Uniaxial strength vs T (%s)',critNames{Fc.crit}));
        hold(ax,'off');

        drawHygro3();                                          % bottom-left plot (selectable)

        % (4) failure envelope: reference vs current environment
        ax = axH4; cla(ax); hold(ax,'on');
        Hr = Hc; Hr.on = false; Hr.degrade = false;
        [X0,Y0] = failEnvelope(Mt,Lt,Hr,Fc,Fc.crit);
        plot(ax,X0,Y0,'k-','LineWidth',1.8,'DisplayName','Reference: dry, no thermal effects');
        if Hc.on
            [X1,Y1] = failEnvelope(Mt,Lt,Hc,Fc,Fc.crit);
            plot(ax,X1,Y1,'r-','LineWidth',1.8,'DisplayName','Current environment');
        end
        plot(ax,S.R.loads(1),S.R.loads(2),'kp','MarkerFaceColor','y','MarkerSize',12,'DisplayName','Applied (Nx,Ny)');
        h2 = xline(ax,0,'k:'); h2.HandleVisibility = 'off';
        h3 = yline(ax,0,'k:'); h3.HandleVisibility = 'off';
        axis(ax,'equal'); grid(ax,'on'); box(ax,'on'); styleLegend(ax,2);
        xlabel(ax,'Nx [N/mm]'); ylabel(ax,'Ny [N/mm]');
        title(ax,sprintf('Reference vs environment (%s)',critNames{Fc.crit}));
        hold(ax,'off');
    end

    function runStudy()
        % parametric sweep or one-at-a-time sensitivity of the analysed laminate (roadmap F2 stage A); loads, environment, failure settings as analysed
        isBasis = startsWith(ddStK.Value,'Basis values');                % test data only, no laminate needed
        if ~isBasis && (isempty(S.R) || S.bad), status.Text = 'Study: run the laminate analysis first (Analyze).'; status.FontColor = [0.75 0 0]; return; end
        opt = struct(); if ~isBasis, opt.ro = shearLaws(S.M); end
        o = ddStO.Value; oName = ddStO.Items{strcmp(ddStO.ItemsData,o)}; ax = axSt; cla(ax,'reset');   % clears the tornado labels
        status.Text = 'Study running...'; status.FontColor = [0 0 0]; drawnow;
        try
            [T,colN,msg] = studyDispatch(ax,opt,o,oName,isBasis);
        catch ME
            status.Text = ['Study failed: ' ME.message]; status.FontColor = [0.75 0 0]; return
        end
        grid(ax,'on'); box(ax,'on'); ax.Tag = 'stAx'; tbSt.ColumnName = colN; S.study = T;   % plot / barh reset the axes, tag included
        status.Text = msg; status.FontColor = [0 0.5 0];
    end

    function [T,colN,msg] = studyDispatch(ax,opt,o,oName,isBasis)
        % runs the study kind chosen in the Studies tab (runStudy)
            if strcmp(ddStK.Value,'Basis values (batches, environments)')   % roadmap X26
                [T,colN,msg] = stPooled(ax);
            elseif isBasis                                          % roadmap F2 stage C
                [T,colN,msg] = stBasis(ax);
            elseif strcmp(ddStK.Value,'Monte Carlo')                % roadmap F2 stage B
                [T,colN,msg] = stMonteCarlo(ax,opt,o);
            elseif strcmp(ddStK.Value,'Monte Carlo (plate)')        % roadmap X25
                [T,colN,msg] = stPlateMC(ax);
            elseif startsWith(ddStK.Value,'Reliability')            % roadmap X28
                [T,colN,msg] = stReliability(ax,endsWith(ddStK.Value,'(plate)'));
            elseif startsWith(ddStK.Value,'Design of experiments')  % roadmap X29
                [T,colN,msg] = stDoe(ax,opt,o,oName);
            elseif startsWith(ddStK.Value,'Sensitivity')
                [T,colN,msg] = stSensitivity(ax,opt,o,oName);
            else
                [T,colN,msg] = stSweep(ax,opt,o,oName);
            end
    end

    function rvT = rvFromTable()
        % random inputs of the Monte Carlo table: kind, target (as for the sweep), distribution, CoV [%]; mean = current value
        Dv = tbRv.Data; rvT = struct('kind',{},'mat',{},'prop',{},'comp',{},'plies',{},'dist',{},'cov',{});
        for kr = 1:size(Dv,1)
            tkr = strsplit(strtrim(Dv{kr,2})); nr_ = str2double(tkr); r = struct('kind','','mat',[],'prop','','comp',[],'plies',[],'dist',Dv{kr,3},'cov',Dv{kr,4}/100);
            switch Dv{kr,1}
                case 'Material property', r.kind = 'mat'; r.mat = nr_(1); r.prop = tkr{end};
                case 'Load component',    r.kind = 'load'; r.comp = nr_(1);
                case 'Ply thickness',     r.kind = 'thick'; r.plies = nr_;
                otherwise,                r.kind = 'angle'; r.plies = nr_;
            end
            rvT(end+1) = r; %#ok<AGROW>
        end
    end

    function Cm = corrFromText(sC,nC)
        % 'row row rho; ...' of the random input table -> correlation matrix ([] = independent inputs)
        Cm = []; if isempty(strtrim(sC)), return; end
        Cm = eye(nC);
        for tCo = strsplit(sC,';')
            if isempty(strtrim(tCo{1})), continue; end
            vCo = str2double(strsplit(strtrim(tCo{1})));
            if numel(vCo) ~= 3 || any(isnan(vCo)) || any(vCo(1:2) ~= round(vCo(1:2)) | vCo(1:2) < 1 | vCo(1:2) > nC) || vCo(1) == vCo(2)
                error('Wrong correlation pairs: write ''row row rho'' triples separated by ; (rows 1 to %d of the random input table).',nC);
            end
            Cm(vCo(1),vCo(2)) = vCo(3); Cm(vCo(2),vCo(1)) = vCo(3);
        end
    end

    function stop = mcProgress(dlg,f)
        dlg.Value = min(max(f,0),1); drawnow limitrate; stop = dlg.CancelRequested;
    end

    function runLayupOpt()
        % exact stacking-sequence optimisation (roadmap F3) for this window's plate size, in-plane loads, environment and failure settings
        try
            [Mt,~] = readInputs(); Hc = readEnv(); Fc = readFail(); ldo = arrayfun(@(h) h.Value,ef); ldo = ldo(:);
            if Fc.crit == 6, Fc.crit = 4; end                                   % mechanism scenarios: Tsai-Wu for the search
            ol = struct('objective',ddLoO.Value,'plies',str2double(strsplit(strtrim(edLoN.Value))),'t',edLoT.Value,'sf',edLoSF.Value, ...
                'contig',edLoC.Value,'min10',cbLo10.Value,'outer45',cbLoOut.Value,'no090',cbLo09.Value,'maxShare',edLoS.Value/100,'mn',edLoMN.Value,'top',10, ...
                'angles',str2double(strsplit(strtrim(edLoA.Value))));
            if any(isnan(ol.plies)), error('Plies: one number (or min and max), multiples of 4.'); end
            if any(isnan(ol.angles)), error('Angles: numbers separated by spaces, e.g. 0 45 90.'); end
            status.Text = 'Layup optimisation running...'; status.FontColor = [0 0 0]; drawnow;
            Ol = layupOptimise(Mt,edLoM.Value,struct('a',edA.Value,'b',edB.Value),ldo,Hc,Fc,ol);
        catch ME
            status.Text = ['Layup optimisation failed: ' ME.message]; status.FontColor = [0.75 0 0]; return
        end
        S.lo = Ol; S.loMat = edLoM.Value; S.loT = edLoT.Value; nd = size(Ol.designs,1);
        if nd == 0, tbLo.Data = {}; cla(axLo); status.Text = 'Layup optimisation: no design satisfies the rules (and, for the fewest plies, the loads) in the given range.'; status.FontColor = [0.75 0 0]; return; end
        govL = repmat({'failure'},nd,1); govL(Ol.lamB < Ol.lamF) = {'buckling'};
        tbLo.Data = [arrayfun(@(k) sprintf('%d',k),(1:nd)','UniformOutput',false) arrayfun(@(k) strtrim(sprintf('%g ',[Ol.designs(k,:) fliplr(Ol.designs(k,:))])),(1:nd)','UniformOutput',false) ...
            num2cell(Ol.lam) num2cell(Ol.lamB) num2cell(Ol.lamF) govL num2cell(Ol.si) num2cell(Ol.fpfAll) ...
            arrayfun(@(k) sprintf('%d (%s)',Ol.critPly(k,Fc.crit),Ol.modes{k,Fc.crit}),(1:nd)','UniformOutput',false) num2cell(Ol.treq)];
        drawLayup(Ol,Fc);
        if Ol.proven, pf = sprintf('proven optimum (%d search nodes)',Ol.nodes); else, pf = sprintf('NOT proven: search limit reached, the optimum is at most %.4g',Ol.bound); end
        title(axLo,sprintf('Best design, %d plies: objective %.4g',Ol.plies,Ol.lam(1)));
        extra = ''; if strcmp(ol.objective,'minplies') && Ol.provenBelow, extra = sprintf('; no thinner laminate can carry the loads'); end
        status.Text = sprintf('Layup optimisation: %d plies, %s%s. Buckling: simply supported, closed form (with shear: Galerkin series), D16/D26 neglected; check the design with the plate solver.',Ol.plies,pf,extra);
        status.FontColor = [0 0.5 0];
    end

    function drawLayup(Ol,Fc)
        % best design of the layup optimisation as a ply stack, the critical ply of the chosen criterion outlined (runLayupOpt)
        full = [Ol.designs(1,:) fliplr(Ol.designs(1,:))]; cla(axLo); hold(axLo,'on'); cAng = containers.Map({0,45,-45,90},{[0.85 0.2 0.2],[0.2 0.65 0.2],[0.25 0.6 0.9],[0.3 0.3 0.85]});
        for kp = 1:numel(full)
            if isKey(cAng,full(kp)), cc = cAng(full(kp)); else, cc = [0.6 0.6 0.6]; end
            patch(axLo,[0 1 1 0],[kp-1 kp-1 kp kp],cc,'EdgeColor','w'); text(axLo,0.5,kp - 0.5,sprintf('%g',full(kp)),'HorizontalAlignment','center','Color','w','FontSize',8);
        end
        cpl = Ol.critPly(1,Fc.crit);                                                   % the critical ply of the chosen criterion, outlined
        if isfinite(cpl), patch(axLo,[0 1 1 0],[cpl-1 cpl-1 cpl cpl],'r','FaceColor','none','EdgeColor',[1 0 0],'LineWidth',2.5); end
        hold(axLo,'off'); axLo.XTick = []; ylabel(axLo,'ply (bottom = 1)'); axis(axLo,[0 1 0 numel(full)]); axLo.Tag = 'loAx';
    end

    function exportLayup()
        if isempty(tbLo.Data), status.Text = 'Run the layup optimisation first.'; status.FontColor = [0.75 0 0]; return; end
        [f,p] = uiputfile('*.csv','Export optimisation','layup_optimisation.csv'); if isequal(f,0), return; end
        try
            writetable(cell2table(tbLo.Data,'VariableNames',matlab.lang.makeUniqueStrings(matlab.lang.makeValidName(tbLo.ColumnName(:)'))),fullfile(p,f));
        catch ME
            status.Text = ['Warning: optimisation table not saved (' ME.message ')']; status.FontColor = [0.75 0 0]; return
        end
        status.Text = ['Optimisation table saved to ' fullfile(p,f)]; status.FontColor = [0 0.5 0];
    end

    function useLayup()
        if ~isfield(S,'lo') || isempty(S.lo) || isempty(S.lo.designs), status.Text = 'Run the layup optimisation first.'; status.FontColor = [0.75 0 0]; return; end
        k = 1; sl = tbLo.Selection; if ~isempty(sl), k = sl(1,1); end
        full = [S.lo.designs(k,:) fliplr(S.lo.designs(k,:))]; mn_ = tblM.Data{S.loMat,1};
        tblL.Data = [repmat({mn_},numel(full),1) num2cell(full(:)) repmat({S.loT},numel(full),1)];
        analyze();
    end

    function batchRun()
        % analyse saved model files one after the other (roadmap F2 stage C); the window's own inputs are put back afterwards
        [f,p] = uigetfile('*.mat','Batch run model files','MultiSelect','on'); if isequal(f,0), return; end
        f = cellstr(f); keep = collectModel(); rb = cell(numel(f),9);
        for kb = 1:numel(f)
            try
                mb = loadModel(fullfile(p,f{kb})); applyModel(mb);
                if S.bad, error('the inputs cannot be analysed (%s)',status.Text); end
                rl = collectResults().lam; rb(kb,:) = {f{kb},mb.meta.hash,rl.Ex,rl.Ey,rl.Gxy,rl.nuxy,rl.h,rl.maxFI(S.F.crit),'ok'};
            catch ME
                rb(kb,:) = {f{kb},'',NaN,NaN,NaN,NaN,NaN,NaN,['failed: ' ME.message]};
            end
        end
        applyModel(keep);
        colB = {'file','inputHash','Ex','Ey','Gxy','nuxy','h','maxFI','status'}; S.study = cell2table(rb,'VariableNames',colB);
        tbSt.Data = rb; tbSt.ColumnName = colB;
        status.Text = sprintf('Batch run: %d model files, %d analysed (Export study CSV to save the table).',numel(f),nnz(strcmp(rb(:,9),'ok'))); status.FontColor = [0 0.5 0];
    end

    function addRv()
        tbRv.Data = [tbRv.Data; {'Material property','1 E1','normal',5}];
    end

    function deleteRv()
        sl = tbRv.Selection; if isempty(sl), status.Text = 'Select a random input (a cell of its row) first.'; return; end
        tbRv.Data(unique(sl(:,1)),:) = [];
    end

    function exportStudy()
        if ~isfield(S,'study') || isempty(S.study), status.Text = 'Study: run a study first.'; status.FontColor = [0.75 0 0]; return; end
        [f,p] = uiputfile('*.csv','Export study','study.csv'); if isequal(f,0), return; end
        try
            writetable(S.study,fullfile(p,f));
        catch ME
            status.Text = ['Warning: study not saved, cannot write ' fullfile(p,f) ' (' ME.message ')']; status.FontColor = [0.75 0 0]; return
        end
        status.Text = ['Study table saved to ' fullfile(p,f)]; status.FontColor = [0 0.5 0];
    end

    function computeFreeEdge()
        % free-edge interlaminar stresses (roadmap E6): strip of half width b under the applied Nx and the environment
        if isempty(S.R) || S.bad, txFE.Value = {'Run the laminate analysis first (Analyze).'}; return; end
        R = S.R; n = numel(S.L.t); h = R.h; Nx = R.loads(1);
        if numel(ddFI.ItemsData) ~= n - 1 || ~all(ddFI.ItemsData > 0)
            ddFI.Items = arrayfun(@(k) sprintf('%d: plies %d/%d, z = %.3g mm',k,k,k + 1,R.z(k + 1)),1:n - 1,'UniformOutput',false); ddFI.ItemsData = 1:n - 1; ddFI.Value = round(n/2);
        end
        k = ddFI.Value; o = struct('b',edFB.Value*h);
        try
            F = freeEdge(S.M,S.L,Nx,S.H,o); Ft = []; if S.H.on, Ft = freeEdge(S.M,S.L,0,S.H,o); end
        catch ME
            txFE.Value = {['Free-edge model failed: ' ME.message]}; return
        end
        ax = axFE2; cla(ax); hold(ax,'on'); d = (F.b - F.y)/h; w = d <= 2;           % two laminate thicknesses from the edge y = +b
        plot(ax,d(w),F.sz(w,k),'-','LineWidth',1.6,'DisplayName','\sigma_z'); plot(ax,d(w),F.txz(w,k),'-','LineWidth',1.6,'DisplayName','\tau_{xz}');
        plot(ax,d(w),F.tyz(w,k),'-','LineWidth',1.6,'DisplayName','\tau_{yz}'); xline(ax,F.h0/h,'k:','averaging length','HandleVisibility','off');
        xlabel(ax,'distance from the free edge / laminate thickness'); ylabel(ax,'stress [MPa]'); legend(ax,'Location','northeast'); grid(ax,'on'); box(ax,'on'); hold(ax,'off');
        title(ax,sprintf('Interface %d (plies %d/%d): interlaminar stresses near the free edge',k,k,k + 1));
        txFE.Value = freeEdgeText(F,Ft,R,k,Nx,h,d);
    end

    function L = freeEdgeText(F,Ft,R,k,Nx,h,d)
        % report lines of the free-edge model at interface k: averaged stresses, delamination onset, ratios (computeFreeEdge)
        av = @(v) sum(v(d <= F.h0/h).*F.dy(d <= F.h0/h))/sum(F.dy(d <= F.h0/h)); i1 = S.L.mat(k); i2 = S.L.mat(k + 1);
        Zt = min(R.Me.Zt([i1 i2])); IL = min(R.Me.ILSS([i1 i2])); szT = 0; if ~isempty(Ft), szT = Ft.szAvg(k); end
        L = {sprintf('FREE EDGE (quasi-3-D strip, half width %.3g mm, Nx = %.4g N/mm%s): interface %d, averaged over %.3g mm (one ply, Kim and Soni) from the edge:', ...
            F.b,Nx,ternary(S.H.on,', with the environment',''),k,F.h0), ...
            sprintf('  sz = %.4g MPa, txz = %.4g MPa, tyz = %.4g MPa; far from the edge the ply stresses are those of lamination theory.',F.szAvg(k),av(F.txz(:,k)),av(F.tyz(:,k)))};
        szM = F.szAvg(k) - szT;
        if Nx ~= 0 && szM > 0, L{end+1} = sprintf('  delamination onset by sz (average-stress criterion, Zt = %.3g MPa): at %.3g x the applied Nx (environment held).',Zt,(Zt - szT)/szM);
        else, L{end+1} = '  sz is compressive (or no load) here: no delamination onset by sz; check the shear ratios.'; end
        L{end+1} = sprintf('  ratios at the applied load: sz/Zt = %.3g, shear/ILSS = %.3g. The stress AT the edge is singular (mesh dependent) and is not quoted.',F.szAvg(k)/Zt,hypot(av(F.txz(:,k)),av(F.tyz(:,k)))/IL);
        L{end+1} = '  CHECKED: equilibrium and lamination-theory far field (Pipes, Pagano 1970); onset of [+-30/90]s, [0/+-45/90]s within 20 % of Kim and Soni 1984. Thicker laminates: onset predicted too low.';
    end

    function drawHygro3()
        % bottom-left plot of the temperature & humidity tab: residual stress per ply OR failure-mechanism
        % indices (applied load + environment) versus temperature / moisture
        if isempty(S.R), return; end
        Hc = S.H; Mt = S.M; Lt = S.L; Fc = S.F; n = numel(Lt.t); ax = axH3; cla(ax); hold(ax,'on');
        v = ddHyg.Value;
        if v >= 4                                              % moisture diffusion (roadmap E5 stage B)
            h3Moisture(ax,Hc,v); return
        end
        if v == 1
            h3Residual(ax,Hc,n); return
        end
        ids = [1 2 3 4 5 7]; ids = ids(Fc.mech.on(ids)); mn = mechNames(); cols = lines(7);
        if isempty(ids)
            text(ax,0.5,0.5,'Switch on at least one failure mechanism (Failure settings tab)', ...
                'Units','normalized','HorizontalAlignment','center');
            ax.XTick = []; ax.YTick = []; title(ax,'Failure mechanism indices'); box(ax,'on'); hold(ax,'off'); return
        end
        ax.XTickMode = 'auto'; ax.YTickMode = 'auto';
        [xs,idx] = h3Sweep(Hc,Mt,Lt,Fc,v);
        h3MechPlot(ax,Hc,xs,idx,ids,mn,cols,v);
    end

    function drawStiffness()
        psi = 0:5:180; n = numel(psi);
        Ex = zeros(1,n); Exf = Ex; Gx = Ex; nx = Ex;
        for q = 1:n
            Ri = cltAnalyze(S.M,S.L,zeros(6,1),-psi(q),S.H);   % direction psi <=> rotate laminate by -psi
            Ex(q) = Ri.Ex/1e3; Exf(q) = Ri.Exf/1e3; Gx(q) = Ri.Gxy/1e3; nx(q) = Ri.nuxy;
        end
        ax = axE; cE = lines(4);
        yyaxis(ax,'left'); cla(ax); yyaxis(ax,'right'); cla(ax); yyaxis(ax,'left'); hold(ax,'on');
        plot(ax,psi,Ex,'-','Color',cE(1,:),'LineWidth',1.8,'DisplayName','E membrane [GPa]');
        plot(ax,psi,Exf,'--','Color',cE(2,:),'LineWidth',1.8,'DisplayName','E flexural [GPa]');
        plot(ax,psi,Gx,'-','Color',cE(3,:),'LineWidth',1.8,'DisplayName','G membrane [GPa]');
        ylabel(ax,'Modulus [GPa]'); ylim(ax,anchoredLimits([Ex Exf Gx],0));
        yyaxis(ax,'right'); hold(ax,'on');
        plot(ax,psi,nx,':','Color',cE(4,:),'LineWidth',2,'DisplayName','Poisson ratio nu_xy [-] (right axis)');
        ylabel(ax,'Poisson ratio [-]'); ylim(ax,[min(0,1.1*min(nx)) max(0.5,1.1*max(nx))]);
        try, ax.YAxis(1).Color = [0 0 0]; ax.YAxis(2).Color = cE(4,:); catch, end %#ok<NOCOMMA>
        yyaxis(ax,'left');
        xlabel(ax,'Direction from the laminate x-axis [deg]'); grid(ax,'on'); box(ax,'on'); xlim(ax,[0 180]);
        title(ax,'Effective laminate constants vs. direction'); styleLegend(ax,4); hold(ax,'off');

        ax = axP; cla(ax); hold(ax,'on');
        p2 = [psi psi+180]; E2 = [Ex Ex]; E3 = [Exf Exf]; lm = 1.1*max([E2 E3]);
        plot(ax,E2.*cosd(p2),E2.*sind(p2),'-','Color',cE(1,:),'LineWidth',2,'DisplayName','E membrane');
        plot(ax,E3.*cosd(p2),E3.*sind(p2),'--','Color',cE(2,:),'LineWidth',1.6,'DisplayName','E flexural');
        plot(ax,[0 lm],[0 0],'k:','HandleVisibility','off'); plot(ax,[0 0],[0 lm],'k:','HandleVisibility','off');
        axis(ax,'equal'); grid(ax,'on'); box(ax,'on');
        xlabel(ax,'E along x [GPa]'); ylabel(ax,'E along y [GPa]');
        title(ax,'Directional Young''s modulus'); styleLegend(ax,2); hold(ax,'off');

        Rk = S.R;
        tblK.Data = {'Ex membrane [GPa]',round(Rk.Ex/1e3,3); 'Ey membrane [GPa]',round(Rk.Ey/1e3,3); ...
            'Gxy membrane [GPa]',round(Rk.Gxy/1e3,3); 'nu_xy [-]',round(Rk.nuxy,4); 'nu_yx [-]',round(Rk.nuyx,4); ...
            'Ex flexural [GPa]',round(Rk.Exf/1e3,3); 'Ey flexural [GPa]',round(Rk.Eyf/1e3,3); ...
            'Gxy flexural [GPa]',round(Rk.Gxyf/1e3,3); 'nu_xy flexural [-]',round(Rk.nuxyf,4); ...
            'alpha_x [1e-6/K]',round(1e6*Rk.alphaLam(1),3); 'alpha_y [1e-6/K]',round(1e6*Rk.alphaLam(2),3); ...
            'Thickness h [mm]',round(Rk.h,4)};
    end

%% ------------------------------------------------------------ plate & constraints
    function xy = edgeXY(ri)
        A = edA.Value; B = edB.Value;
        E = [0 0 0 B; A 0 A B; 0 0 A 0; 0 B A B];
        if cbQuad.Value, C_ = quadCorners(); E = [C_(1,:) C_(4,:); C_(2,:) C_(3,:); C_(1,:) C_(2,:); C_(4,:) C_(3,:)]; end
        xy = E(ri,:);
    end

    function C = quadCorners()
        % corner coordinates of the four-sided outline (corner 1 at the origin)
        C = [0 0; edQ2x.Value edQ2y.Value; edQ3x.Value edQ3y.Value; edQ4x.Value edQ4y.Value];
    end

    function o = orientG(xy)
        % edge orientation for the support flags: inclined edges of a quadrilateral use the edge frame (flags of a horizontal edge)
        o = orientOf(xy);
        if o == 'p' && (cbQuad.Value || cbTri.Value) && hypot(xy(3) - xy(1),xy(4) - xy(2)) > 1e-9, o = 'h'; end
    end

    function ri = matchEdgeG(xy,A,B)
        if ~cbQuad.Value, ri = matchEdge(xy,A,B); return; end
        ri = 5;
        for k_ = 1:4
            e_ = edgeXY(k_); tl_ = 1e-9*max(1,max(abs(e_)));
            if all(abs(xy - e_) < tl_) || all(abs(xy([3 4 1 2]) - e_) < tl_), ri = k_; return; end
        end
    end

    function rowC = makeCRow(type,region,xy,fl)
        rowC = {true,type,region,xy(1),xy(2),xy(3),xy(4),logical(fl(1)),logical(fl(2)), ...
            logical(fl(3)),logical(fl(4)),logical(fl(5))};
    end

    function addEdgeC()
        dc = tblC.Data;
        xy = edgeXY(1);
        dc(end+1,:) = makeCRow(ctypes{1},cregions{1},xy,typeFlags(ctypes{1},orientG(xy)));
        tblC.Data = dc; invalidatePlate();
    end

    function addPointC()
        dc = tblC.Data; xy = [edA.Value/2 edB.Value/2 edA.Value/2 edB.Value/2];
        dc(end+1,:) = makeCRow(ctypes{2},cregions{5},xy,typeFlags(ctypes{2},'p'));
        tblC.Data = dc; invalidatePlate();
    end

    function dupC()
        dc = tblC.Data;
        if isempty(S.selC), uialert(fig,'Select constraint row(s) first.','Duplicate'); return; end
        tblC.Data = [dc; dc(S.selC,:)]; invalidatePlate();
    end

    function clearC()
        tblC.Data = cell(0,12); S.selC = []; invalidatePlate();
    end

    function applyPreset(k)
        dc = cell(0,12); a_ = edA.Value; b_ = edB.Value;
        edge = @(ty,ri) makeCRow(ctypes{ty},cregions{ri},edgeXY(ri),typeFlags(ctypes{ty},orientG(edgeXY(ri))));
        pnt  = @(ty,x,y) makeCRow(ctypes{ty},cregions{5},[x y x y],typeFlags(ctypes{ty},'p'));
        eds_ = {[1 1; 1 2; 1 3; 1 4],[3 1; 3 2; 3 3; 3 4],[4 1],[1 1; 1 2],[3 1; 1 2]};   % presets 1-5: rows [constraint type, edge]
        if k == 6
            for xx = [0 a_], for yy = [0 b_], dc(end+1,:) = pnt(2,xx,yy); end, end %#ok<AGROW>
        elseif k >= 1 && k <= 5
            for j_ = 1:size(eds_{k},1), dc(end+1,:) = edge(eds_{k}(j_,1),eds_{k}(j_,2)); end %#ok<AGROW>
        end
        tblC.Data = dc; S.selC = []; invalidatePlate();
    end

    function onTriToggle()
        % the free outline (roadmap X51) excludes the four-sided plate and the exact hole mesh
        if cbTri.Value, cbQuad.Value = false; cbMap.Value = false; end
        onGeoChange();
    end

    function triVertex(k)
        % add a vertex (midway on the closing edge, to be edited: no zero-length edge) or delete the last vertex (at least three stay)
        d_ = tblOut.Data;
        if k > 0 && ~isempty(d_), d_(end+1,:) = num2cell((cell2mat(d_(end,:)) + cell2mat(d_(1,:)))/2); elseif size(d_,1) > 3, d_(end,:) = []; end
        tblOut.Data = d_; onGeoChange();
    end

    function triNewOutline()
        % start a free outline from scratch (roadmap X60): empty table, click mode 'add outline vertex'; at least three vertices before SOLVE PLATE
        cbTri.Value = true; cbQuad.Value = false;                   % the free outline is on (onGeoChange switches the other meshes off)
        tblOut.Data = cell(0,2); ddMode.Value = 6; onGeoChange();
        plStatus.Text = 'New outline: click the vertices on the plate view in order (at least three; the outline closes by itself).'; plStatus.FontColor = [0.25 0.25 0.25];
    end

    function triDragStart(x,y)
        % move an outline vertex (roadmap X60): the nearest vertex is picked at the press and placed where the mouse is released
        if ~cbTri.Value || isempty(tblOut.Data), return; end
        C_ = cell2mat(tblOut.Data); [~,S.dragV] = min(hypot(C_(:,1) - x,C_(:,2) - y)); fig.WindowButtonUpFcn = @(~,evt) triDragEnd(evt);
    end

    function triDragEnd(evt)
        % release after triDragStart: the picked vertex moves to the release point (a struct event: scripted release, runGuiTest)
        cp = axPl.CurrentPoint; if isstruct(evt) && isfield(evt,'IntersectionPoint'), cp = evt.IntersectionPoint; end
        fig.WindowButtonUpFcn = ''; if ~isfield(S,'dragV') || isempty(S.dragV), return; end
        d_ = tblOut.Data; d_(S.dragV,:) = num2cell(max(cp(1,1:2),0)); S.dragV = []; tblOut.Data = d_; onGeoChange();
    end

    function triClickVertex(x,y)
        % click-to-draw (roadmap X59): the click becomes the next vertex of the free outline, after the last row (Delete last vertex undoes it)
        if ~cbTri.Value, plStatus.Text = 'Add outline vertex: switch the free outline on first (Geometry & mesh).'; plStatus.FontColor = [0.75 0 0]; return; end
        d_ = tblOut.Data; p_ = max([x y],0);                       % the outline lies in x, y >= 0 (its bounding box is a, b)
        if ~isempty(d_) && any(all(abs(cell2mat(d_([1 end],:)) - p_) < 1e-9,2)), return; end   % no zero-length edge (an emptied outline: the first click)
        tblOut.Data = [d_; num2cell(p_)]; onGeoChange();
    end

    function m_ = triPreviewMesh()
        % triangle mesh of the free outline as SOLVE PLATE will build it (preview, snapping point constraints to a node)
        g_ = readGeometry(); m_ = plateTriOutlineMesh(g_.outline,g_.cut,g_.tri);
    end

    function A_ = triArea()
        % area of the free outline polygon [mm^2] (for the element count of the mesh summary; holes not subtracted)
        A_ = 0; try, C_ = cell2mat(tblOut.Data); A_ = polyarea(C_(:,1),C_(:,2)); catch, end
    end

    function C = triOutline()
        % vertices of the free outline [x y] (a negative coordinate is an error: the plate lies in x, y >= 0)
        C = cell2mat(tblOut.Data);
        if any(~isfinite(C(:))) || any(C(:) < 0), error('Free outline: the vertices need x, y >= 0 (finite numbers).'); end
    end

    function onGeoChange()
        if cbQuad.Value || cbMap.Value, cbTri.Value = false; end    % the four-sided plate or the exact mesh was switched on
        syncOutlineSize();
        syncEdgeConstraints();
        invalidatePlate();
        updateMeshInfo();
    end

    function syncOutlineSize()
        % a, b follow the outline's bounding box while the four-sided plate or the free outline is on, and come back when it is off (onGeoChange)
        if cbQuad.Value || cbTri.Value                               % four-sided or free outline: a, b = bounding box; the mapped hole mesh is off
            if cbMap.Value, cbMap.Value = false; end
            if isempty(S.rectAB), S.rectAB = [edA.Value edB.Value]; end   % remember the rectangle, restored when the outline is switched off
            if cbQuad.Value, C_ = quadCorners(); else, C_ = reshape(cell2mat(tblOut.Data),[],2); end   % 0 x 2 when emptied (New outline, X60)
            edA.Value = max([1; C_(:,1)]); edB.Value = max([1; C_(:,2)]); edA.Enable = 'off'; edB.Enable = 'off';   % an emptied outline (New outline) keeps 1 x 1
        else
            edA.Enable = 'on'; edB.Enable = 'on';
            if ~isempty(S.rectAB), edA.Value = S.rectAB(1); edB.Value = S.rectAB(2); S.rectAB = []; end
        end
    end

    function syncEdgeConstraints()
        % edge constraints follow the plate edges: coordinates, and the DOF flags in the edge frame (onGeoChange)
        dc = tblC.Data;
        for r = 1:size(dc,1)
            ri = find(strcmp(cregions,dc{r,3}),1);
            if ri <= 4
                dc(r,4:7) = num2cell(edgeXY(ri));
                if ~strcmp(dc{r,2},ctypes{end}), dc(r,8:12) = num2cell(typeFlags(dc{r,2},orientG(edgeXY(ri)))); end   % flags follow the edge orientation
            end
        end
        tblC.Data = dc;
    end

    function onEditC(~,ev)
        r = ev.Indices(1); c = ev.Indices(2); dc = tblC.Data;
        A = edA.Value; B = edB.Value;
        if c == 3
            ri = find(strcmp(cregions,dc{r,3}),1);
            if ri <= 4, dc(r,4:7) = num2cell(edgeXY(ri)); end
        end
        if c >= 4 && c <= 7
            xy = cell2mat(dc(r,4:7)); dc{r,3} = cregions{matchEdgeG(xy,A,B)};
        end
        if any(c == 2:7) && ~strcmp(dc{r,2},ctypes{end})
            dc(r,8:12) = num2cell(typeFlags(dc{r,2},orientG(cell2mat(dc(r,4:7)))));
        end
        if c >= 8 && c <= 12, dc{r,2} = ctypes{end}; end
        tblC.Data = dc; invalidatePlate();
    end

    function onSelC(~,ev)
        setSel('selC',ev); refreshPlatePlots();
    end

    function addCutout(shape)
        dcu = tblCut.Data; A = edA.Value; B = edB.Value;
        if shape == 1
            dcu(end+1,:) = {true,cutShapes{1},A/3,B/3,2*A/3,2*B/3};
        else
            dcu(end+1,:) = {true,cutShapes{2},A/2,B/2,min(A,B)/6,0};
        end
        tblCut.Data = dcu; invalidatePlate();
    end

    function onEditCut(~,ev)
        % changing the shape to a V-notch places it on the chosen edge: the same depth when it already was a notch, otherwise a default one
        if ev.Indices(2) == 2 && startsWith(ev.NewData,'V-notch') && notchEdge(ev.NewData) > 0
            r = ev.Indices(1); dcu = tblCut.Data; A = edA.Value; B = edB.Value; ed = notchEdge(ev.NewData); depth = 0.2*A;
            if startsWith(ev.PreviousData,'V-notch')
                dE = [dcu{r,4} A - dcu{r,3} B - dcu{r,4} dcu{r,3}]; oldEd = notchEdge(ev.PreviousData);
                if oldEd <= 0, depth = min(dE); else, depth = dE(oldEd); end   % 0 nearest edge, < 0 outline edge (X60)
            else
                dcu{r,5} = 60; dcu{r,6} = 0.01*A;
            end
            depth = min(depth,0.8*[B A B A]*(1:4 == ed)');              % stays inside the plate along the new direction
            roots = [A/2 depth; A - depth B/2; A/2 B - depth; depth B/2];
            dcu{r,3} = roots(ed,1); dcu{r,4} = roots(ed,2); tblCut.Data = dcu;
        end
        invalidatePlate();
    end

    function ed = notchEdge(shape)
        % edge code of plateNotchOutline: 1 bottom, 2 right, 3 top, 4 left, 0 nearest
        ed = sum((1:4).*strcmp(shape,{'V-notch bottom','V-notch right','V-notch top','V-notch left'})) - sum((1:8).*strcmp(shape,compose('V-notch on outline edge %d',1:8)));   % -k: outline edge k (X60)
    end

    function cutPreset()
        k = ddCutPre.Value; A = edA.Value; B = edB.Value; dcu = cell(0,6);
        switch k
            case 1, dcu(end+1,:) = {true,cutShapes{1},A/2,B/2,A,B};                    % top-right quarter removed
            case 2, dcu(end+1,:) = {true,cutShapes{1},0.35*A,0.35*B,0.65*A,0.65*B};
            case 3, dcu(end+1,:) = {true,cutShapes{2},A/2,B/2,min(A,B)/5,0};
            case 4, dcu(end+1,:) = {true,cutShapes{1},0,0.4*B,0.2*A,0.6*B};
            case 5, dcu(end+1,:) = {true,cutShapes{4},0.2*A,B/2,60,0.01*A};            % root point, opening angle, root radius
        end
        ddCutPre.Value = 0;
        if k > 0, tblCut.Data = dcu; invalidatePlate(); end
    end

    function addPointLoad()
        dp = tblP.Data; dp(end+1,:) = {edA.Value/2,edB.Value/2,0,0,100,0,0};
        tblP.Data = dp; invalidatePlate();
    end

    function [v,kind,sm] = probeField()
        % displayed static field as numbers for plateProbe ([] for eigen mode shapes or before a solve)
        v = []; kind = ''; sm = false; f = ddField.Value;
        if isempty(S.plt) || f == 22, return; end
        Res = S.plt;
        if f <= 5, flds = {Res.w,Res.u,Res.v,Res.bx,Res.by}; v = flds{f}; kind = 'node';
        else, v = elemField(f); kind = 'elem'; sm = isfield(Res,'quad') && Res.quad; end
        if sm, v = plateSPR(Res.mesh,reshape(v,[],1)); kind = 'node'; end   % general mesh: smoothed nodal values (patch recovery, roadmap X58)
    end

    function probeAt(x,y)
        [v,kind,sm] = probeField();
        if isempty(v), return; end
        if isfield(S.plt,'quad') && S.plt.quad, o = plateProbeQ(S.plt,v,kind,[x y]); else, o = plateProbe(S.plt,v,kind,[x y]); end
        info = plateFieldInfo(ddField.Value);
        if isnan(o.v)
            plStatus.Text = sprintf('Probe at (%.4g, %.4g): no value (cutout, outside, or not defined there).',x,y);
        else
            hw = {'interpolated nodal value','smoothed value: patch recovery of the element values, interpolated'}; how = hw{1 + sm};
            if strcmp(kind,'elem'), how = sprintf('value of element %d (centroid value)',o.elem); end
            plStatus.Text = sprintf('Probe at (%.4g, %.4g): %s = %.5g %s  [%s]',x,y,info.name,o.v,info.unit,how);
        end
        if isfield(S,'probeH') && ~isempty(S.probeH) && isgraphics(S.probeH), delete(S.probeH); end
        hold(axPl,'on'); S.probeH = plot(axPl,x,y,'k+','MarkerSize',12,'LineWidth',1.5); hold(axPl,'off');   % hold on: plot() would clear the map
    end

    function plotAlongPath()
        [v,kind,sm] = probeField();
        if isempty(v), uialert(fig,'Solve the plate first (static result field; eigen mode shapes are not supported).','Path plot'); return; end
        p1 = [edPx1.Value edPy1.Value]; p2 = [edPx2.Value edPy2.Value];
        if norm(p2 - p1) == 0, uialert(fig,'The two path points are identical.','Path plot'); return; end
        if isfield(S.plt,'quad') && S.plt.quad, o = plateProbeQ(S.plt,v,kind,p1,p2,201); else, o = plateProbe(S.plt,v,kind,p1,p2,201); end
        info = plateFieldInfo(ddField.Value);
        fh = figure('Name','Field along path','NumberTitle','off','Position',figPos(820,460));
        ax = axes(fh); plot(ax,o.s,o.v,'b-','LineWidth',1.5); grid(ax,'on');
        xlabel(ax,sprintf('distance along the path from (%.4g, %.4g) to (%.4g, %.4g) [mm]',p1,p2));
        ylabel(ax,sprintf('%s [%s]',info.name,info.unit));
        tt_ = fieldTitle(ddField.Value); if strcmp(kind,'elem'), tt_ = [tt_ '  (element centroid values: staircase)']; end
        if sm, tt_ = [tt_ '  (smoothed: patch recovery)']; end
        title(ax,tt_,'Interpreter','none');
        if all(isnan(o.v)), text(ax,0.5,0.5,'path outside the plate or inside a cutout','Units','normalized','HorizontalAlignment','center'); end
        fh.UserData = o;
    end

    function onPlateClick(evt)
        cp = axPl.CurrentPoint; if nargin > 0 && isstruct(evt) && isfield(evt,'IntersectionPoint'), cp = evt.IntersectionPoint; end   % a struct: scripted click (runGuiTest)
        x = cp(1,1); y = cp(1,2); A = edA.Value; B = edB.Value; mode = ddMode.Value;
        if mode == 6, triClickVertex(x,y); return; end              % also outside the outline: the outline grows
        if mode == 7, triDragStart(x,y); return; end                % move a vertex: picked here, placed at the release (X60)
        if ~clickOnPlate(x,y,A,B), return; end
        if mode == 1, probeAt(x,y); return; end
        if mode == 5, queryAt(x,y); return; end
        [x,y] = clickSnap(x,y,mode);
        clickEdit(x,y,mode,A,B);
        invalidatePlate();
    end

    function invalidatePlate()
        S.plt = []; S.rec = []; S.queryLines = {}; S.adapt = []; S.meshWhy = {}; clearEigen();
        txtPl.Value = {'Model changed - press SOLVE PLATE.'};
        plStatus.Text = 'Model changed - press SOLVE PLATE.'; plStatus.FontColor = [0 0 0];
        updateMeshInfo(); refreshPlatePlots(); drawDeformed();
    end

    function clearEigen()
        S.eig = [];
        if ddField.Value == 22, ddField.Value = 1; end
        ddEig.ItemsData = []; ddEig.Items = {'(run Natural frequencies or Buckling first)'}; ddEig.ItemsData = 1; ddEig.Enable = 'off';
    end

    function plateAfterAnalysis()
        % called after every laminate analysis: keep the plate solution if the stiffness is unchanged
        fillLayerDropdown(ddPly,'Critical ply (per element)');
        if ~isempty(S.plt) && isequal(plateSignature(),S.plt.sig)
            if ~isempty(S.eig) && strcmp(S.eig.kind,'modal') && ~isequal(plateInertia(S.R,S.L,S.M),S.eig.I), clearEigen(); end   % same stiffness, other density: the frequencies changed
            recoverPlate();
            ffKey = {S.F,S.R.Me,hygroNM()};                       % only these change the failure load; a large-deflection result replays every load step
            if ~isfield(S,'ffKey') || ~isequaln(ffKey,S.ffKey), S.ff = plateFailureLoad(S.plt,S.rec,S.R,S.L,S.F,hygroNM()); S.ffKey = ffKey; end
            refreshPlatePlots(); drawDeformed(); showPlateText();
        else
            invalidatePlate();
        end
    end

    function sg = plateSignature()
        sg = [S.R.ABD(:); hygroNM(); reshape(shearStiffness(S.R,S.L,shearK()),[],1); shearSig()];
    end

    function NM = hygroNM()
        NM = zeros(6,1);
        if cbPHT.Value && S.R.H.on, NM = S.R.ABD*[S.R.eps0h; S.R.kaph]; end
    end

    function recoverPlate()
        S.rec = plateRecover(S.plt,S.R,S.L,S.F,hygroNM());
    end

    function addPatchLoad()
        dq = tblQ.Data; A = edA.Value; B = edB.Value;
        dq(end+1,:) = {true,qtypes{1},'Left',A/3,B/3,2*A/3,2*B/3,0,0,0.002};
        tblQ.Data = dq; invalidatePlate();
    end

    function addEdgeLoad()
        dq = tblQ.Data;
        dq(end+1,:) = {true,qtypes{3},'Right',0,0,0,0,10,0,0};
        tblQ.Data = dq; invalidatePlate();
    end

    function [xs,ys] = gridLines()
        % node lines of the mesh as set in the geometry panel (uniform or graded)
        A = edA.Value; B = edB.Value; nx = round(edNx.Value); ny = round(edNy.Value);
        xs = gradedLines(A,nx,edGr.Value,ddGx.Value); ys = gradedLines(B,ny,edGr.Value,ddGy.Value);
    end

    function s = shearItem(v)
        % saved shear rule: older models store a logical (equilibrium on / off), newer ones the list value
        s = 'k'; if ischar(v), s = v; elseif v, s = 'equilibrium'; end
    end

    function k = shearK()
        k = ddShear.Value; if strcmp(k,'k'), k = 5/6; end
    end

    function Pin = buildPlateInput()
        % assembles the plate input from the section readers; a new capability adds a reader here
        if isempty(S.R), error('Run the laminate analysis first (Analyze).'); end
        if S.bad, error('The laminate inputs have an error (see the status line under the Analyze button): fix it first.'); end
        Pin = mergeStruct(readGeometry(),readSupports());
        Pin = mergeStruct(Pin,readLoads(Pin.a,Pin.b));
        Pin = mergeStruct(Pin,readAnalysis());
        Pin.ABD = S.R.ABD; Pin.As = shearStiffness(S.R,S.L,shearK()); Pin.I = plateInertia(S.R,S.L,S.M);   % laminate
        if ~Pin.mapOn && ~strcmp(ddMesh.Value,'manual'), Pin = gridMeshAdvice(Pin); end   % mesh advisor (roadmap B6)
        ro_ = shearLaws(S.M); if ~isempty(ro_) && any(ro_(:,1) > 0), Pin.sec = struct('R',S.R,'L',S.L,'ro',ro_,'steps',10); end   % nonlinear in-plane shear in the plate (option 7, roadmap E9)
        Pin.order = ddOrder.Value;                        % element order of the quadrilateral meshes (roadmap B5)
        Pin = generalMeshSetup(Pin);
    end

    function Pin = gridMeshAdvice(Pin)
        % mesh advisor on the rectangular grid (roadmap B6): lines from the scenario, then refined to the error target (buildPlateInput)
        [Pin.xs,Pin.ys,S.meshWhy] = plateMeshAdvice(Pin,edGr.Value);
        if strcmp(ddMesh.Value,'error')
            if isempty(S.adapt), [Pa_,S.adapt] = plateMeshAdapt(Pin,edTarget.Value/100); S.adapt.xs = Pa_.xs; S.adapt.ys = Pa_.ys; end   % kept until the model changes
            Pin.xs = S.adapt.xs; Pin.ys = S.adapt.ys; Pin.nx = numel(Pin.xs) - 1; Pin.ny = numel(Pin.ys) - 1;
        end
    end

    function Pin = generalMeshSetup(Pin)
        % scenario rules (X62) or the error-target mesh (roadmap X7 / X53) on the general meshes (buildPlateInput)
        if (Pin.triOn || Pin.quadOn) && strcmp(ddMesh.Value,'scenario'), [Pin,S.meshWhy] = plateScenarioQ(Pin,edGr.Value); end   % scenario rules on the general meshes (X62)
        if Pin.mapOn && strcmp(ddMesh.Value,'error')      % error-target mesh on the general meshes (roadmap X7 / X53): kept until the model changes
            if isempty(S.adapt), [S.adapt.P,ad_] = plateMeshAdaptQ(Pin,edTarget.Value/100); S.adapt.lines = ad_.lines; end
            for mk_ = {'triField','tri','st','map'}, if isfield(S.adapt.P,mk_{1}), Pin.(mk_{1}) = S.adapt.P.(mk_{1}); end, end
        end
    end

    function g = readGeometry()
        % Geometry & mesh tab: plate size, mesh, grading, cutouts
        A = edA.Value; B = edB.Value;
        g.a = A; g.b = B; g.nx = round(edNx.Value); g.ny = round(edNy.Value);
        g.xs = []; g.ys = [];                          % empty = uniform mesh
        if ~strcmp(ddGx.Value,'uniform'), g.xs = gradedLines(A,g.nx,edGr.Value,ddGx.Value); end
        if ~strcmp(ddGy.Value,'uniform'), g.ys = gradedLines(B,g.ny,edGr.Value,ddGy.Value); end
        g.cut = zeros(0,6); dcu = tblCut.Data;
        for r = 1:size(dcu,1)
            if ~dcu{r,1}, continue; end
            v = cell2mat(dcu(r,3:6));
            if strcmp(dcu{r,2},cutShapes{1}), g.cut(end+1,:) = [1 v 0]; elseif startsWith(dcu{r,2},'V-notch'), g.cut(end+1,:) = [3 v notchEdge(dcu{r,2})]; else, g.cut(end+1,:) = [2 v(1) v(2) v(3) 0 0]; end
        end
        g.mapOn = logical(cbMap.Value); g.map = [round(edMn1.Value) round(edMn2.Value) round(edMnr.Value) edMgr.Value];   % mapped hole mesh (roadmap B3)
        g.quadOn = logical(cbQuad.Value);                          % four-sided outline (roadmap B2): mapOn also true, so the quadrilateral-result paths are used
        if g.quadOn, g.mapOn = true; g.corners = quadCorners(); g.map = [g.nx g.ny]; end
        g.triOn = logical(cbTri.Value);                            % free outline on a triangle mesh (roadmap X51): also mapOn, for the same reason
        if g.triOn, g.mapOn = true; g.outline = triOutline(); g.tri = [edTriH.Value ddTri.Value]; end
    end

    function s = readSupports()
        % Supports tab: constraint table -> constraint segments with DOF flags
        dc = tblC.Data; s.cons = struct('x1',{},'y1',{},'x2',{},'y2',{},'dof',{},'row',{});
        for r = 1:size(dc,1)
            if ~dc{r,1}, continue; end
            fl = logical(cell2mat(dc(r,8:12)));
            if ~any(fl), continue; end
            xy = cell2mat(dc(r,4:7));
            cr_ = struct('x1',xy(1),'y1',xy(2),'x2',xy(3),'y2',xy(4),'dof',fl,'row',r);
            if cbQuad.Value || cbTri.Value                         % inclined edge: flags are in the edge frame (see plateSolveQ)
                tg_ = [];
                if strcmp(orientOf(xy),'p') && hypot(xy(3) - xy(1),xy(4) - xy(2)) > 1e-9, tg_ = [xy(3) - xy(1) xy(4) - xy(2)]/hypot(xy(3) - xy(1),xy(4) - xy(2)); end
                cr_.tang = tg_;
                if isempty(s.cons), s.cons = repmat(cr_,1,0); end
            end
            s.cons(end+1) = cr_;
        end
    end

    function l = readLoads(A,B)
        % Loads tab: pressure, point loads, patch and edge line loads, hygrothermal resultants
        dp = tblP.Data;
        if isempty(dp), l.pts = zeros(0,7); else, l.pts = cell2mat(dp); end
        if edP.Value ~= 0, l.press = [edP.Value 0 0 A B]; else, l.press = zeros(0,5); end
        l.ipatch = zeros(0,6); l.lines = zeros(0,6);
        dq = tblQ.Data;
        for r = 1:size(dq,1)
            if ~dq{r,1}, continue; end
            v = cell2mat(dq(r,4:10)); ty = dq{r,2};
            rect = [min(v(1),v(3)) min(v(2),v(4)) max(v(1),v(3)) max(v(2),v(4))];
            if startsWith(ty,'Pressure')
                l.press(end+1,:) = [v(7) rect];
            elseif startsWith(ty,'In-plane')
                l.ipatch(end+1,:) = [v(5) v(6) rect];
            else
                ed = find(strcmp({'Left','Right','Bottom','Top'},dq{r,3}),1);
                l.lines(end+1,:) = [ed v(1) v(3) v(5) v(6) v(7)];
            end
        end
        l.NM = hygroNM();
    end

    function an = readAnalysis()
        % Analysis tab: solver options
        an.stab = cbStab.Value;
        an.nlin = struct('on',logical(cbNL.Value),'steps',round(edNLsteps.Value),'tol',1e-6,'maxit',30,'imp',edNLimp.Value*cbNL.Value,'green',logical(cbGreen.Value));   % large-deflection analysis
        an.theory = ddTheory.Value;                                  % plate theory (roadmap D5); the solvers refuse RZT where it is not available
        if strcmp(an.theory,'rzt'), an.rzt = rztStiffness(S.R,S.L); end
    end

    function updateMeshInfo()
        % one-line mesh summary under the mesh controls (element count, DOF, element sizes, aspect ratio)
        auto_ = ~strcmp(ddMesh.Value,'manual'); grid_ = ~cbQuad.Value && ~cbMap.Value && ~cbTri.Value;
        edTarget.Enable = strcmp(ddMesh.Value,'error');
        ddGx.Enable = ~(auto_ && grid_); ddGy.Enable = ddGx.Enable;
        t_ = specialMeshText(auto_,grid_);
        if ~isempty(t_), lblMesh.Text = t_; lblMesh.FontColor = [0.25 0.25 0.25]; return; end
        [xs,ys] = gridLines(); nx = numel(xs) - 1; ny = numel(ys) - 1; dxv = diff(xs); dyv = diff(ys);
        ar = max(max(dxv)/min(dyv),max(dyv)/min(dxv));
        t = sprintf('%d x %d = %d elements, %d DOF | element size x %.3g..%.3g mm, y %.3g..%.3g mm | max aspect ratio %.1f', ...
            nx,ny,nx*ny,5*(nx+1)*(ny+1),min(dxv),max(dxv),min(dyv),max(dyv),ar);
        if ar > 5
            t = [t ' - slender elements: refine or reduce the grading'];
            lblMesh.FontColor = [0.75 0.3 0];
        else
            lblMesh.FontColor = [0.25 0.25 0.25];
        end
        lblMesh.Text = t;
    end

    function t_ = specialMeshText(auto_,grid_)
        % mesh summary of the auto modes, the free outline, the four-sided plate and the mapped mesh; '' for the manual grid (updateMeshInfo)
        t_ = '';
        if auto_ && grid_
            t_ = sprintf('Auto mesh (%s): the node lines are placed at SOLVE PLATE, starting from %d x %d elements; the report lists them.',ddMesh.Value,round(edNx.Value),round(edNy.Value));
        elseif ~grid_ && strcmp(ddMesh.Value,'error')           % general meshes (roadmap X7 / X53)
            t_ = sprintf('Auto mesh (error target %g %%): the mesh set below is the start mesh; SOLVE PLATE adapts it (the report lists the rounds).',edTarget.Value);
        elseif cbTri.Value                                       % free outline (roadmap X51): the triangle count follows from h at SOLVE PLATE
            t_ = sprintf('Free outline: triangle mesh, element size %g mm, %s (about %d elements; the grid above is not used).',edTriH.Value,ternary(ddTri.Value == 1,'MITC3+','MITC3'),round(2.3*triArea()/edTriH.Value^2));
        elseif cbQuad.Value
            t_ = sprintf('Quadrilateral outline: %d x %d = %d elements, %d DOF (uniform; grading and the grid snap are not used).',round(edNx.Value),round(edNy.Value),round(edNx.Value)*round(edNy.Value),5*(round(edNx.Value) + 1)*(round(edNy.Value) + 1));
        elseif cbMap.Value
            t_ = mappedMeshText();
        end
    end

    function t_ = mappedMeshText()
        % mesh summary of the mapped hole / notch mesh (specialMeshText)
        around_ = 2*(round(edMn1.Value) + round(edMn2.Value)); dcu = tblCut.Data; isN_ = size(dcu,1) == 1 && startsWith(dcu{1,2},'V-notch');
        if isN_, around_ = 2*round(edMn1.Value) + round(edMn2.Value); end
        t_ = sprintf('Mapped mesh: %d elements, %d DOF (the grid above, nx and ny, is not used while the mapped mesh is on).',around_*round(edMnr.Value),5*(around_ + isN_)*(round(edMnr.Value) + 1));
    end

    function Res = plateRun(Pin)
        % the solver of the chosen mesh (static, natural frequencies, buckling): free outline, four-sided plate, exact hole / notch mesh, rectangular grid
        if Pin.triOn, Res = plateSolveTri(Pin); elseif Pin.quadOn, Res = plateSolveSkew(Pin); elseif Pin.mapOn, Res = plateSolveHole(Pin); else, Res = plateSolve(Pin); end
    end

    function tf = isGenMesh(Res)
        % a result on a general mesh (four-sided plate, exact hole / notch mesh, free outline): plateSolveQ fields, nodal vectors
        tf = isfield(Res,'quad') && Res.quad;
    end

    function t = nodalNote(Res)
        % how the element values of a 3D field map reach the nodes: averaged on the rectangular grid, patch recovery (plateSPR) on a general mesh
        nm = {' (nodal average)',' (smoothed: patch recovery)'}; t = nm{1 + (isfield(Res,'quad') && Res.quad)};
    end

    function F = eigFaces(Res)
        % faces of a general mesh for the mode-shape plots ([] on the rectangular grid, where the shapes are grid arrays)
        F = []; if isfield(Res,'quad') && Res.quad, F = Res.mesh.quads; end
    end

    function eigDraw(ax,sc,flat)
        % shape of the chosen eigen mode times sc: filled contours (flat) or a surface on the rectangular grid, a patch on a general mesh
        Eg = S.eig; k = ddEig.Value;
        if ~isempty(Eg.F)
            W = sc*Eg.W(:,k); V = [Eg.X(:) Eg.Y(:) W]; ea = 0.3; if flat, V = V(:,1:2); ea = 0; end
            patch(ax,'Faces',Eg.F,'Vertices',V,'FaceVertexCData',W,'FaceColor','interp','EdgeColor',[.5 .5 .5],'EdgeAlpha',ea);
        elseif flat
            contourf(ax,Eg.X,Eg.Y,Eg.W(:,:,k),20,'LineStyle','none');
        else
            W = sc*Eg.W(:,:,k); surf(ax,Eg.X,Eg.Y,W,W,'EdgeColor',[.5 .5 .5],'EdgeAlpha',0.3);
        end
    end

    function solvePlate()
        try
            Pin = buildPlateInput();
            plStatus.Text = 'Solving...'; drawnow;
            tic; Res = plateRun(Pin); Res.tt = toc;
            Res.sig = [Pin.ABD(:); Pin.NM(:); Pin.As(:); shearSig()];
            S.plt = Res; S.Pin = Pin; recoverPlate(); restr = any(arrayfun(@(c) c.dof(1) || c.dof(2),Pin.cons)); S.resLin = [];
            if Pin.nlin.on                                      % large deflection: also solve linearly to show how wrong the linear result would be
                Pl = Pin; Pl.nlin.on = false; Pl.nlin.imp = 0; S.resLin = plateRun(Pl); S.lin = plateLinearityCheck(S.resLin,S.R.h,restr);
                S.lin.overActual = 100*(max(abs(S.resLin.w(:)))/max(abs(Res.w(:))) - 1);
            else
                S.lin = plateLinearityCheck(Res,S.R.h,restr);
            end
            S.ff = plateFailureLoad(Res,S.rec,S.R,S.L,S.F,hygroNM()); S.ffKey = {S.F,S.R.Me,hygroNM()};   % first-ply failure load (history based for large deflection)
            refreshPlatePlots(); drawDeformed(); showPlateText();
            plStatus.Text = sprintf('Solved in %.2f s (%d DOF).',Res.tt,Res.nd); plStatus.FontColor = [0 0.5 0];
            if isfield(Res,'nl')                                % large-deflection result: say how wrong the linear one would be
                plStatus.Text = sprintf('Solved (large deflection, %d load steps) in %.2f s (%d DOF); the linear solution would be %.0f %% too large.',Res.nl.steps,Res.tt,Res.nd,S.lin.overActual);
            elseif S.lin.level > 0                              % model-form warning: linear theory out of range
                lc = [0.8 0.4 0; 0.75 0 0]; plStatus.Text = [plStatus.Text ' ' S.lin.short]; plStatus.FontColor = lc(S.lin.level,:);
            end
            if S.evBad > 0, plStatus.Text = sprintf('%s  %d result type(s) NOT VALIDATED: see the end of the report.',plStatus.Text,S.evBad); end
        catch ME
            plStatus.Text = ['Warning: ' ME.message]; plStatus.FontColor = [0.75 0 0];
        end
    end

    function runTransient()
        % transient response (roadmap E7; general meshes X59): the plate loads scaled by the chosen history, Newmark average acceleration
        try
            Pin = buildPlateInput(); Pin.analysis = 'transient';
            Pin.trans = struct('hist',ddTrH.Value,'td',edTrTd.Value,'T',edTrT.Value,'dt',edTrDt.Value,'zeta',edTrZ.Value/100,'probe',[]);
            plStatus.Text = 'Transient response: solving...'; drawnow;
            tic; Res = plateRun(Pin); Res.tt = toc; Res.sig = [Pin.ABD(:); Pin.NM(:); Pin.As(:); shearSig()];
            S.plt = Res; S.Pin = Pin; recoverPlate(); S.resLin = []; restr = any(arrayfun(@(c) c.dof(1) || c.dof(2),Pin.cons));
            S.lin = plateLinearityCheck(Res,S.R.h,restr); S.ff = plateFailureLoad(Res,S.rec,S.R,S.L,S.F,hygroNM()); S.ffKey = {S.F,S.R.Me,hygroNM()};
            tr = Res.trans; cla(axTr); plot(axTr,tr.t,tr.wp,'LineWidth',1.4); yline(axTr,tr.wst,'k--','static','LabelHorizontalAlignment','left');
            xline(axTr,tr.tpeak,'r:','peak'); grid(axTr,'on'); title(axTr,'w(t) at the plate centre'); xlabel(axTr,'time [s]'); ylabel(axTr,'w [mm]');
            refreshPlatePlots(); drawDeformed(); showPlateText();
            plStatus.Text = sprintf('Transient response: peak w = %.4g mm at t = %.4g s (%d steps, %.2f s); stresses shown at the peak. Play shows the history.',tr.wpeak,tr.tpeak,numel(tr.t) - 1,Res.tt);
            plStatus.FontColor = [0 0.5 0];
        catch ME
            plStatus.Text = ['Warning: ' ME.message]; plStatus.FontColor = [0.75 0 0];
        end
    end

    function showPlateText()
        Res = S.plt; Rec = S.rec;
        o = S.queryLines;                                         % a node / element query (roadmap C5) stays on top until the model changes
        if isfield(Res,'quad') && Res.quad
            o = [o ptQuadHeader(Res,Rec)];
        else
            o = [o ptGridHeader(Res)];
        end
        o{end+1} = sprintf('Transverse shear stiffness: %s, K11 %.5g, K22 %.5g, K12 %.4g N/mm',ddShear.Items{strcmp(ddShear.ItemsData,ddShear.Value)},S.Pin.As(1,1),S.Pin.As(2,2),S.Pin.As(1,2));
        o = [o ptResponse(Res) ptSecant(Res)];
        [oF,fm,ie,sm,is] = ptFailMax(Rec); o = [o oF];
        o = [o ptFirstPly(Res,Rec,sm,is)];
        o = [o ptFailWarn(fm)];
        [oW,id_] = ptWorst(Rec,ie); o = [o oW];
        o{end+1} = '';
        if isfield(S,'Pin') && ~isempty(S.Pin)                 % accuracy report (roadmap A6)
            o = [o ptAccuracy(Res,Rec,ie,id_)];
        end
        o = [o ptReactions(Res)];
        o = [o ptSandwich(Rec)];
        o = [o ptNotchEvidence(Res,Rec)];
        txtPl.Value = o;
    end

    function v = elemField(code)
        % element field of the plate map / worst list by code: plain recovered fields by table, ply stresses, interface stresses and energy release rates computed
        Rec = S.rec; E = numel(Rec.Nx); k = ddPly.Value; sf = ddSurf.Value;
        fd = struct('c6','Nx','c7','Ny','c8','Nxy','c9','Mx','c10','My','c11','Mxy','c19','FImax','c20','crit','c23','delMax','c27','mechGov');
        cf = sprintf('c%d',code); if isfield(fd,cf), v = Rec.(fd.(cf)); return; end
        switch code
            case {12,13,14,15,16,17}, v = elemPly(Rec,code,k,sf,E);
            case 18
                if k == 0, v = Rec.FImax; else, v = Rec.FIply(:,k); end
            case {24,25,26}, v = elemInterface(Rec,code,E);
            case {28,29}, v = elemEnergy(Rec,code,E);
            case 30, v = elemSecant(E,k);
            otherwise, v = min(Rec.SRmin,10);
        end
    end

    function v = elemPly(Rec,code,k,sf,E)
        % ply stress of the chosen layer (k = 0: critical ply) and surface (elemField)
        if k == 0, ply = Rec.crit; else, ply = k*ones(E,1); end
        lin = sub2ind([E size(Rec.sg1,2)],(1:E)',2*(ply-1)+sf);
        arr = {Rec.sg1,Rec.sg2,Rec.st12,Rec.sgx,Rec.sgy,Rec.stxy};
        a_ = arr{code-11}; v = a_(lin);
    end

    function v = elemInterface(Rec,code,E)
        % interlaminar txz, tyz or sz at the interface with the largest delamination index (elemField)
        if isempty(Rec.txz), v = zeros(E,1);
        else
            lin = sub2ind(size(Rec.txz),(1:E)',Rec.delIf);
            arr = {Rec.txz,Rec.tyz,Rec.sz}; a_ = arr{code-23}; v = a_(lin);
        end
    end

    function v = elemSecant(E,k)
        % shear secant ratio G12s/G12 of the selected layer (k = 0: smallest over the layers); 1 for a linear result (elemField, E9)
        v = ones(E,1); if ~isfield(S.plt,'secant'), return; end
        r = S.plt.secant.ratio; if k == 0, v = min(r,[],2); else, v = r(:,k); end
        v(~S.plt.active(:)) = NaN;
    end

    function o = ptSecant(Res)
        % nonlinear in-plane shear (option 7, roadmap E9): load steps, passes, smallest secant ratio and where (showPlateText)
        o = {}; if ~isfield(Res,'secant'), return; end
        sc = Res.secant; r = sc.ratio; r(~Res.active(:),:) = NaN; [rm,ix] = min(r(:)); [ie,kp] = ind2sub(size(r),ix);
        mE = Res.mesh; if ~isfield(mE,'xcE'), mE.xcE = mE.xc; mE.ycE = mE.yc; end   % general meshes keep the element centres in xc, yc (X44)
        o{end+1} = sprintf(['NONLINEAR IN-PLANE SHEAR (option 7, Ramberg-Osgood, secant moduli per element and ply): %d load steps, at most %d %s per step%s; ' ...
            'smallest secant ratio G12s/G12 = %.3f (layer %d, element %d at x = %.1f, y = %.1f). Proportional loading assumed; natural frequencies and buckling use the initial stiffness.'], ...
            numel(sc.iter),max(sc.iter),ternary(isfield(Res,'nl'),'Newton iterations (with large deflection)','passes'),ternary(sc.converged,'',' (NOT converged at every step)'),rm,kp,ie,mE.xcE(ie),mE.ycE(ie));
    end

    function s = shearSig()
        % the shear laws of option 7 in the plate signature (NaN as -1, so equal laws compare equal); 0 when option 7 is off
        s = shearLaws(S.M); if isempty(s), s = 0; end
        s = s(:); s(isnan(s)) = -1;
    end

    function v = elemEnergy(Rec,code,E)
        % energy release rate G [J/m2] or mode-II share at the governing interface (elemField)
        if isempty(Rec.GI), v = zeros(E,1);
        else
            lin = sub2ind(size(Rec.GI),(1:E)',Rec.delIf); Gt = Rec.GI + Rec.GII;
            if code == 28, a_ = 1e3*Gt; else, a_ = Rec.GII./max(Gt,realmin); end
            v = a_(lin);
        end
    end

    function refreshPlateAll()
        % single entry point used by all view controls: 2D map + 3D height map stay in sync
        refreshPlatePlots(); drawDeformed(); if ~isempty(S.plt) && ~isempty(S.rec), showPlateText(); end   % the worst-element list follows the shown field
    end

    function lim = fieldLimits(code,v)
        % colour / z limits of field "code" according to the colour-scale dropdown (module: plateColorLimits)
        info = plateFieldInfo(code);
        ref = plateGroupRef(code,S.plt,S.rec);
        nmax = max(1,numel(S.L.t)); if code == 27, nmax = 7; end
        lim = plateColorLimits(v(:),info.kind,ddCS.Value,ref,nmax);
    end

    function refreshPlatePlots()
        ax = axPl; cla(ax); try, colorbar(ax,'off'); catch, end %#ok<NOCOMMA>
        A = edA.Value; B = edB.Value; hold(ax,'on');
        if ddField.Value == 22 && ~isempty(S.eig)
            Eg = S.eig; eigDraw(ax,1,true);
            colormap(ax,'jet'); colorbar(ax); title(ax,Eg.titles{ddEig.Value},'Interpreter','none');
        elseif isempty(S.plt)
            ppPreview(ax,A,B);
        else
            [f,v,Res] = ppResult(ax);
            tt_ = ppTitle(f,v,Res);
            title(ax,tt_,'Interpreter','none');
        end
        if cbTri.Value, C_ = reshape(cell2mat(tblOut.Data),[],2); plot(ax,C_([1:end 1:min(1,end)],1),C_([1:end 1:min(1,end)],2),'k-','LineWidth',1.5);
        elseif cbQuad.Value, C_ = quadCorners(); plot(ax,C_([1:4 1],1),C_([1:4 1],2),'k-','LineWidth',1.5); else, plot(ax,[0 A A 0 0],[0 0 B B 0],'k-','LineWidth',1.5); end
        ppCutouts(ax,A,B);
        % distributed loads
        ppDistLoads(ax,A,B);
        % constraints
        ppConstraints(ax,A,B);
        % point loads
        dp = tblP.Data;
        for r = 1:size(dp,1)
            plot(ax,dp{r,1},dp{r,2},'rp','MarkerSize',12,'MarkerFaceColor','y');
            text(ax,dp{r,1},dp{r,2},sprintf('  Fz=%g',dp{r,5}),'FontSize',8,'Color',[.7 0 0]);
        end
        axis(ax,'equal'); xlim(ax,[-0.08*A 1.08*A]); ylim(ax,[-0.1*B 1.1*B]); box(ax,'on');
        xlabel(ax,'x [mm]'); ylabel(ax,'y [mm]');
        hold(ax,'off');
        set(ax.Children,'HitTest','off');
    end

    function runModal()
        try
            Pin = buildPlateInput(); Pin.analysis = 'modal'; Pin.nmodes = max(1,round(edNm.Value));
            if Pin.I(1) <= 0, error('Densities are missing (rho = 0): set rho [kg/m3] in the materials table.'); end
            plStatus.Text = 'Computing natural frequencies...'; drawnow;
            tic; Res = plateRun(Pin); tt = toc; Mo = Res.modal;
            if isempty(Mo.f), error('No elastic modes found (check constraints).'); end
            titles = arrayfun(@(k) sprintf('Mode %d: f = %.2f Hz (%s)',k,Mo.f(k),Mo.type{k}),1:numel(Mo.f),'UniformOutput',false);
            S.eig = struct('kind','modal','X',Res.X,'Y',Res.Y,'W',Mo.W,'titles',{titles},'val',Mo.f, ...
                'nrigid',Mo.nrigid,'tt',tt,'ref',[],'F',eigFaces(Res));
            afterEigen();
        catch ME
            plStatus.Text = ['Warning: ' ME.message]; plStatus.FontColor = [0.75 0 0];
        end
    end

    function runConvergence()
        % mesh-convergence study of the current static model (current mesh = coarsest level)
        try
            if isempty(S.R), error('Run the laminate analysis first (Analyze).'); end
            Pin = buildPlateInput(); PinCmp = Pin; Pin.analysis = 'static';
            plStatus.Text = 'Convergence study running (three meshes)...'; plStatus.FontColor = [0 0 0]; drawnow;
            if Pin.mapOn, cv = plateHoleConvergence(Pin,[1 2 4],S.R,S.L,S.F); else, cv = plateConvergence(Pin,[1 2 4],S.R,S.L,S.F); end
            S.cv = cv; S.cvPin = PinCmp; showConvergence(cv);
            plStatus.Text = sprintf('Convergence study done in %.1f s.',cv.tt); plStatus.FontColor = [0 0.5 0];
        catch ME
            plStatus.Text = ['Convergence study: ' ME.message]; plStatus.FontColor = [0.75 0 0];
            uialert(fig,ME.message,'Convergence study');
        end
    end

    function showConvergence(cv)
        % report in the text area and a two-panel figure (trend, estimated error)
        txtPl.Value = convText(cv); nq = size(cv.val,1);
        fh = figure('Name','Mesh convergence','NumberTitle','off','Position',figPos(900,420));
        tl = tiledlayout(fh,1,2,'TileSpacing','compact'); cols = lines(nq);
        ax1 = nexttile(tl); hold(ax1,'on');
        for k = 1:nq, plot(ax1,cv.h,cv.val(k,:)/cv.val(k,end),'-o','Color',cols(k,:),'LineWidth',1.5,'DisplayName',cv.name{k}); end
        set(ax1,'XScale','log'); grid(ax1,'on'); xlabel(ax1,'mean element size [mm]'); ylabel(ax1,'value / value on the finest mesh');
        title(ax1,'trend with mesh refinement'); legend(ax1,'Location','southwest');
        ax2 = nexttile(tl); hold(ax2,'on'); anyEst = false;
        for k = 1:nq
            if cv.est(k).ok && cv.est(k).err > 0
                er = abs(cv.val(k,:) - cv.est(k).fext)/abs(cv.est(k).fext); er(er == 0) = NaN; anyEst = true;
                plot(ax2,cv.h,er,'-o','Color',cols(k,:),'LineWidth',1.5,'DisplayName',cv.name{k});
            end
        end
        if anyEst
            set(ax2,'XScale','log','YScale','log'); yline(ax2,0.02,'k--','2 %','HandleVisibility','off'); yline(ax2,0.05,'k:','5 %','HandleVisibility','off');
            legend(ax2,'Location','northwest');
        else
            text(ax2,0.5,0.5,'no Richardson estimate (sequences not monotone)','Units','normalized','HorizontalAlignment','center');
        end
        grid(ax2,'on'); xlabel(ax2,'mean element size [mm]'); ylabel(ax2,'estimated relative error'); title(ax2,'Richardson error estimate');
    end

    function o = convText(cv)
        % report lines of the mesh convergence study (showConvergence)
        o = {}; nq = size(cv.val,1);
        o{end+1} = sprintf('MESH CONVERGENCE STUDY (static, element splitting x%s)',strjoin(string(cv.mult),', x'));
        o{end+1} = sprintf('meshes %s | elements %s | DOF %s | solve time %.1f s',strjoin(compose('%dx%d',[cv.nx' cv.ny']),'  '), ...
            mat2str(cv.nel),mat2str(cv.dof),cv.tt);
        o{end+1} = '';
        for k = 1:nq
            e = cv.est(k);
            o{end+1} = sprintf('%s  (%s quantity, target %.0f %%)',cv.name{k},cv.kind{k},100*cv.target(k)); %#ok<AGROW>
            o{end+1} = sprintf('   values on the three meshes: %.6g   %.6g   %.6g',cv.val(k,:)); %#ok<AGROW>
            if e.ok
                o{end+1} = sprintf('   observed order %.2f, extrapolated value %.6g, estimated error of the finest mesh %.2g %%', ...
                    e.p,e.fext,100*e.err); %#ok<AGROW>
            else
                o{end+1} = sprintf('   no Richardson estimate: %s (%s)',e.status,e.msg); %#ok<AGROW>
                if strcmp(e.status,'oscillating'), o{end+1} = sprintf('   spread of the three values: %.2g %%',100*e.bound); end %#ok<AGROW>
            end
            if ~isempty(e.msg) && e.ok, o{end+1} = ['   note: ' e.msg]; end %#ok<AGROW>
            if cv.pass(k), o{end+1} = '   VERDICT: converged within the target'; else, o{end+1} = '   VERDICT: NOT converged within the target - refine the mesh or do not quote this value'; end %#ok<AGROW>
            o{end+1} = ''; %#ok<AGROW>
        end
        if ~isempty(cv.note), o{end+1} = ['NOTE: ' cv.note]; end
        o{end+1} = 'Accuracy policy: global quantities (deflection, energy) within 2 %, local stresses within 5 % away from singularities.';
        o{end+1} = 'A failure index at a clamped edge, point load, point support or re-entrant corner may never converge: do not quote it.';
        o{end+1} = 'This study covers the DISCRETISATION error only; model-form errors (linear theory, first-order shear, first-ply failure) are separate.';
    end

    function runBuckling()
        try
            Pin = buildPlateInput(); Pin.analysis = 'buckle'; Pin.nmodes = max(1,round(edNm.Value));
            plStatus.Text = 'Computing buckling modes...'; drawnow;
            tic; Res = plateRun(Pin); Res.tt = toc;
            Res.sig = [Pin.ABD(:); Pin.NM(:); Pin.As(:); shearSig()];
            S.plt = Res; recoverPlate(); S.ff = [];                % a buckling result has no failure load
            Bk = Res.buck;
            if isempty(Bk.lambda)
                error(['No buckling mode for this reference load: the in-plane prestress is tensile everywhere ' ...
                    '(or zero). Apply compression / shear, or reverse the load direction.']);
            end
            titles = arrayfun(@(k) sprintf('Buckling mode %d: load factor = %.4g',k,Bk.lambda(k)),1:numel(Bk.lambda),'UniformOutput',false);
            S.eig = struct('kind','buckle','X',Res.X,'Y',Res.Y,'W',Bk.W,'titles',{titles},'val',Bk.lambda, ...
                'nrigid',0,'tt',Res.tt,'ref',Bk.N0ext,'F',eigFaces(Res));
            afterEigen();
        catch ME
            plStatus.Text = ['Warning: ' ME.message]; plStatus.FontColor = [0.75 0 0];
        end
    end

    function afterEigen()
        n_ = numel(S.eig.val); S.eig.I = plateInertia(S.R,S.L,S.M);
        ddEig.ItemsData = []; ddEig.Items = S.eig.titles; ddEig.ItemsData = 1:n_; ddEig.Value = 1; ddEig.Enable = 'on';
        ddField.Value = 22;
        refreshPlatePlots(); drawDeformed(); showEigenText();
        plStatus.Text = sprintf('%s analysis done in %.2f s.',S.eig.kind,S.eig.tt); plStatus.FontColor = [0 0.5 0];
    end

    function showEigenText()
        Eg = S.eig; o = {};
        ms = sprintf('mesh %d x %d',round(edNx.Value),round(edNy.Value)); if ~isempty(Eg.F), ms = sprintf('general mesh, %d elements',size(Eg.F,1)); end
        if strcmp(Eg.kind,'modal')
            o{end+1} = sprintf('NATURAL FREQUENCIES (plate %g x %g mm, %s, %.2f s)',edA.Value,edB.Value,ms,Eg.tt);
            o{end+1} = '  mode   f [Hz]      omega [rad/s]   type';
            for q = 1:numel(Eg.val)
                tp = strtok(Eg.titles{q}(strfind(Eg.titles{q},'(')+1:end),')');
                o{end+1} = sprintf('  %3d  %10.3f  %12.2f    %s',q,Eg.val(q),2*pi*Eg.val(q),tp); %#ok<AGROW>
            end
            if Eg.nrigid > 0
                o{end+1} = sprintf('  (%d rigid-body mode(s) with f < 0.01 Hz were removed: model is partly free)',Eg.nrigid);
            end
            o{end+1} = '  Mode shapes: choose "Eigen mode shape" in the Show list; pick the mode in the Mode list.';
            o{end+1} = '  Mass includes rotary inertia; hygrothermal loading and prestress are not included.';
        else
            o{end+1} = sprintf('BUCKLING (linear eigenvalue, reference = applied plate loads, %s, %.2f s)',ms,Eg.tt);
            o{end+1} = sprintf('  reference prestress extremes: Nx min = %.4g, Ny min = %.4g N/mm, |Nxy| max = %.4g N/mm', ...
                Eg.ref(1),Eg.ref(2),Eg.ref(3));
            o{end+1} = '  mode   load factor (critical load = factor x reference load)';
            for q = 1:numel(Eg.val)
                o{end+1} = sprintf('  %3d   %12.5g',q,Eg.val(q)); %#ok<AGROW>
            end
            o{end+1} = '  A factor < 1 means the reference load already exceeds the critical load.';
            o{end+1} = '  Thermal/moisture prestress (if enabled) is scaled together with the mechanical loads.';
        end
        if ~isempty(shearLaws(S.M)), o{end+1} = '  Option 7 (nonlinear in-plane shear) does not apply here: the initial (linear) stiffness is used.'; end
        txtPl.Value = o;
    end

    function onEigMode()
        refreshPlatePlots(); drawDeformed();
    end

    %% ---- MODULE: model save / load (file handling lives in the folder modelio)
    function m = collectModel()
        % every user input of the window in one struct (no results, no handles)
        in.materials = tblM.Data; in.layers = tblL.Data;
        in.loads = arrayfun(@(h) h.Value,ef);
        in.env = struct('on',cbHT.Value,'T',edT.Value,'Tsf',edTsf.Value,'Mc',edM.Value,'degrade',cbDeg.Value,'insitu',cbInSitu.Value,'dTz',edDTz.Value,'k3',edK3.Value, ...
            'moist',edMoist.Value,'RH',edRH.Value,'days',edDays.Value,'faces',edFaces.Value,'D3',edD3.Value,'Mm',edMm.Value);
in.fe = struct('b',edFB.Value);                                % free-edge strip width (roadmap E6)
in.study = struct('kind',ddStK.Value,'par',ddStP.Value,'target',edStT.Value,'from',edStF.Value,'to',edStTo.Value,'n',edStN.Value, ...
    'out',ddStO.Value,'delta',edStD.Value,'rv',{tbRv.Data},'mcN',edMcN.Value,'seed',edSeed.Value,'ult',cbUlt.Value,'data',{edDat.Value},'modcv',cbMod.Value,'corr',edCorr.Value);   % study settings (roadmap F2 stages A-C, F4 stage B)
in.lo = struct('obj',ddLoO.Value,'plies',edLoN.Value,'mat',edLoM.Value,'t',edLoT.Value,'sf',edLoSF.Value,'contig',edLoC.Value, ...
    'min10',cbLo10.Value,'outer',cbLoOut.Value,'n090',cbLo09.Value,'share',edLoS.Value,'mn',edLoMN.Value,'ang',edLoA.Value);   % layup optimisation settings (roadmap F3)
in.matStats = table2struct(S.matStats);                         % imported material statistics (roadmap F4)
in.trans = struct('hist',ddTrH.Value,'td',edTrTd.Value,'T',edTrT.Value,'dt',edTrDt.Value,'zeta',edTrZ.Value);   % transient settings (roadmap E7)
        in.fail = struct('crit',ddCrit.Value,'f12',edF12.Value,'mechOn',arrayfun(@(h) h.Value,cbMech), ...
            'mechCrit',arrayfun(@(h) h.Value,ddMech),'phi0',edPhi.Value,'d',edD.Value,'ifss',edIfss.Value, ...
            'vf',edVf.Value,'le',edLe.Value,'geo',cbGeo.Value,'zl',edZl.Value,'eta',edEta.Value,'nlShear',cbNlShear.Value);
        in.plate = struct('a',edA.Value,'b',edB.Value,'nx',edNx.Value,'ny',edNy.Value,'p',edP.Value, ...
            'notched',[edNs0.Value edNd0.Value edNa0.Value],'contact',edCW.Value,'eqShear',ddShear.Value,'hygro',cbPHT.Value,'stab',cbStab.Value,'gx',ddGx.Value,'gy',ddGy.Value,'gr',edGr.Value, ...
            'map',[cbMap.Value edMn1.Value edMn2.Value edMnr.Value edMgr.Value], ...
            'quad',[cbQuad.Value edQ2x.Value edQ2y.Value edQ3x.Value edQ3y.Value edQ4x.Value edQ4y.Value],'tri',[cbTri.Value edTriH.Value ddTri.Value],'outline',{tblOut.Data},'mesh',ddMesh.Value,'target',edTarget.Value,'theory',ddTheory.Value,'order',ddOrder.Value);
        in.constraints = tblC.Data; in.pointLoads = tblP.Data; in.distLoads = tblQ.Data; in.cutouts = tblCut.Data;
        in.view = struct('colour',ddCS.Value,'envView',ddEnv.Value);
        m = struct('inputs',in,'results',collectResults(),'notes','');
    end

    function r = collectResults()
        % key numbers of the current analysis, used to prove reproducibility after loading
        r = struct('lam',[],'plate',[]);
        if ~isempty(S.R)
            r.lam = struct('Ex',S.R.Ex,'Ey',S.R.Ey,'Gxy',S.R.Gxy,'nuxy',S.R.nuxy,'h',S.R.h, ...
                'maxFI',max(S.R.fail.FI,[],1));
        end
        if ~isempty(S.plt) && ~isempty(S.rec)
            r.plate = struct('wmax',max(abs(S.plt.w(:))),'FImax',max(S.rec.FImax));
        end
    end

    function saveModelGui()
        if isempty(S.R), uialert(fig,'Run the analysis first (Analyze).','Save model'); return; end
        if S.bad, uialert(fig,'The inputs have an error (see the status line): the results would belong to older inputs. Fix it first.','Save model'); return; end
        [f,p] = uiputfile('*.mat','Save model','model.mat'); if isequal(f,0), return; end
        m = collectModel();
        answ = inputdlg('Note for this model (specimen, data source, purpose):','Save model',[3 60],{''});
        if ~isempty(answ), m.notes = strjoin(cellstr(answ{1}),' '); end
        try
            m = saveModel(fullfile(p,f),m);
            status.Text = sprintf('Model saved: %s  (input hash %s...)',f,m.meta.hash(1:12)); status.FontColor = [0 0.5 0];
        catch ME
            uialert(fig,ME.message,'Save model');
        end
    end

    function loadModelGui()
        [f,p] = uigetfile('*.mat','Load model'); if isequal(f,0), return; end
        try
            m = loadModel(fullfile(p,f));
        catch ME
            uialert(fig,ME.message,'Load model'); return;
        end
        applyModel(m);
        uialert(fig,strjoin(modelSummary(m),newline),'Model loaded','Icon','info');
    end

    function applyModel(m)
        in = m.inputs;
        try
            dm0 = in.materials;
            dm0 = apMaterials(dm0);
            tblM.Data = dm0; updateFormats(); tblL.Data = in.layers;
            for q = 1:6, ef(q).Value = in.loads(q); end
            apEnv(in);
            apStudy(in);
            apLayupOpt(in);
S.matStats = S.matStats([],:); if isfield(in,'matStats') && ~isempty(in.matStats), S.matStats = struct2table(in.matStats(:),'AsArray',true); end   % roadmap F4
if isfield(in,'trans'), ddTrH.Value = in.trans.hist; edTrTd.Value = in.trans.td; edTrT.Value = in.trans.T; edTrDt.Value = in.trans.dt; edTrZ.Value = in.trans.zeta; end   % transient settings (roadmap E7)
            edM.Value = in.env.Mc; cbDeg.Value = logical(in.env.degrade); cbInSitu.Value = isfield(in.env,'insitu') && logical(in.env.insitu);
            apFail(in);
            apPlate(in);
            tblC.Data = in.constraints; tblP.Data = in.pointLoads; tblQ.Data = in.distLoads;
            if isfield(in,'cutouts'), tblCut.Data = in.cutouts; else, tblCut.Data = cell(0,6); end
            ddCS.Value = in.view.colour; ddEnv.Value = in.view.envView;
        catch ME
            uialert(fig,['The file does not fit this program version: ' ME.message],'Load model'); return;
        end
        S.selM = []; S.selL = []; S.selC = []; S.selP = []; S.selQ = []; S.selCut = [];
        analyze();
        if S.bad, status.Text = ['Model loaded, but its inputs cannot be analysed. ' status.Text]; return; end
        apReproduce(m);
    end

    function checkMatRanges(Mt)
        % material values: shear law, positive moduli and strengths, admissible Poisson ratio (readInputs)
        if any(~isfinite([Mt.K12;Mt.n12])) || any(Mt.K12 < 0) || any(Mt.K12 > 0 & ~(Mt.n12 > 1))
            error('Shear law: K must be 0 (linear) or positive with n > 1.');
        end
        pos = [Mt.E1;Mt.E2;Mt.G12;Mt.G13;Mt.G23;Mt.Xt;Mt.Xc;Mt.Yt;Mt.Yc;Mt.S];
        allv = [pos;Mt.nu12;Mt.a1;Mt.a2;Mt.b1;Mt.b2;Mt.Tg0;Mt.rho;Mt.Zt;Mt.ILSS;Mt.GIc;Mt.GIIc];
        if any([~isfinite(allv); ~isfinite([Mt.Ez;Mt.cell]); [Mt.Ez;Mt.cell] < 0; pos <= 0; Mt.Tg0 < 0; Mt.rho < 0; [Mt.Zt;Mt.ILSS;Mt.GIc;Mt.GIIc] < 0])   % any invalid value
            error('Moduli and strengths must be positive numbers (use positive values for compressive strengths).');
        end
        if any(Mt.nu12.^2 .* Mt.E2 ./ Mt.E1 >= 1)
            error('Material is not admissible (nu12^2*E2/E1 must be < 1).');
        end
    end

    function Lt = layerMaterials(Lt,Mt,dl,n)
        % material row of every layer; the interlaminar values of the used materials must be given (readInputs)
        for q = 1:n
            id = find(strcmp(Mt.name,dl{q,1}),1);
            if isempty(id), error('Layer %d uses an unknown material.',q); end
            Lt.mat(q) = id;
        end
        u_ = unique(Lt.mat); zG = [Mt.Zt(u_) Mt.ILSS(u_) Mt.GIc(u_) Mt.GIIc(u_)] <= 0;   % 0 = not given (imported materials): only an unused material may lack them
        if any(zG(:))
            kG = find(any(zG,2),1); nG = {'Zt','ILSS','GIc','GIIc'};
            error('Material %s: %s not given (0). The interlaminar checks need them: enter values in the material table.',Mt.name{u_(kG)},strjoin(nG(zG(kG,:)),', '));
        end
    end

    function [T,colN,msg] = stPooled(ax)
        % basis values from structured data (roadmap X26): one line per specimen 'environment batch value' in the test-data box (runStudy)
        cP_ = regexp(strtrim(cellstr(edDat.Value)),'^(\S+)[\s,;]+(\S+)[\s,;]+(\S+)$','tokens','once'); cP_ = cP_(~cellfun(@isempty,cP_));
        if isempty(cP_), error('Structured data: one line per specimen, "environment batch value".'); end
        cP_ = vertcat(cP_{:}); xP_ = str2double(cP_(:,3)); [~,~,bP_] = unique(cP_(:,2),'stable');
        if any(isnan(xP_)), error('Structured data: the third entry of every line must be a number.'); end
        Rp = basisPooled(cP_(:,1),bP_,xP_,struct('method','cv')); nE_ = numel(Rp.envs); [~,iE_] = ismember(cP_(:,1),Rp.envs);
        scatter(ax,iE_ + 0.15*(bP_ - mean(bP_)),xP_,24,bP_,'filled'); ax.XTick = 1:nE_; ax.XTickLabel = Rp.envs; ylabel(ax,'value');
        title(ax,sprintf('Structured data, %d environments: %d pooled (pooled CV %.2f %%)',nE_,numel(Rp.pooled.envs),Rp.pooled.cv));
        f4 = @(v) sprintf('%.4g',v); cB = cell(nE_,6);
        for e_ = 1:nE_
            E_ = Rp.E(e_); [ip_,jp_] = ismember(Rp.envs{e_},Rp.pooled.envs); B_ = E_.single.B; A_ = E_.single.A;
            if ip_, B_ = Rp.pooled.B(jp_); A_ = Rp.pooled.A(jp_); elseif ~isempty(E_.anova), B_ = E_.anova.B; A_ = E_.anova.A; end
            cB(e_,:) = {Rp.envs{e_},sprintf('%d',E_.n),f4(E_.mean),sprintf('ADK %.3f (critical %.3f)',E_.adk.stat,E_.adk.crit(2)),[f4(B_) ' / ' f4(A_)],E_.decision};
        end
        tbSt.Data = cB; colN = {'environment','n','mean','batches','B / A basis','method'}; T = cell2table(cB,'VariableNames',{'environment','n','mean','batches','basis','method'});
        msg = sprintf('Study: basis values from structured data, %d environments, %d pooled across environments.',nE_,numel(Rp.pooled.envs));
    end

    function [T,colN,msg] = stBasis(ax)
        % basis values from test data (roadmap F2 stage C): distribution plot and table (runStudy)
        tok = regexp(strjoin(cellstr(edDat.Value),' '),'[^\s,;]+','match'); xd = str2double(tok);
        if isempty(xd) || any(isnan(xd)), error('Test data: only numbers separated by spaces, commas or new lines.'); end
        Bv = basisValues(xd,struct('modcv',cbMod.Value)); xsd = sort(xd(:)); nd = numel(xsd);
        plot(ax,xsd,((1:nd)' - 0.5)/nd,'ko','DisplayName','test data'); hold(ax,'on');
        rg = xsd(end) - xsd(1); xx = linspace(xsd(1) - 0.2*rg - eps,xsd(end) + 0.2*rg + eps,300);
        plot(ax,xx,0.5*erfc(-(xx - Bv.mean)/Bv.sd/sqrt(2)),'-','LineWidth',1.4,'DisplayName',sprintf('normal (OSL %.3g)',Bv.normal.osl));
        if isfinite(Bv.lognormal.mu), xp = xx(xx > 0); plot(ax,xp,0.5*erfc(-(log(xp) - Bv.lognormal.mu)/Bv.lognormal.sigma/sqrt(2)),'--','LineWidth',1.4,'DisplayName',sprintf('lognormal (OSL %.3g)',Bv.lognormal.osl)); end
        if isfinite(Bv.weibull.scale), xp = xx(xx > 0); plot(ax,xp,1 - exp(-(xp/Bv.weibull.scale).^Bv.weibull.shape),'-.','LineWidth',1.4,'DisplayName',sprintf('Weibull (OSL %.3g)',Bv.weibull.osl)); end
        if isfinite(Bv.B), xline(ax,Bv.B,'r:',sprintf('B-basis (%s)',Bv.chosen),'HandleVisibility','off'); end
        hold(ax,'off'); legend(ax,'Location','southeast'); xlabel(ax,'test value'); ylabel(ax,'cumulative probability');
        title(ax,sprintf('Basis values, CMH-17 single sample (n = %d): %s, B = %.4g, A = %.4g',nd,Bv.chosen,Bv.B,Bv.A));
        f4 = @(v) sprintf('%.4g',v);
        cB = {'normal',f4(Bv.normal.osl),sprintf('mean %.4g, sd %.4g',Bv.mean,Bv.sd),f4(Bv.normal.B),f4(Bv.normal.A); ...
            'lognormal',f4(Bv.lognormal.osl),sprintf('mu %.4g, sigma %.4g',Bv.lognormal.mu,Bv.lognormal.sigma),f4(Bv.lognormal.B),f4(Bv.lognormal.A); ...
            'Weibull',f4(Bv.weibull.osl),sprintf('scale %.4g, shape %.4g',Bv.weibull.scale,Bv.weibull.shape),f4(Bv.weibull.B),f4(Bv.weibull.A); ...
            'nonparametric','',sprintf('%s, B rank %d',Bv.nonpar.method,Bv.nonpar.rB),f4(Bv.nonpar.B),f4(Bv.nonpar.A)};
        if cbMod.Value, cB(end+1,:) = {'normal, modified CV','',sprintf('CV* %.3g %%',Bv.modcv.cv),f4(Bv.modcv.B),f4(Bv.modcv.A)}; end
        oTxt = 'none'; if ~isempty(Bv.outliers), oTxt = strjoin(arrayfun(@(v) sprintf('%g',v),xd(Bv.outliers),'UniformOutput',false),', '); end
        cB = [cB; {'chosen (CMH-17 8.3.6.5.4)','',Bv.chosen,f4(Bv.B),f4(Bv.A); 'outliers (max normed residual, 5 %; investigate, not removed)','',oTxt,'',''}];
        if ~isempty(Bv.nonpar.note), cB(end+1,:) = {'nonparametric: why NaN','',Bv.nonpar.note,'',''}; end   % ties at the bottom (X74)
        tbSt.Data = cB; colN = {'model','OSL','parameters','B-basis','A-basis'}; T = cell2table(cB,'VariableNames',colN);
        msg = sprintf('Study: Basis values (CMH-17 single sample, n = %d): %s, B-basis %.4g, A-basis %.4g.%s',nd,Bv.chosen,Bv.B,Bv.A,ternary(isempty(Bv.nonpar.note),'',[' ' Bv.nonpar.note '.']));
    end

    function [T,colN,msg] = stMonteCarlo(ax,opt,o)
        % Monte Carlo study (roadmap F2 stage B): failure probability curve, basis load factors, drivers (runStudy)
        rvT = rvFromTable(); nMc = edMcN.Value;
        dlg = uiprogressdlg(fig,'Title','Monte Carlo','Message',sprintf('%d samples ...',nMc),'Cancelable','on'); cDlg = onCleanup(@() delete(dlg));
        oMc = opt; oMc.seed = edSeed.Value; oMc.ult = cbUlt.Value; oMc.progress = @(f) mcProgress(dlg,f); oMc.corr = corrFromText(edCorr.Value,numel(rvT));
        Rm = monteCarlo(S.M,S.L,S.R.loads,S.H,S.F,rvT,nMc,oMc); delete(dlg);
        lamP = Rm.lam; lbl = 'first-ply'; if strcmp(o,'ult') && ~isempty(Rm.ult), lamP = Rm.ult; lbl = 'ultimate'; end
        sP = sort(lamP(isfinite(lamP))); nP = numel(sP); rBp = basisRank(nP,0.1,0.95); Bp = NaN; if rBp > 0, Bp = sP(rBp); end
        rAp = basisRank(nP,0.01,0.95); Ap = NaN; if rAp > 0, Ap = sP(rAp); end; pofP = mean(lamP <= 1);
        plot(ax,sP,(1:nP)'/nP,'-','LineWidth',1.6); xline(ax,1,'k--','applied load');
        if ~isnan(Bp), xline(ax,Bp,'r:','B-basis'); end
        xlabel(ax,sprintf('%s load factor on the applied loads',lbl)); ylabel(ax,'probability of failure');
        title(ax,sprintf('Monte Carlo, %d samples: probability of failure at the applied load = %.3g',nP,pofP));
        bTxt = @(v,nn) ternary(isnan(v),sprintf('needs at least %d samples',nn),sprintf('%.4g',v));
        tbSt.Data = [{'samples',sprintf('%d',nP); 'probability of failure at the applied load',sprintf('%.4g',pofP); ...
            'mean load factor',sprintf('%.4g',mean(sP)); 'CoV of the load factor',sprintf('%.3g %%',100*std(sP)/mean(sP)); ...
            'B-basis load factor (nonparametric, 90 % / 95 %)',bTxt(Bp,29); 'A-basis load factor (99 % / 95 %)',bTxt(Ap,299)}; ...
            [strcat({'driver (correlation): '},Rm.names) arrayfun(@(c) sprintf('%.3f',c),Rm.drivers(:),'UniformOutput',false)]];
        colN = {'quantity','value'}; vn = matlab.lang.makeUniqueStrings(matlab.lang.makeValidName(Rm.names(:)'));
        T = array2table([Rm.X Rm.lam],'VariableNames',[vn {'lambda'}]); if ~isempty(Rm.ult), T.lambdaUlt = Rm.ult; end
        msg = sprintf('Study: Monte Carlo, %d samples, probability of failure at the applied load %.3g (%s).',nP,pofP,lbl);
        if ~isempty(oMc.corr), msg = sprintf('%s Inputs correlated (%d pair(s)).',msg,nnz(triu(oMc.corr,1))); end
    end

    function [T,colN,msg] = stPlateMC(ax)
        % Monte Carlo of the plate (roadmap X25): the last solved plate input, max |w| and first-ply load factor per sample (runStudy)
        if ~isfield(S,'Pin') || isempty(S.Pin), error('solve the plate first (Plate tab).'); end
        rvT = rvFromTable(); nMc = edMcN.Value;
        dlg = uiprogressdlg(fig,'Title','Monte Carlo (plate)','Message',sprintf('%d samples ...',nMc),'Cancelable','on'); cDlg = onCleanup(@() delete(dlg));
        oMc = struct('out',{{'w','fpf'}},'solve',@plateRun,'kappa',shearK(),'seed',edSeed.Value,'progress',@(f) mcProgress(dlg,f), ...
            'corr',corrFromText(edCorr.Value,numel(rvT)));
        Pm = S.Pin; Pm.analysis = 'static'; Rm = plateMonteCarlo(Pm,S.M,S.L,S.H,S.F,rvT,nMc,oMc); delete(dlg);
        st = Rm.stats.fpf; sP = sort(Rm.fpf(isfinite(Rm.fpf))); nP = numel(sP); pofP = mean(Rm.fpf <= 1);
        plot(ax,sP,(1:nP)'/nP,'-','LineWidth',1.6); xline(ax,1,'k--','applied load');
        if ~isnan(st.B), xline(ax,st.B,'r:','B-basis'); end
        xlabel(ax,'first-ply load factor of the plate'); ylabel(ax,'probability of failure');
        title(ax,sprintf('Monte Carlo of the plate, %d samples (%s path): probability of failure = %.3g',Rm.N,Rm.path,pofP));
        f4 = @(v) sprintf('%.4g',v);
        tbSt.Data = [{'samples',sprintf('%d',Rm.N); 'path',Rm.path; 'probability of failure at the applied load',f4(pofP); ...
            'mean max |w| [mm]',f4(Rm.stats.w.mean); 'CoV of max |w|',sprintf('%.3g %%',100*Rm.stats.w.cov); 'mean first-ply load factor',f4(st.mean); ...
            'B-basis load factor (nonparametric, 90 % / 95 %)',f4(st.B); 'A-basis load factor (99 % / 95 %)',f4(st.A)}; ...
            [strcat({'driver (correlation): '},Rm.names) arrayfun(@(c) sprintf('%.3f',c),st.drivers(:),'UniformOutput',false)]];
        colN = {'quantity','value'}; vn = matlab.lang.makeUniqueStrings(matlab.lang.makeValidName(Rm.names(:)'));
        T = array2table([Rm.X Rm.w Rm.fpf],'VariableNames',[vn {'maxW','lambda'}]);
        msg = sprintf('Study: Monte Carlo of the plate, %d samples (%s path), probability of failure at the applied load %.3g.',Rm.N,Rm.path,pofP);
    end

    function [T,colN,msg] = stReliability(ax,onPlate)
        % FORM / SORM reliability (roadmap X28) of the analysed laminate or the last solved plate: importance factors, design point (runStudy)
        rvT = rvFromTable(); oR = struct('corr',corrFromText(edCorr.Value,numel(rvT))); mdl = 'laminate';
        if onPlate
            if ~isfield(S,'Pin') || isempty(S.Pin), error('solve the plate first (Plate tab).'); end
            oR.plate = S.Pin; oR.plate.analysis = 'static'; oR.solve = @plateRun; oR.kappa = shearK(); mdl = 'plate';
        end
        Rr = reliability(S.M,S.L,S.R.loads,S.H,S.F,rvT,oR);
        barh(ax,Rr.alpha.^2); ax.YTick = 1:numel(rvT); ax.YTickLabel = Rr.names; ax.YDir = 'reverse';
        xlabel(ax,'importance factor alpha^2'); title(ax,sprintf('FORM / SORM (%s): beta = %.3f, pf = %.3g (SORM)',mdl,Rr.beta,Rr.pfSorm));
        f4 = @(v) sprintf('%.4g',v);
        tbSt.Data = [{'reliability index beta',f4(Rr.beta); 'probability of failure, FORM',f4(Rr.pfForm); 'probability of failure, SORM (Breitung)',f4(Rr.pfSorm); ...
            'probability of failure, SORM (Hohenbichler-Rackwitz)',f4(Rr.pfSormHR); 'limit-state evaluations',sprintf('%d',Rr.nEval); ...
            'converged',ternary(Rr.converged,'yes',['no: ' Rr.message])}; ...
            [strcat({'design point: '},Rr.names) arrayfun(@(v,a) sprintf('%.4g (importance %.3f)',v,a^2),Rr.x(:),Rr.alpha(:),'UniformOutput',false)]];
        colN = {'quantity','value'}; T = cell2table(tbSt.Data,'VariableNames',{'quantity','value'});
        msg = sprintf('Study: reliability of the %s, beta %.3f, probability of failure %.3g (SORM), %d evaluations.',mdl,Rr.beta,Rr.pfSorm,Rr.nEval);
    end

    function [T,colN,msg] = stDoe(ax,opt,o,oName)
        % design of experiments (roadmap X29): the rows of the random-input table are the factors, low / high = current value -/+ CoV;
        % 2-level factorial: effects and interactions; otherwise the fitted surface over the two strongest factors (runStudy)
        facD = rvFromTable(); kD = numel(facD); v0D = zeros(1,kD);
        for iD = 1:kD
            switch facD(iD).kind
                case 'mat',   v0D(iD) = S.M.(facD(iD).prop)(facD(iD).mat);
                case 'load',  v0D(iD) = S.R.loads(facD(iD).comp);
                case 'thick', v0D(iD) = S.L.t(facD(iD).plies(1));
                otherwise,    v0D(iD) = abs(S.L.th(facD(iD).plies(1)));
            end
            facD(iD).lo = v0D(iD)*(1 - facD(iD).cov); facD(iD).hi = v0D(iD)*(1 + facD(iD).cov);
        end
        tpD = ternary(contains(ddStK.Value,'2-level'),'full2',ternary(contains(ddStK.Value,'3-level'),'full3',ternary(contains(ddStK.Value,'composite'),'ccd','bbd')));
        oD = opt; oD.out = o; RdD = doeStudy(S.M,S.L,S.R.loads,S.H,S.F,facD,tpD,oD); SfD = RdD.fit;
        if isnan(SfD.R2)
            text(ax,0.5,0.5,sprintf('%s does not change with these factors',oName),'Units','normalized','HorizontalAlignment','center');
        elseif strcmp(tpD,'full2')
            [~,aD] = sort(abs(SfD.effects),'descend'); barh(ax,SfD.effects(aD)); ax.YTick = 1:numel(aD); ax.YTickLabel = SfD.terms(1 + aD); ax.YDir = 'reverse';
            xlabel(ax,sprintf('effect on %s (mean at high - mean at low)',oName)); title(ax,'Effects and interactions (A, B, ... = rows of the table)');
        else
            [~,aD] = sort(abs(SfD.b(2:kD + 1)),'descend'); [gD1,gD2] = meshgrid(linspace(-1,1,41)); PD = zeros(numel(gD1),kD);
            PD(:,aD(1)) = gD1(:); PD(:,aD(2)) = gD2(:); ZD = reshape(SfD.predict(PD),size(gD1));
            xvD = @(j,g) facD(j).lo*(1 - g)/2 + facD(j).hi*(1 + g)/2;
            contourf(ax,xvD(aD(1),gD1),xvD(aD(2),gD2),ZD,10,'ShowText','on'); hold(ax,'on');
            plot(ax,RdD.x(:,aD(1)),RdD.x(:,aD(2)),'ko','MarkerFaceColor','w'); hold(ax,'off');
            xlabel(ax,RdD.names{aD(1)}); ylabel(ax,RdD.names{aD(2)}); title(ax,sprintf('Fitted %s over the two strongest factors (others at the centre)',oName));
        end
        T = RdD.runs; tbSt.Data = num2cell(T{:,:}); colN = T.Properties.VariableNames;
        msg = sprintf('Study: design of experiments, %d runs of %d factors; %s fitted with R2 %.4f, adjusted %.4f, predicted %.4f.',height(T),kD,oName,SfD.R2,SfD.R2adj,SfD.R2pred);
        if isnan(SfD.R2), msg = sprintf('Study: design of experiments, %d runs of %d factors; %s does not change with these factors.',height(T),kD,oName); end
    end

    function [T,colN,msg] = stSensitivity(ax,opt,o,oName)
        % one-at-a-time sensitivity: tornado chart and table (runStudy)
        T = sensitivity(S.M,S.L,S.R.loads,S.H,S.F,edStD.Value/100,opt); [~,i] = sort(abs(T.(o)),'descend');
        barh(ax,T.(o)(i)); ax.YTick = 1:numel(i); ax.YTickLabel = T.input(i); ax.YDir = 'reverse';
        xlabel(ax,'d ln(result) / d ln(input)'); title(ax,sprintf('Sensitivity of %s (each input +-%g %%)',oName,edStD.Value));
        tbSt.Data = [T.input num2cell(T{:,2:end})]; msg = sprintf('Study: sensitivity of %s to %d inputs.',oName,height(T));
        colN = T.Properties.VariableNames;
    end

    function [T,colN,msg] = stSweep(ax,opt,o,oName)
        % parametric sweep of one input (roadmap F2 stage A): curve and table (runStudy)
        tk = strsplit(strtrim(edStT.Value)); num = str2double(tk);
        switch ddStP.Value
            case 'Ply angle (group)', par = struct('kind','angle','plies',num); xl = sprintf('angle of plies %s [deg] (signs kept)',edStT.Value);
            case 'Ply thickness',     par = struct('kind','thick','plies',num); xl = sprintf('thickness of plies %s [mm]',edStT.Value);
            case 'Material property', par = struct('kind','mat','mat',num(1),'prop',tk{end}); xl = sprintf('material %s: %s',tk{1},tk{end});
            case 'Load component',    par = struct('kind','load','comp',num(1)); xl = sprintf('load component %s (1..6 = Nx Ny Nxy Mx My Mxy)',tk{1});
            case 'Temperature',       par = struct('kind','T'); xl = 'service temperature [C]';
            otherwise,                par = struct('kind','M'); xl = 'moisture [%]';
        end
        T = paramStudy(S.M,S.L,S.R.loads,S.H,S.F,par,linspace(edStF.Value,edStTo.Value,edStN.Value),opt);
        plot(ax,T.value,T.(o),'o-','LineWidth',1.4); xlabel(ax,xl); ylabel(ax,oName); title(ax,[oName ' vs ' xl]);
        tbSt.Data = num2cell(T{:,:}); msg = sprintf('Study: %s at %d values of %s.',oName,height(T),xl);
        colN = T.Properties.VariableNames;
    end

    function h3Moisture(ax,Hc,v)
        % moisture profile or uptake curve of the diffusion analysis (drawHygro3)
        P = []; if Hc.on && isfield(Hc,'Mprof'), P = Hc.Mprof; end
        ttl = ternary(v == 4,'Moisture profile through the thickness','Moisture uptake of the laminate');
        if isempty(P)
            text(ax,0.5,0.5,'Set moisture to diffusion (Loads & environment tab)','Units','normalized','HorizontalAlignment','center');
            ax.XTick = []; ax.YTick = []; title(ax,ttl); box(ax,'on'); hold(ax,'off'); return
        end
        ax.XTickMode = 'auto'; ax.YTickMode = 'auto'; ax.XLimMode = 'auto'; ax.YLimMode = 'auto'; legend(ax,'off');   % the other plots leave limits and a legend
        if v == 4                                          % one line per ply: the moisture jumps where the plies' Mm differ
            for k = unique(P.ply)', in = P.ply == k; plot(ax,P.M(in,end),P.z(in),'-','LineWidth',1.6,'Color',[0 0.45 0.74]); end
            xlabel(ax,'Moisture [% mass]'); ylabel(ax,'z [mm]  (bottom to top)'); title(ax,sprintf('%s after %.1f days',ttl,P.t(end)/86400));
        else
            plot(ax,P.tAll/86400,P.MbarAll,'-','LineWidth',1.6,'Color',[0 0.45 0.74]);
            yline(ax,P.Msat,'k--','saturated','LabelHorizontalAlignment','left'); xline(ax,P.t(end)/86400,'k:','exposure');
            xlim(ax,[0 1.08*P.t(end)/86400]); ylim(ax,[0 1.12*max([P.Msat P.MbarAll])]);   % room for the two reference lines
            xlabel(ax,'Time [days]'); ylabel(ax,'Laminate moisture [% mass]'); title(ax,ttl);
        end
        grid(ax,'on'); box(ax,'on'); hold(ax,'off'); return
    end

    function h3Residual(ax,Hc,n)
        % residual hygrothermal stress per ply (drawHygro3)
        if Hc.on
            sm = zeros(n,3);
            for k = 1:n, sm(k,:) = mean(S.R.sigMh(2*k-1:2*k,:),1); end
            ax.XTickMode = 'auto'; ax.YTickMode = 'auto';
            barSafe(ax,sm); ax.XTick = 1:n;
            legend(ax,{'sigma_1','sigma_2','tau_12'}); styleLegend(ax,3);
            xlabel(ax,'Layer'); ylabel(ax,'Stress [MPa]');
            title(ax,'Residual hygrothermal stress per ply');
            grid(ax,'on'); box(ax,'on');
        else
            text(ax,0.5,0.5,'Enable "Include thermal / moisture strains" (Loads & environment tab)', ...
                'Units','normalized','HorizontalAlignment','center');
            ax.XTick = []; ax.YTick = [];
            title(ax,'Residual hygrothermal stress per ply'); box(ax,'on');
        end
        hold(ax,'off'); return
    end

    function [xs,idx] = h3Sweep(Hc,Mt,Lt,Fc,v)
        % mechanism indices (applied load + environment) over a temperature (v = 2) or moisture sweep (drawHygro3)
        if v == 2
            used = unique(Lt.mat); okm = used(Mt.Tg0(used) > Hc.Tref);
            if isempty(okm), Tmax = 150; else, Tmax = min(Mt.Tg0(okm)) - 10; end
            xs = linspace(-50,Tmax,14);
        else
            xs = linspace(0,3,13);
        end
        idx = zeros(numel(xs),7);
        for j = 1:numel(xs)
            Hx = Hc; Hx.on = true; if v == 3 && isfield(Hx,'Mprof'), Hx = rmfield(Hx,'Mprof'); end   % the moisture sweep sets M itself, not the diffusion profile
            if v == 2, Hx.T = xs(j); else, Hx.Mc = xs(j); end
            R1 = cltAnalyze(Mt,Lt,S.R.loads,0,Hx);
            [~,~,~,fim] = failMech(R1.sigMm,R1.sigMh,R1.epsMm,R1.epsMh,R1.mrow,R1.Me,Fc);
            idx(j,:) = max(fim,[],1);
        end
    end

    function h3MechPlot(ax,Hc,xs,idx,ids,mn,cols,v)
        % mechanism index curves, governing maximum, FI = 1 and the current state (drawHygro3)
        for q = ids
            plot(ax,xs,idx(:,q),'-o','Color',cols(q,:),'LineWidth',1.6,'MarkerSize',4,'DisplayName',mn{q});
        end
        plot(ax,xs,max(idx(:,ids),[],2),'k--','LineWidth',1.8,'DisplayName','governing (max)');
        h1 = yline(ax,1,'r-','FI = 1','LabelHorizontalAlignment','left','LabelVerticalAlignment','bottom'); h1.HandleVisibility = 'off';
        if Hc.on
            if v == 2, cur = Hc.T; else, cur = Hc.Mc; end
            hx = xline(ax,cur,'k:','current'); hx.HandleVisibility = 'off';
        end
        ylim(ax,anchoredLimits(idx(:,ids),1.2)); grid(ax,'on'); box(ax,'on'); styleLegend(ax,3);
        if v == 2
            xlabel(ax,sprintf('Temperature [C]   (moisture %.2g %%, applied load)',Hc.Mc));
            title(ax,'Mechanism indices vs temperature');
        else
            xlabel(ax,sprintf('Moisture content [%% mass]   (T = %g C, applied load)',Hc.T));
            title(ax,'Mechanism indices vs moisture');
        end
        ylabel(ax,'Failure index (linearised)'); hold(ax,'off');
    end

    function ok = clickOnPlate(x,y,A,B)
        % the click lies on the plate (rectangle or quadrilateral outline) (onPlateClick)
        ok = false;
        if x < 0 || x > A || y < 0 || y > B, return; end
        if cbQuad.Value, C_ = quadCorners(); if ~inpolygon(x,y,C_(:,1),C_(:,2)), return; end, end
        if cbTri.Value, C_ = reshape(cell2mat(tblOut.Data),[],2); if ~inpolygon(x,y,C_(:,1),C_(:,2)), return; end, end
        ok = true;
    end

    function [x,y] = clickSnap(x,y,mode)
        % snap the click: point constraints on the quadrilateral mesh to a node, otherwise to the grid when asked (onPlateClick)
        if mode == 2 && (cbQuad.Value || cbTri.Value)                % point constraints must lie on a mesh node
            [x,y] = snapToMesh(x,y);
        elseif mode ~= 3 && cbSnap.Value && ~cbQuad.Value && ~cbTri.Value
            [gxs,gys] = gridLines(); [~,ixs] = min(abs(gxs-x)); [~,iys] = min(abs(gys-y)); x = gxs(ixs); y = gys(iys);
        end
    end

    function [x,y] = snapToMesh(x,y)
        % a point constraint moves to the nearest node of the four-sided plate's mesh or of the free outline's triangle mesh (clickSnap)
        if cbQuad.Value
            mq_ = plateSkewMesh(quadCorners(),linspace(0,1,round(edNx.Value) + 1),linspace(0,1,round(edNy.Value) + 1));
            [~,iq_] = min(hypot(mq_.X(:,1) - x,mq_.X(:,2) - y)); x = mq_.X(iq_,1); y = mq_.X(iq_,2);
        else                                                         % free outline: point constraints on a node of the triangle mesh
            try, mt_ = triPreviewMesh(); [~,iq_] = min(hypot(mt_.X(:,1) - x,mt_.X(:,2) - y)); x = mt_.X(iq_,1); y = mt_.X(iq_,2); catch, end
        end
    end

    function clickEdit(x,y,mode,A,B)
        % place a point constraint, delete the nearest constraint, or add a point load (onPlateClick)
        switch mode
            case 2      % place point constraint of chosen type
                ty = ddPlace.Value; dc = tblC.Data;
                dc(end+1,:) = makeCRow(ty,cregions{5},[x y x y],typeFlags(ty,'p'));
                tblC.Data = dc;
            case 3      % delete nearest constraint
                dc = tblC.Data; best = 0; bd = 0.05*max(A,B);
                for r = 1:size(dc,1)
                    d = ptSegDist([x y],cell2mat(dc(r,4:7)));
                    if d < bd, bd = d; best = r; end
                end
                if best > 0, dc(best,:) = []; tblC.Data = dc; S.selC = []; end
            case 4      % add point load
                dp = tblP.Data; dp(end+1,:) = {x,y,0,0,100,0,0}; tblP.Data = dp;
        end
    end

    function o = ptQuadHeader(Res,Rec)
        % model line of a quadrilateral-mesh result and the largest tangential resultant at the hole / notch edge (showPlateText)
        o = {quadModelLine(Res)};
        if isfield(Res.mesh,'nr') && all(isfinite(Rec.Nx))
            [Nt_,xr_,yr_] = plateRimStress(Res,Rec); [Ntm_,ir_] = max(abs(Nt_));
            if Ntm_ > 1e-9, o{end+1} = sprintf('Edge of the hole / notch: largest tangential membrane resultant |N_t| = %.4g N/mm (mean stress %.4g MPa) at (%.2f, %.2f), extrapolated to the edge. Divide by your nominal resultant for Kt.',Ntm_,Ntm_/S.R.h,xr_(ir_),yr_(ir_)); end   % zero in pure bending
        end
        if ~isempty(S.adapt), o = [o S.adapt.lines];
        elseif strcmp(ddMesh.Value,'scenario') && ~isempty(S.meshWhy), o{end+1} = ['Mesh advisor (scenario rules) on the general mesh, graded toward: ' strjoin(S.meshWhy,'; ')];
        elseif strcmp(ddMesh.Value,'scenario'), o{end+1} = 'Mesh advisor (scenario rules) works on the rectangular grid only: the mesh as set is used (choose auto: error target).';
        end
    end

    function o = quadModelLine(Res)
        % model line of a quadrilateral-mesh result: V-notch, free outline, four-sided plate or circular hole (ptQuadHeader)
        if isfield(Res,'notch')
            o = sprintf('Plate %g x %g mm with a V-notch (root at %g, %g; opening %g deg; root radius %g), MAPPED mesh: %d quadrilateral elements, %d DOF, minimum element angle %.1f deg, FSDT/MITC4, solve %.2f s', ...
                Res.a,Res.b,Res.notch,Res.mesh.E,Res.nd,Res.quality.minAngle,Res.tt);
        elseif isfield(Res,'tri') && Res.tri
            o = sprintf('Free outline (bounding box %g x %g mm), TRIANGLE mesh: %d elements (%s), %d DOF, element angles %.1f..%.1f deg, FSDT, solve %.2f s', ...
                Res.a,Res.b,Res.mesh.E,ternary(isfield(Res.mesh,'plus') && Res.mesh.plus,'MITC3+','MITC3'),Res.nd,Res.quality.minAngle,Res.quality.maxAngle,Res.tt);
        elseif isempty(Res.hole)
            o = sprintf('Quadrilateral plate (bounding box %g x %g mm): %d quadrilateral elements, %d DOF, element angles %.1f..%.1f deg, FSDT/MITC4, solve %.2f s', ...
                Res.a,Res.b,Res.mesh.E,Res.nd,Res.quality.minAngle,Res.quality.maxAngle,Res.tt);
        else
            o = sprintf('Plate %g x %g mm with a circular hole (centre %g, %g; radius %g), MAPPED mesh: %d quadrilateral elements, %d DOF, minimum element angle %.1f deg, FSDT/MITC4, solve %.2f s', ...
                Res.a,Res.b,Res.hole,Res.mesh.E,Res.nd,Res.quality.minAngle,Res.tt);
        end
    end

    function o = ptGridHeader(Res)
        % model line of a grid result: mesh advisor, adaptive refinement (showPlateText)
        o = {};
        o{end+1} = sprintf('Plate %g x %g mm, mesh %d x %d, %d DOF, %s/MITC4, solve %.2f s', ...
            Res.a,Res.b,Res.nx,Res.ny,Res.nd,ternary(isfield(Res,'psx'),'RZT (refined zigzag)','FSDT'),Res.tt);
        if ~isempty(S.meshWhy)
            o{end+1} = sprintf('Mesh advisor: element size x %.3g..%.3g mm, y %.3g..%.3g mm; the%s mesh was graded toward: %s', ...
                min(Res.mesh.dxv),max(Res.mesh.dxv),min(Res.mesh.dyv),max(Res.mesh.dyv),ternary(isempty(S.adapt),'',' start'),strjoin(S.meshWhy,'; '));
        elseif strcmp(ddMesh.Value,'scenario'), o{end+1} = 'Mesh advisor (scenario rules): nothing to grade toward, uniform mesh.';
        end
        if ~isempty(S.adapt), o = [o S.adapt.lines]; end
    end

    function o = ptResponse(Res)
        % transient response block (every mesh, roadmap X59), constrained DOFs, displacements, large-deflection or linearity note (showPlateText)
        o = {};
if isfield(Res,'trans'), tr = Res.trans; o{end+1} = sprintf('TRANSIENT RESPONSE (Newmark average acceleration, linear): history %s, duration %.4g s, end %.4g s, step %.3g s (T1/%.0f), first period T1 = %.4g s, damping %.3g %% (Rayleigh)', tr.hist,S.Pin.trans.td,tr.t(end),tr.dt,tr.T1/tr.dt,tr.T1,100*tr.zeta); o{end+1} = sprintf('  centre w: peak %.5g mm at t = %.4g s; static %.5g mm; dynamic amplification %.3g. The stresses and failure indices below are at the time of the peak.',tr.wpeak,tr.tpeak,tr.wst,abs(tr.wpeak/tr.wst)); end
        o{end+1} = sprintf('Constrained DOFs: %d direct + %d interpolated (off-node) constraint rows',Res.nfixed,Res.nmpc);
        [~,iw] = max(abs(Res.w(:))); [ia,ja] = ind2sub(size(Res.w),iw);
        o{end+1} = sprintf('max |w| = %.5g mm at x = %.1f, y = %.1f   (w range %.4g ... %.4g)', ...
            abs(Res.w(iw)),Res.X(ia,ja),Res.Y(ia,ja),min(Res.w(:)),max(Res.w(:)));
        o{end+1} = sprintf('max |u| = %.4g mm, max |v| = %.4g mm',max(abs(Res.u(:))),max(abs(Res.v(:))));
        if isfield(Res,'nl') && isfield(S,'resLin') && ~isempty(S.resLin)
            o{end+1} = ''; wn = max(abs(Res.w(:)));
            o{end+1} = sprintf('*** LARGE-DEFLECTION ANALYSIS (%s): %d load steps, at most %d Newton iterations per step. max |w| = %.4g mm = %.2g x thickness; the LINEAR solution would give %.4g mm (%.0f %% too large). ***', ...
                ternary(isfield(Res.mesh,'green'),'Green-Lagrange membrane strain','von Karman'),Res.nl.steps,Res.nl.maxIter,wn,wn/S.R.h,max(abs(S.resLin.w(:))),S.lin.overActual);
            ks = unique(round(linspace(2,numel(Res.nl.lambda),min(10,numel(Res.nl.lambda)-1))));
            o{end+1} = ['    load factor : max |w| [mm]   ' strjoin(arrayfun(@(k) sprintf('%.2f: %.3g',Res.nl.lambda(k),Res.nl.wmax(k)),ks,'UniformOutput',false),'   ')];
            if isfield(Res,'w0'), o{end+1} = sprintf('    initial imperfection (X79): the lowest linear buckling mode, max w0 = %.3g mm; w above is the deflection added to w0, max |w + w0| = %.4g mm.',max(abs(Res.w0(:))),max(abs(Res.w(:) + Res.w0(:)))); end
        elseif isfield(S,'lin') && ~isempty(S.lin) && S.lin.level > 0, o{end+1} = ''; o{end+1} = ['*** ' S.lin.text ' ***'];
        end
    end

    function [o,fm,ie,sm,is] = ptFailMax(Rec)
        % largest failure index and smallest strength ratio (showPlateText)
        o = {};
        o{end+1} = '';
        o{end+1} = sprintf('FAILURE CHECK (%s, ply stresses at element centroids, both ply surfaces):',critNames{S.F.crit});
        [fm,ie] = max(Rec.FImax); [sm,is] = min(Rec.SRmin); pl = Rec.crit(ie);
        o{end+1} = sprintf('  max FI = %.3f  in element %d at (x=%.1f, y=%.1f), ply %d (%g%s)  -> %s', ...
            fm,ie,Rec.xc(ie),Rec.yc(ie),pl,S.L.th(pl),deg,ternary(fm >= 1,'FAILED','safe'));
    end

    function o = ptFirstPly(Res,Rec,sm,is)
        % first-ply failure load: from the load history (large deflection) or the strength ratio (showPlateText)
        o = {};
        if (isfield(Res,'nl') || isfield(Res,'secant')) && isfield(S,'ff') && ~isempty(S.ff)       % large deflection: a scaled strength ratio would be wrong
            if isfinite(S.ff.lambda)
                o{end+1} = sprintf('  first-ply failure at load factor %.3f (%.0f %% of the applied load), from the load history because the response is nonlinear%s', ...
                    S.ff.lambda,100*S.ff.lambda,ternary(S.ff.exact,'',' (extrapolated below the first load step: use more load steps)'));
            else
                o{end+1} = sprintf('  no first-ply failure up to the applied load (largest failure index %.3f at the full load)',S.ff.FIfull);
            end
        elseif isfinite(sm)
            o{end+1} = sprintf('  min strength ratio SR = %.3f (all loads scaled together, valid for the linear analysis) at (x=%.1f, y=%.1f)',sm,Rec.xc(is),Rec.yc(is));
        end
    end

    function o = ptFailWarn(fm)
        % the laminate fails below the applied load: the full-load picture is hypothetical (showPlateText)
        o = {};
        if fm >= 1 && isfield(S,'ff') && ~isempty(S.ff) && isfinite(S.ff.lambda)
            o{end+1} = sprintf('  *** THE LAMINATE FAILS at %.0f %% of the applied load. The deformed shape and the stresses shown for the full load are HYPOTHETICAL (an intact elastic laminate); after the first ply fails the real plate behaves differently (progressive damage is not modelled). ***',100*S.ff.lambda);
        end
    end

    function [o,id_] = ptWorst(Rec,ie)
        % strain report, worst elements of the shown field, failed count, mechanism, delamination and energy release rate (showPlateText)
        o = {}; id_ = [];
        o = [o, plateStrainReport(Rec,S.R,S.L)];
        fW = ddField.Value; if fW <= 5 || any(fW == [20 22 27]), fW = 19; end   % nodal, mode and count fields: list by failure index
        kW = 'abs'; if any(fW == [18 19 23]), kW = 'max'; elseif any(fW == [21 30]), kW = 'min'; end   % 30: the most softened elements
        [iW,vW] = plateWorst(elemField(fW),kW,10); infoW = plateFieldInfo(fW);
        o{end+1} = sprintf('  WORST ELEMENTS (%s [%s], shown field):',infoW.name,infoW.unit);
        for q = 1:numel(iW), o{end+1} = sprintf('    element %d at (x=%.1f, y=%.1f): %.4g',iW(q),Rec.xc(iW(q)),Rec.yc(iW(q)),vW(q)); end %#ok<AGROW>
        o{end+1} = sprintf('  failed elements: %d of %d',nnz(Rec.FImax >= 1),nnz(~isnan(Rec.FImax)));
        if S.F.crit == 6 && Rec.mechGov(ie) > 0
            mnn = mechNames(); o{end+1} = sprintf('  governing mechanism at the worst element: %s',mnn{Rec.mechGov(ie)});
        end
        if numel(S.L.t) > 1
            [dm_,id_] = max(Rec.delMax);
            o{end+1} = sprintf('  delamination index (interlaminar, indicative) max = %.3f at (x=%.1f, y=%.1f), interface between layers %d/%d', ...
                dm_,Rec.xc(id_),Rec.yc(id_),Rec.delIf(id_),Rec.delIf(id_)+1);
            Gtot = Rec.GI + Rec.GII; [gm_,ig_] = max(max(Gtot,[],2));
            o{end+1} = sprintf('  max interface energy release rate G = %.2f J/m2 at (x=%.1f, y=%.1f)  (estimate; process zone = ply thickness unless set)', ...
                1e3*gm_,Rec.xc(ig_),Rec.yc(ig_));
        end
    end

    function o = ptAccuracy(Res,Rec,ie,id_)
        % accuracy report (roadmap A6) at the maximum failure and delamination indices (showPlateText)
        o = {};
        locs = {'max failure index',Rec.xc(ie),Rec.yc(ie)};
        if numel(S.L.t) > 1, locs(end+1,:) = {'max delamination index',Rec.xc(id_),Rec.yc(id_)}; end
        cvu = [];                                          % a convergence study counts only for the model it was run on
        if isfield(S,'cv') && ~isempty(S.cv) && isfield(S,'cvPin') && isequaln(S.cvPin,S.Pin), cvu = S.cv; end
        if isfield(Res,'quad') && Res.quad
            acc = plateAccuracyQ(S.Pin,Res,S.R.h,S.lin,cvu,locs);
        else
            acc = plateAccuracy(S.Pin,Res,S.R.h,S.lin,cvu,locs);
        end
        o = [o, acc.lines];
        o{end+1} = '';
    end

    function o = ptReactions(Res)
        % support reactions, load and reaction sums, spring forces, equilibrium error, warnings (showPlateText)
        o = {};
        o{end+1} = 'Support reactions (force exerted by the support on the plate):';
        o{end+1} = '  row   Rx[N]        Ry[N]        Rz[N]        Mbx[N.mm]    Mby[N.mm]';
        for q = 1:numel(Res.consRow)
            o{end+1} = sprintf('  C%-2d %12.4g %12.4g %12.4g %12.4g %12.4g',Res.consRow(q),Res.react(q,:)); %#ok<AGROW>
        end
        o{end+1} = sprintf('Sum of loads    Fx,Fy,Fz = %.4g, %.4g, %.4g N',Res.sumLoad);
        o{end+1} = sprintf('Sum of reactions Rx,Ry,Rz = %.4g, %.4g, %.4g N',Res.sumReact);
        sp = Res.springF; sc = max(norm(Res.sumLoad),1e-12);
        if norm(sp) > 0, o{end+1} = sprintf('Weak stabilisation springs carry Fx,Fy = %.3g, %.3g N (should be ~0)',sp); end
        o{end+1} = sprintf('Equilibrium error (all force components) = %.2e %% of the load',100*norm(Res.sumLoad + Res.sumReact + [sp 0])/sc);
        for q = 1:numel(Res.warn), o{end+1} = ['WARNING: ' Res.warn{q}]; end %#ok<AGROW>
    end

    function o = ptSandwich(Rec)
        % sandwich failure modes of the plate (showPlateText)
        o = {};
        if any(S.R.Me.Ez(S.L.mat) > 0)
            pr_ = 0; if ~isempty(S.Pin.press), pr_ = max(abs(S.Pin.press(:,1))); end
            fp_ = 0; if ~isempty(S.Pin.pts), fp_ = max(abs(S.Pin.pts(:,5))); end
            sfp = plateSandwich(Rec,S.R,S.L,pr_,fp_,edCW.Value,min(S.Pin.a,S.Pin.b));
            o{end+1} = 'SANDWICH FAILURE MODES (elastic estimates, worst element; shear factor from the equilibrium shear stress):';
            for q = 1:numel(sfp.name), o{end+1} = sprintf('  %-40s FI = %8.3f at (%.1f, %.1f)  [%s]',sfp.name{q},sfp.FI(q),sfp.x(q),sfp.y(q),ternary(sfp.FI(q) >= 1,'FAILED','safe')); end %#ok<AGROW>
            for q = 1:numel(sfp.note), o{end+1} = ['  NOTE: ' sfp.note{q}]; end %#ok<AGROW>
            o{end+1} = '  Ply criteria do not apply to the core; debonding: delamination index at the face/core interface. Set a contact width to check point loads.';
        end
    end

    function o = ptNotchEvidence(Res,Rec)
        % notched strength (one circular hole) and the trust notes of resultEvidence (showPlateText)
        o = {};
        hasNs_ = edNs0.Value > 0 && ~isempty(S.Pin.cut) && size(S.Pin.cut,1) == 1 && S.Pin.cut(1,1) == 2;
        if hasNs_
            nsp = notchedStrength(S.R,edNs0.Value,2*S.Pin.cut(1,4),S.Pin.b,edNd0.Value,edNa0.Value);
            o{end+1} = sprintf('NOTCHED STRENGTH along x (Whitney-Nuismer, gross section): point stress %.4g MPa (d0 = %g mm), average stress %.4g MPa (a0 = %g mm); Kt infinite %.3g, finite width %.3g. Only as good as d0, a0: they must come from a test on this laminate.',nsp.PSC,edNd0.Value,nsp.ASC,edNa0.Value,nsp.KT,nsp.KTW);
        end
        ctxE = struct('plate',true,'a',S.Pin.a,'b',S.Pin.b,'large',isfield(Res,'nl'),'rzt',isfield(Res,'psx'),'nlshear',isfield(Res,'secant'),'contact',edCW.Value,'biaxial',any(Rec.Nx < 0 & Rec.Ny < 0) || max(abs(Rec.Nxy)) > 0.1*max(abs(Rec.Nx)));
        if hasNs_, ctxE.notch = [2*S.Pin.cut(1,4) edNs0.Value edNd0.Value edNa0.Value abs(S.Pin.cut(1,3) - S.Pin.b/2)]; end
        evP = resultEvidence(S.R,S.L,ctxE); o = [o evP.lines];
        S.evBad = evP.nBad;
    end

    function ppPreview(ax,A,B)
        % model preview before a solve: mesh lines and title (refreshPlatePlots)
        if cbTri.Value
            try, mt_ = triPreviewMesh(); patch(ax,'Faces',mt_.elems,'Vertices',mt_.X,'FaceColor','none','EdgeColor',[.8 .8 .8]); catch, end
        elseif cbQuad.Value
            try
                mq_ = plateSkewMesh(quadCorners(),linspace(0,1,round(edNx.Value) + 1),linspace(0,1,round(edNy.Value) + 1));
                patch(ax,'Faces',mq_.quads,'Vertices',mq_.X,'FaceColor','none','EdgeColor',[.8 .8 .8]);
            catch
            end
        else
            [gxs,gys] = gridLines();
            for xv = gxs, plot(ax,[xv xv],[0 B],'-','Color',[.88 .88 .88]); end
            for yv = gys, plot(ax,[0 A],[yv yv],'-','Color',[.88 .88 .88]); end
        end
        title(ax,sprintf('Model: constraints and loads  (uniform pressure %g MPa)',edP.Value));
    end

    function [f,v,Res] = ppResult(ax)
        % colour map of the shown result field (refreshPlatePlots)
        Res = S.plt; f = ddField.Value; if f == 22, f = 1; end
        if f <= 5
            flds = {Res.w,Res.u,Res.v,Res.bx,Res.by}; v = flds{f};
        else
            v = elemField(f); if isGenMesh(Res), v = reshape(plateSPR(Res.mesh,v(:)),[],1); end   % general mesh: smoothed nodal values (patch recovery, roadmap X59), as the 3D map
        end
        quadRes = isGenMesh(Res);
        lim = fieldLimits(f,v);
        if f <= 5 && ~quadRes
            contourf(ax,Res.X,Res.Y,v,linspace(lim(1),lim(2),21),'LineStyle','none');
        else
            fc_ = {'flat','interp'}; fcol = fc_{1 + quadRes};             % general meshes: nodal values of every field, smooth colours
            patch(ax,'Faces',Res.nodes,'Vertices',[Res.X(:) Res.Y(:)],'FaceVertexCData',v(:), ...
                'FaceColor',fcol,'EdgeColor','none');
        end
        if f >= 18 && ~ismember(f,24:26), colormap(ax,'jet'); else, colormap(ax,'parula'); end
        clim(ax,lim); colorbar(ax);
    end

    function tt_ = ppTitle(f,v,Res)
        % title of the shown field: layer and surface, numerical-noise note (refreshPlatePlots)
        nt_ = {'',' (smoothed: patch recovery)'}; tt_ = [ddField.Items{f} nt_{1 + (f > 5 & isGenMesh(Res))}];
        if f >= 12 && f <= 17
            if ddPly.Value == 0, tt_ = [tt_ ' - critical ply']; else, tt_ = [tt_ sprintf(' - layer %d',ddPly.Value)]; end
            tt_ = [tt_ ', ' lower(ddSurf.Items{ddSurf.Value})];
        end
        vv = v(isfinite(v)); ref_ = plateGroupRef(f,Res,S.rec);
        if ddCS.Value == 1 && ref_ > 0 && ~isempty(vv) && max(abs(vv)) <= 1e-6*ref_
            tt_ = [tt_ '  (~0: numerical noise, colours neutral)'];
        end
    end

    function ppCutouts(ax,A,B)
        % cutouts (removed regions): rectangles, V-notches, circles (refreshPlatePlots)
        dcu = tblCut.Data;                                                  % cutouts (removed regions)
        for r = 1:size(dcu,1)
            if ~dcu{r,1}, continue; end
            v = cell2mat(dcu(r,3:6));
            if strcmp(dcu{r,2},cutShapes{1})
                xr = [min(v(1),v(3)) max(v(1),v(3)) max(v(1),v(3)) min(v(1),v(3))];
                yr = [min(v(2),v(4)) min(v(2),v(4)) max(v(2),v(4)) max(v(2),v(4))];
            elseif startsWith(dcu{r,2},'V-notch')
                try gn_ = plateNotchOutline(A,B,v(1),v(2),v(3),v(4),notchEdge(dcu{r,2})); xr = gn_.poly(:,1)'; yr = gn_.poly(:,2)'; catch MEn_, text(ax,A/2,B/2,MEn_.message,'Color',[0.75 0 0],'HorizontalAlignment','center','FontWeight','bold'); continue; end
            else
                tc = linspace(0,2*pi,73); xr = v(1) + v(3)*cos(tc); yr = v(2) + v(3)*sin(tc);
            end
            patch(ax,xr,yr,[0.85 0.85 0.85],'EdgeColor',[0.4 0.4 0.4],'LineWidth',1.2);
        end
    end

    function ppEdgeLoad(ax,A,B,dq,r,v)
        % an edge line load: thick line on its edge part and its label (refreshPlatePlots)
        ed = find(strcmp({'Left','Right','Bottom','Top'},dq{r,3}),1);
        if v(1) == 0 && v(3) == 0, s1 = 0; s2 = []; else, s1 = min(v(1),v(3)); s2 = max(v(1),v(3)); end
        if ed <= 2, Lt_ = B; else, Lt_ = A; end
        if isempty(s2), s2 = Lt_; end
        switch ed
            case 1, xx = [0 0]; yy = [s1 s2];
            case 2, xx = [A A]; yy = [s1 s2];
            case 3, xx = [s1 s2]; yy = [0 0];
            otherwise, xx = [s1 s2]; yy = [B B];
        end
        plot(ax,xx,yy,'-','Color',[0.85 0 0.55],'LineWidth',5);
        text(ax,mean(xx),mean(yy),sprintf(' q=(%g,%g,%g)',v(5),v(6),v(7)),'FontSize',8,'Color',[0.85 0 0.55]);
    end

    function ppPatchLoad(ax,v,ty)
        % a pressure or in-plane patch: shaded rectangle and its label (refreshPlatePlots)
        x1 = min(v(1),v(3)); x2 = max(v(1),v(3)); y1 = min(v(2),v(4)); y2 = max(v(2),v(4));
        patch(ax,[x1 x2 x2 x1],[y1 y1 y2 y2],[1 .7 .2],'FaceAlpha',0.25,'EdgeColor',[.9 .5 0],'LineStyle','--');
        if startsWith(ty,'Pressure'), lab = sprintf('p=%g',v(7)); else, lab = sprintf('q=(%g,%g)',v(5),v(6)); end
        text(ax,(x1+x2)/2,(y1+y2)/2,lab,'HorizontalAlignment','center','FontSize',8,'Color',[.7 .35 0]);
    end

    function ppConstraints(ax,A,B)
        % constraints: point markers or lines, selection highlight, labels just outside the plate (refreshPlatePlots)
        dc = tblC.Data;
        for r = 1:size(dc,1)
            if ~dc{r,1}, continue; end
            xy = cell2mat(dc(r,4:7)); fl = cell2mat(dc(r,8:12)); col = consColor(dc{r,2});
            sel = ismember(r,S.selC);
            if hypot(xy(3)-xy(1),xy(4)-xy(2)) < 1e-9*max(A,B)
                mk = ppMarker(fl);
                if sel, plot(ax,xy(1),xy(2),'o','MarkerSize',20,'Color',[1 .8 0],'LineWidth',2); end
                plot(ax,xy(1),xy(2),mk,'MarkerSize',10,'MarkerFaceColor',col,'MarkerEdgeColor','k');
            else
                if sel, plot(ax,xy([1 3]),xy([2 4]),'-','Color',[1 .85 0],'LineWidth',10); end
                plot(ax,xy([1 3]),xy([2 4]),'-','Color',col,'LineWidth',3.5);
            end
            mid = [mean(xy([1 3])) mean(xy([2 4]))]; dv = mid - [A B]/2;            % label just outside the plate
            if norm(dv) > 0, dv = dv/norm(dv); end
            lp = mid + 0.05*max(A,B)*dv;
            text(ax,lp(1),lp(2),sprintf('C%d',r),'FontSize',9,'FontWeight','bold','Color',0.7*col, ...
                'BackgroundColor','w','EdgeColor',col,'Margin',1,'HorizontalAlignment','center');
        end
    end

    function ppDistLoads(ax,A,B)
        % distributed loads: edge lines and patches of the enabled rows (refreshPlatePlots)
        dq = tblQ.Data;
        for r = 1:size(dq,1)
            if ~dq{r,1}, continue; end
            v = cell2mat(dq(r,4:10)); ty = dq{r,2};
            if startsWith(ty,'Edge')
                ppEdgeLoad(ax,A,B,dq,r,v);
            else
                ppPatchLoad(ax,v,ty);
            end
        end
    end

    function mk = ppMarker(fl)
        % marker of a point constraint: fixed square, w-only triangle, free circle, other diamond (ppConstraints)
        if all(fl), mk = 's'; elseif isequal(fl,[0 0 1 0 0]), mk = '^'; elseif ~any(fl), mk = 'o'; else, mk = 'd'; end
    end

    function dm0 = apMaterials(dm0)
        % material table of an older model padded to the current columns (applyModel)
        if size(dm0,2) == 20     % model saved before the G13/G23 inputs existed: legacy estimates G13 = G12, G23 = E2/2.8
            for r0 = 1:size(dm0,1), dm0(r0,21:22) = {dm0{r0,4}, dm0{r0,3}/2.8}; end
        end
        if size(dm0,2) == 22, dm0(:,23:24) = {0};  end                   % model saved before the sandwich core inputs existed
        if size(dm0,2) == 24, roO = shearLawData(dm0(:,1)); roO(isnan(roO)) = 0; dm0(:,25:26) = num2cell(roO); end   % saved before E8: the old name lookup as K, n
        if size(dm0,2) == 26     % saved before the Puck parameters existed (roadmap X56): library values by name, else 0 = none
            lbP_ = materialLibrary(''); [tfP_,ixP_] = ismember(dm0(:,1),lbP_(:,2)); pkP_ = zeros(size(dm0,1),2); pkP_(tfP_,:) = cell2mat(lbP_(ixP_(tfP_),29:30)); dm0(:,27:28) = num2cell(pkP_);
        end
        if size(dm0,2) == 28     % saved before the in-situ data existed (roadmap X56): library beta and in-situ flag by name, else 0
            lbI_ = materialLibrary(''); [tfI_,ixI_] = ismember(dm0(:,1),lbI_(:,2)); isI_ = zeros(size(dm0,1),2); isI_(tfI_,:) = cell2mat(lbI_(ixI_(tfI_),31:32)); dm0(:,29:30) = num2cell(isI_);
        end
    end

    function apEnv(in)
        % environment, temperature gradient, moisture diffusion and free-edge settings of a model (applyModel)
            cbHT.Value = logical(in.env.on); edT.Value = in.env.T; edTsf.Value = in.env.Tsf;
            if isfield(in.env,'dTz'), edDTz.Value = in.env.dTz; edK3.Value = in.env.k3; else, edDTz.Value = 0; edK3.Value = ''; end   % old models: uniform temperature
            if isfield(in.env,'moist'), edMoist.Value = in.env.moist; edRH.Value = in.env.RH; edDays.Value = in.env.days; edFaces.Value = in.env.faces; edD3.Value = in.env.D3; edMm.Value = in.env.Mm; else, edMoist.Value = 'uniform'; end   % old models: uniform moisture
if isfield(in,'fe'), edFB.Value = in.fe.b; end
    end

    function apStudy(in)
        % study settings of a model (roadmap F2, F4; older models keep the defaults) (applyModel)
if isfield(in,'study'), st = in.study; ddStK.Value = st.kind; ddStP.Value = st.par; edStT.Value = st.target; edStF.Value = st.from; edStTo.Value = st.to; edStN.Value = st.n; ddStO.Value = st.out; edStD.Value = st.delta;
    if isfield(st,'rv'), tbRv.Data = st.rv; edMcN.Value = st.mcN; edSeed.Value = st.seed; cbUlt.Value = st.ult; end   % stage B settings (older models: defaults)
    edCorr.Value = ''; if isfield(st,'corr'), edCorr.Value = st.corr; end                                              % roadmap F4 stage B
    if isfield(st,'data'), edDat.Value = st.data; cbMod.Value = st.modcv; end                                         % stage C settings
end
    end

    function apLayupOpt(in)
        % layup optimisation settings of a model (roadmap F3) (applyModel)
if isfield(in,'lo'), lo = in.lo; ddLoO.Value = lo.obj; edLoN.Value = lo.plies; edLoM.Value = lo.mat; edLoT.Value = lo.t; edLoSF.Value = lo.sf; edLoC.Value = lo.contig;
    cbLo10.Value = lo.min10; cbLoOut.Value = lo.outer; cbLo09.Value = lo.n090; edLoS.Value = lo.share; edLoMN.Value = lo.mn;
    if isfield(lo,'ang'), edLoA.Value = lo.ang; end
end
    end

    function apFail(in)
        % failure settings of a model (old models: linear shear) (applyModel)
            ddCrit.Value = in.fail.crit; edF12.Value = in.fail.f12;
            for q = 1:7, cbMech(q).Value = logical(in.fail.mechOn(q)); ddMech(q).Value = in.fail.mechCrit(q); end
            edPhi.Value = in.fail.phi0; edD.Value = in.fail.d; edIfss.Value = in.fail.ifss; edVf.Value = in.fail.vf;
            edLe.Value = in.fail.le; cbGeo.Value = logical(in.fail.geo); edZl.Value = in.fail.zl; edEta.Value = in.fail.eta;
            cbNlShear.Value = isfield(in.fail,'nlShear') && logical(in.fail.nlShear);   % old models: linear shear
    end

    function apPlate(in)
        % plate settings of a model (older models: defaults for the newer inputs) (applyModel)
            edA.Value = in.plate.a; edB.Value = in.plate.b; edNx.Value = in.plate.nx; edNy.Value = in.plate.ny;
            edP.Value = in.plate.p; cbPHT.Value = logical(in.plate.hygro); cbStab.Value = logical(in.plate.stab);
            if isfield(in.plate,'notched'), edNs0.Value = in.plate.notched(1); edNd0.Value = in.plate.notched(2); edNa0.Value = in.plate.notched(3); edCW.Value = in.plate.contact; ddShear.Value = shearItem(in.plate.eqShear); else, edNs0.Value = 0; edCW.Value = 0; ddShear.Value = 'k'; end   % older models
            if isfield(in.plate,'theory'), ddTheory.Value = in.plate.theory; else, ddTheory.Value = 'fsdt'; end   % old models: first-order shear theory
            apPlateMesh(in);
            S.rectAB = []; if cbQuad.Value || cbTri.Value, edA.Enable = 'off'; edB.Enable = 'off'; else, edA.Enable = 'on'; edB.Enable = 'on'; end   % a loaded model brings its own a, b
    end

    function apPlateMesh(in)
        % mesh settings of a model (older models: defaults for the newer inputs) (apPlate)
            ddOrder.Value = 4; if isfield(in.plate,'order'), ddOrder.Value = in.plate.order; end   % old models: 4-node elements
            if isfield(in.plate,'mesh'), ddMesh.Value = in.plate.mesh; edTarget.Value = in.plate.target; else, ddMesh.Value = 'manual'; end   % old models: manual mesh
            if isfield(in.plate,'gx'), ddGx.Value = in.plate.gx; ddGy.Value = in.plate.gy; edGr.Value = in.plate.gr; else, ddGx.Value = 'uniform'; ddGy.Value = 'uniform'; end   % old models: uniform mesh
            if isfield(in.plate,'map'), cbMap.Value = logical(in.plate.map(1)); edMn1.Value = in.plate.map(2); edMn2.Value = in.plate.map(3); edMnr.Value = in.plate.map(4); edMgr.Value = in.plate.map(5); else, cbMap.Value = false; end   % old models: standard mesh
            if isfield(in.plate,'quad'), q_ = in.plate.quad; cbQuad.Value = logical(q_(1)); edQ2x.Value = q_(2); edQ2y.Value = q_(3); edQ3x.Value = q_(4); edQ3y.Value = q_(5); edQ4x.Value = q_(6); edQ4y.Value = q_(7); else, cbQuad.Value = false; end
            if isfield(in.plate,'tri'), cbTri.Value = logical(in.plate.tri(1)); edTriH.Value = in.plate.tri(2); ddTri.Value = in.plate.tri(3); tblOut.Data = in.plate.outline; else, cbTri.Value = false; end   % models before X51: no free outline
    end

    function apReproduce(m)
        % re-run the loaded model and say whether its results reproduce the saved ones (applyModel)
        msg = ''; now_ = collectResults(); dv = 0;
        if ~isempty(m.results.lam)
            d = compareResults(m.results.lam,now_.lam); dv = max(dv,d);
            msg = sprintf('%s Laminate: max relative deviation %.1e.',msg,d);
        end
        if ~isempty(m.results.plate)
            solvePlate(); now_ = collectResults();
            if startsWith(plStatus.Text,'Warning') || isempty(now_.plate)
                msg = sprintf('%s The plate did not solve.',msg); dv = Inf;
            else
                d = compareResults(m.results.plate,now_.plate); dv = max(dv,d);
                msg = sprintf('%s Plate: max deviation %.1e.',msg,d);
            end
        end
        if dv < 1e-6
            status.Text = ['Model loaded. Results reproduce the saved ones.' msg]; status.FontColor = [0 0.5 0];
        else
            status.Text = ['Model loaded. Results do NOT reproduce the saved ones.' msg]; status.FontColor = [0.8 0.4 0];
        end
    end

    function toggleInputs()
        % hide / show the laminate input panel to give the results more room
        if btnInputs.Value
            left.Visible = 'off'; root.ColumnWidth = {0,'1x'}; btnInputs.Text = 'Show input panel';
        else
            left.Visible = 'on'; root.ColumnWidth = inputsW; btnInputs.Text = 'Hide input panel';
        end
    end

    function onTabChange()
        % the plate tab needs the width: hide the inputs there, show them again on the other tabs
        btnInputs.Value = (tabs.SelectedTab == tPlt); toggleInputs();
    end

    function fitWindow()
        try fig.WindowState = 'maximized'; catch
            s_ = get(groot,'ScreenSize'); fig.Position = [1 1 s_(3) s_(4)-40];
        end
    end

    function applyScale()
        % scale all text of the window (default 0.85 on screens lower than 800 px)
        sc = ddScale.Value; hs = findall(fig,'-property','FontSize');
        for k = 1:numel(hs)
            try
                if ~isappdata(hs(k),'baseFS'), setappdata(hs(k),'baseFS',hs(k).FontSize); end
                hs(k).FontSize = max(6,round(getappdata(hs(k),'baseFS')*sc));
            catch
            end
        end
    end

    function tidyAxes()
        % titles left-aligned and not larger than the labels, so the axes toolbar does not hide them
        hs = [axS ax3 axT axSG axSM axFB axFE axH1 axH2 axH3 axH4 axE axP axPl axPl3];
        for k = 1:numel(hs)
            try, hs(k).TitleHorizontalAlignment = 'left'; catch, end %#ok<NOCOMMA>
            try, hs(k).TitleFontSizeMultiplier = 1; catch, end %#ok<NOCOMMA>
        end
    end

    function showGuide()
        dlg = uifigure('Name','Plate & constraints - guide','Position',figPos(860,660));
        gg = uigridlayout(dlg,[1 1]);
        uitextarea(gg,'Value',plateGuideText(),'Editable','off','FontName','Courier New','FontSize',12);
    end

    function applyTooltips()
        % all hover texts in ONE place: tooltipTable() (text-matched controls) + direct handles below
        tt = tooltipTable();
        for q = 1:size(tt,1)
            h = findall(fig,'Text',tt{q,1});
            for k = 1:numel(h), try, h(k).Tooltip = tt{q,2}; catch, end, end %#ok<NOCOMMA>
        end
        direct = {tblC,['Constraint table. A tick means that motion is LOCKED.' newline ...
                'u: displacement along x | v: along y | w: along z (deflection)' newline ...
                'bx: rotation of the normal in the x-z plane (about y) | by: in the y-z plane (about x)' newline ...
                'bz (in-plane rotation) is not modelled. Editing a tick switches Type to Custom.']; ...
            tblP,'Point loads: x,y position; Fx,Fy,Fz forces [N]; Mbx,Mby moments [N.mm] conjugate to bx,by'; ...
            tblCut,'Cutouts: rectangles (corners x1,y1,x2,y2), circles (centre xc,yc and radius in the third value) or V-notches (root point x,y, opening angle in deg, root radius; the shape names the notched edge, plain V-notch opens to the nearest edge). Elements whose centre lies inside are removed; constrain the new edges yourself'; ...
            ddCutPre,'Ready-made non-rectangular shapes (replace the cutout table)'; ...
            tblQ,'Patch pressure / in-plane patch (corners x1,y1,x2,y2) and edge line loads (s1..s2 along the edge; 0..0 = whole edge)'; ...
            tblM,'Project materials. Scroll right for strengths, expansion coefficients, Tg0, density, Zt and ILSS'; ...
            tblL,'Layers from bottom (row 1) to top: material, fibre angle from x [deg], thickness [mm]'; ...
            edA,'Plate length along x [mm]'; edB,'Plate width along y [mm]'; ...
            edNx,'Elements along x (2-100)'; edNy,'Elements along y (2-100)'; ...
            ddTheory,'First-order shear theory (FSDT) is the default. Refined zigzag theory (RZT) lets the in-plane displacement kink at every ply interface: checked against 3-D elasticity, sandwich 0.7 % (FSDT 3.4 %) at side / h = 4, stresses 0.4 % (FSDT 14 %) at 10. Linear static on the rectangular grid only'; ...
            ddMesh,'Manual: the grading above. Auto, scenario rules: small elements at holes, cutouts, notch roots, point loads and supports, clamped or fixed edges (same element count; size ratio as set). Auto, error target: also solves, estimates the error and refines until the target is met (rectangular grid; free outline, four-sided plate and exact hole mesh: Zienkiewicz-Zhu estimate, roadmap X7 / X53)'; ...
            edTarget,'Target of the estimated discretisation error in the energy norm [%] (accuracy policy: 5 % for local stresses)'; ...
            ddGx,'Mesh grading along x: small elements where the stresses change fastest (edges, supports, loads, holes)'; ddGy,'Mesh grading along y'; edGr,'Ratio of the largest to the smallest element along a graded direction (1 = uniform, 3-6 is typical; more than about 10 makes elements slender)'; ...
            edP,'Uniform pressure [MPa = N/mm^2], positive along +z'; edNm,'Number of eigen modes to compute (1-20)'; ...
            ddPre,'Standard support layouts. Press Apply preset to use the selected one'; ...
            ddMode,'What a mouse click on the plate view does'; ...
            ddPlace,'Constraint type created when click mode = place point constraint'; ...
            cbSnap,'Round the clicked position to the nearest mesh node'; ...
            ddField,'Field shown in the 2D map and in the 3D height map'; ...
            ddView3,'True deformed shape: displacements times the scale factor, equal axes, colour = selected field. Height map: z = selected field'; edScale3,'Factor applied to the displacements in the deformed view; 0 = automatic (largest displacement = 10 percent of the longer side)'; chkBands,'Discrete colour bands instead of a smooth colour scale'; chkMark,'Mark the largest and smallest value of the displayed field (stress extremes often sit at singularities: mesh dependent)'; ...
            cbNL,'Geometrically nonlinear static analysis (von Karman: membrane stretching, moderate rotations). Needed when the deflection exceeds a fraction of the thickness. Not available together with hygrothermal loads.'; edNLsteps,'Number of equal load steps (a step that does not converge is halved automatically)'; ...
            edNLimp,'Initial geometric imperfection (roadmap X79): largest deflection [mm] of a stress-free initial shape equal to the lowest linear buckling mode of the load case (e.g. 0.001 to 0.01 x thickness). Needed to follow buckling and postbuckling under in-plane compression (a perfect plate stays flat). Used with large deflection only.'; ...
            edPx1,'Path start x [mm]'; edPy1,'Path start y [mm]'; edPx2,'Path end x [mm]'; edPy2,'Path end y [mm]'; ...
            ddCS,'Consistent: calm colours for almost-constant fields. Full range: min..max. Symmetric: centred on zero'; ...
            ddPly,'Ply used by the ply-stress fields (Critical ply = worst ply in each element)'; ...
            ddSurf,'Bottom or top surface of the selected ply'; ...
            ddEig,'Eigen mode shown after a frequency or buckling analysis'; ...
            ddCrit,'Failure criterion used for failure indices, envelopes and plate maps'; ...
            ddEnv,'All criteria / selected only / % difference of every criterion to the selected one (reveals small differences)'; ...
            edF12,'Tsai-Wu interaction factor F12* (normally -0.5, |F12*| < 1)'; ...
            cbHT,'Switch the thermal / moisture environment on (strains, residual stress, degradation)'; ...
            cbDeg,'Reduce matrix-dominated properties with temperature and moisture (needs Tg0 > 23 in the material table)'};
        for q = 1:size(direct,1)
            try, direct{q,1}.Tooltip = direct{q,2}; catch, end %#ok<NOCOMMA>
        end
    end

    function tt_ = fieldTitle(f)
        % title text of field f (name + unit + ply/surface for ply-based fields)
        tt_ = ddField.Items{f};
        if f >= 12 && f <= 17
            if ddPly.Value == 0, tt_ = [tt_ ' - critical ply']; else, tt_ = [tt_ sprintf(' - layer %d',ddPly.Value)]; end
            tt_ = [tt_ ', ' lower(ddSurf.Items{ddSurf.Value})];
        end
    end

    function cmName = fieldColormap(f)
        if f >= 18 && ~ismember(f,24:26), cmName = 'jet'; else, cmName = 'parula'; end
    end

    function drawTrueDeformed(f)
        % true deformed shape: nodes moved by scale*(u,v,w), colour = selected field, undeformed outline dashed, z vertical
        ax = drawAxes(); Res = S.plt; info = plateFieldInfo(f);
        if f <= 5, flds = {Res.w,Res.u,Res.v,Res.bx,Res.by}; Cn = flds{f};
        elseif isfield(Res,'quad') && Res.quad, Cn = plateSPR(Res.mesh,reshape(elemField(f),[],1));
        else, Cn = elem2node(elemField(f),Res.nx,Res.ny);
        end
        s = plateDeformScale(Res,edScale3.Value)*S.animF; Rd = Res; if ~isempty(S.animRes), Rd = S.animRes; end   % animation frame: scale from the full result, shape of the frame
        V = [reshape(Rd.X + s*Rd.u,[],1) reshape(Rd.Y + s*Rd.v,[],1) reshape(s*Rd.w,[],1)];
        act = plateClipMask(Res,cutNow());                         % section cut (roadmap C5): same rule in every 3D view
        lim = fieldLimits(f,Cn); if ~(lim(2) > lim(1)), lim = lim(1) + [-1 1]; end
        hP = patch(ax,'Faces',Res.nodes(act,:),'Vertices',V,'FaceVertexCData',Cn(:),'FaceColor','interp', ...
            'EdgeColor',[.5 .5 .5],'EdgeAlpha',0.25);
        hP.Annotation.LegendInformation.IconDisplayStyle = 'off';      % keep the surface out of the legend
        hold(ax,'on');
        Eb = plateBoundary(Res); xn = Res.X(:); yn = Res.Y(:);
        px = [xn(Eb(:,1)) xn(Eb(:,2)) NaN(size(Eb,1),1)]'; py = [yn(Eb(:,1)) yn(Eb(:,2)) NaN(size(Eb,1),1)]';
        plot3(ax,px(:),py(:),zeros(numel(px),1),'k--','LineWidth',1,'DisplayName','undeformed outline');
        if chkMark.Value
            used = false(numel(Cn),1); nd = Res.nodes(act,:); used(nd(:)) = true; Cu = Cn(:); Cu(~used) = NaN;
            [vmx,imx] = max(Cu); [vmn,imn] = min(Cu);
            plot3(ax,V(imx,1),V(imx,2),V(imx,3),'^','MarkerSize',9,'MarkerFaceColor','w','MarkerEdgeColor','k', ...
                'DisplayName',sprintf('max %.4g',vmx));
            plot3(ax,V(imn,1),V(imn,2),V(imn,3),'v','MarkerSize',9,'MarkerFaceColor','k','MarkerEdgeColor','w', ...
                'DisplayName',sprintf('min %.4g',vmn));
        end
        hold(ax,'off');
        nb = 256; if chkBands.Value, nb = 12; end
        colormap(ax,feval(fieldColormap(f),nb)); clim(ax,lim);
        cb = colorbar(ax); cb.Label.String = sprintf('%s [%s]',info.name,info.unit); cb.Label.Interpreter = 'none';
        ax.CameraUpVector = [0 0 1]; applyView(ax); daspect(ax,[1 1 1]); grid(ax,'on'); box(ax,'on');
        ax.XTickMode = 'auto'; ax.YTickMode = 'auto'; ax.ZTickMode = 'auto';
        xlabel(ax,'x [mm]'); ylabel(ax,'y [mm]'); zlabel(ax,'z [mm]');
        styleLegend(ax,3);
        tt_ = fieldTitle(f); if f > 5, tt_ = [tt_ nodalNote(Res)]; end
        title(ax,sprintf('%s | deformed shape, displacements x %.4g',tt_,s),'Interpreter','none');
    end

    function queryAt(x,y)
        % node and element query (roadmap C5): everything at the clicked point, shown on top of the plate report
        if isempty(S.plt) || isempty(S.rec), plStatus.Text = 'Query: solve the plate first.'; return; end
        q = plateQuery(S.plt,S.rec,x,y); n = numel(S.L.t); isCore = S.R.Me.Ez(S.L.mat(:)) > 0;
        o = {sprintf('QUERY at (%.4g, %.4g):',x,y)};
        if q.node > 0, o{end+1} = sprintf('  node %d at (%.4g, %.4g): u = %.4g, v = %.4g, w = %.5g mm, beta_x = %.4g, beta_y = %.4g rad',q.node,q.xn,q.yn,q.u,q.v,q.w,q.bx,q.by); end
        if q.elem == 0
            o{end+1} = '  no element here (hole, cutout or outside the plate)';
        else
            o{end+1} = sprintf('  element %d, centre (%.4g, %.4g): Nx, Ny, Nxy = %.4g, %.4g, %.4g N/mm; Mx, My, Mxy = %.4g, %.4g, %.4g N.mm/mm',q.elem,q.xc,q.yc,q.Nx,q.Ny,q.Nxy,q.Mx,q.My,q.Mxy);
            o{end+1} = sprintf('  max failure index %.3f (critical ply %d), min strength ratio %.3f, delamination index %.3f',q.FImax,q.crit,q.SRmin,q.delMax);
            for k = 1:n
                nm_ = sprintf('%g%s',S.L.th(k),deg); if isCore(k), nm_ = 'core'; end
                o{end+1} = sprintf('    ply %d (%s): sigma_1 %.4g / %.4g, sigma_2 %.4g / %.4g, tau_12 %.4g / %.4g MPa (bottom / top), FI %.3f', ...
                    k,nm_,q.sg1(2*k-1),q.sg1(2*k),q.sg2(2*k-1),q.sg2(2*k),q.st12(2*k-1),q.st12(2*k),q.FIply(k)); %#ok<AGROW>
            end
        end
        S.queryLines = [o, {''}]; showPlateText();
        plStatus.Text = sprintf('Query at (%.4g, %.4g): node %d, element %d: see the top of the plate report.',x,y,q.node,q.elem); plStatus.FontColor = [0 0 0];
    end

    function c = cutNow()
        % section cut of the 3D views (roadmap C2, C5)
        c = []; if ddCut.Value > 1, c = [ddCut.Value - 1, edCut.Value]; end
    end

    function onViewPreset()
        if ddView3p.Value == 5, S.view3Keep = axPl3.View; end       % keep mine: start from the view on screen
        drawDeformed();
    end

    function applyView(ax)
        % camera of the 3D views (roadmap C5); "keep mine" keeps the last view on screen, so a rotation by hand survives a redraw
        switch ddView3p.Value
            case 2, v = [0 90];
            case 3, v = [0 0];
            case 4, v = [90 0];
            case 5, v = S.view3Keep; if isempty(v), v = [-35 30]; end
            otherwise, v = [-35 30];
        end
        view(ax,v);                                                  % view first, then the up vector: never parallel to the view, even for a kept top view
        if abs(abs(v(2)) - 90) < 1e-6, ax.CameraUpVector = [0 1 0]; else, ax.CameraUpVector = [0 0 1]; end
    end

    function frames = playAnim(record)
        % animation (roadmap C3) in the 3D view: a vibration mode oscillates, a buckling mode grows, a static result is ramped up
        frames = {}; isMode = ddField.Value == 22 && ~isempty(S.eig);
        if ~isMode && isempty(S.plt), plStatus.Text = 'Animation: solve the plate or run Natural frequencies / Buckling first.'; plStatus.FontColor = [0.75 0 0]; return; end
        [vals,nl,note] = animPlan(isMode,round(edAnimN.Value));
        S.animStop = false; hf = [];
        if record, hf = figure('Visible','off','Position',[0 0 900 600],'Color','w'); S.animAx = axes(hf); end
        drawDeformed(); lim = axis(drawAxes());                      % limits of the full result, kept for every frame so the view does not jump
        [frames,k,note] = animLoop(vals,nl,lim,record,note);
        if ~isempty(hf), delete(hf); end
        S.animF = 1; S.animRes = []; S.animAx = []; drawDeformed();   % back to the full result, in the app
        plStatus.Text = sprintf('Animation: %d frames%s.',k,note); plStatus.FontColor = [0 0.5 0];
    end

    function [vals,nl,note] = animPlan(isMode,n)
        % frame values of playAnim: mode factors, times (transient), load steps (large deflection) or a linear ramp; nl: frames are stored states
        note = '';
        if isMode
            kinds = {'grow','mode'}; Fr = plateAnimFrames(kinds{1 + strcmp(S.eig.kind,'modal')},n); vals = Fr.f; nl = false;
        elseif isfield(S.plt,'trans')                              % transient (roadmap E7): frames are times, states from plateAtStep
            vals = linspace(0,S.plt.trans.ts(end),n); nl = true; note = sprintf(' (time 0 to %.3g s)',S.plt.trans.ts(end));
        elseif isfield(S.plt,'nl') && isfield(S.plt.nl,'Uhist')
            Fr = plateAnimFrames('steps',n,S.plt.nl.lambda); vals = Fr.lam; nl = true;
        else
            Fr = plateAnimFrames('grow',n); vals = Fr.f; nl = false;
            if isfield(S.plt,'nl'), note = ' (no stored load steps in this result: linear ramp; solve again for the real steps)'; end
        end
    end

    function [frames,k,note] = animLoop(vals,nl,lim,record,note)
        % draws the frames of playAnim (k = frames drawn; a failing frame stops the loop with a note); hf is playAnim's recording figure
        frames = {}; k = 0;
        try
            for k = 1:numel(vals)
                if S.animStop, break; end
                if nl, S.animRes = plateAtStep(S.plt,vals(k)); else, S.animF = vals(k); end
                drawDeformed(); axis(drawAxes(),lim); drawnow;
                if record, fr = getframe(hf); frames{end+1} = fr.cdata; else, pause(1/edAnimFps.Value); end %#ok<AGROW>
            end
        catch ME
            note = [' - stopped: ' ME.message];
        end
    end

    function ax = drawAxes()
        % the 3D view, or the hidden figure that records an animation (capturing the app window takes seconds per frame)
        ax = axPl3; if ~isempty(S.animAx), ax = S.animAx; end
    end

    function stopAnim()
        S.animStop = true;
    end

    function exportAnim()
        [f,p] = uiputfile({'*.gif','GIF animation';'*.mp4','MP4 video'},'Export animation','animation.gif'); if isequal(f,0), return; end
        frames = playAnim(true);
        if isempty(frames), return; end
        try
            animWrite(fullfile(p,f),frames,edAnimFps.Value);
            plStatus.Text = sprintf('Animation saved: %s (%d frames).',fullfile(p,f),numel(frames)); plStatus.FontColor = [0 0.5 0];
        catch ME
            plStatus.Text = ['Warning: animation not saved: ' ME.message]; plStatus.FontColor = [0.75 0 0];
        end
    end

    function drawSolid(f)
        % real thickness (roadmap C2): one layer per ply, walls on the free edges and on the cut; colour by ply, fibre angle or field
        ax = drawAxes(); Res = S.plt; n = numel(S.L.t); N = numel(Res.X); s = plateDeformScale(Res,edScale3.Value);
        isCore = S.R.Me.Ez(S.L.mat(:)) > 0; [td,cf,ex] = solidThickness(Res,isCore);
        cut = cutNow();
        Rd = Res; if ~isempty(S.animRes), Rd = S.animRes; end; Sd = plateSolid(Rd,S.R,struct('scale',s*S.animF,'cut',cut,'zDraw',ex*(S.R.z(1) + [0; cumsum(td)]))); V = Sd.V; F = Sd.F;
        if ~any(~Sd.wall), text(ax,0.5,0.5,'Nothing is left after the cut: move the cut position.','Units','normalized','HorizontalAlignment','center'); title(ax,'Real thickness'); return; end
        if isfield(Res,'quad') && Res.quad, nodal = @(v) reshape(plateSPR(Res.mesh,v(:)),[],1); else, nodal = @(v) reshape(elem2node(v,Res.nx,Res.ny),[],1); end
        ttl = sprintf('thickness x %.3g, displ. x %.3g',ex,s); if cf < 1, ttl = sprintf('%s, core drawn x %.2g',ttl,cf); end
        if ddSolidCol.Value == 1
            ttl = solidPlyColour(ax,F,V,Sd,isCore,n,ttl);
        elseif ddSolidCol.Value == 2
            Ca = cell2mat(arrayfun(@(k) angColor(S.L.th(k)),Sd.ply,'UniformOutput',false)); Ca(isCore(Sd.ply),:) = 0.75;   % a core has no fibre angle
            patch(ax,'Faces',F,'Vertices',V,'FaceVertexCData',Ca,'FaceColor','flat','EdgeColor',[.3 .3 .3],'EdgeAlpha',0.2);
            ttl = ['Fibre angle (colour as the ply stack, core grey) | ' ttl];
        else
            ttl = solidFieldColour(ax,f,Res,Sd,V,F,N,n,nodal,ttl);
        end
        ax.CameraUpVector = [0 0 1]; applyView(ax); daspect(ax,[1 1 1]); grid(ax,'on'); box(ax,'on');
        ax.XTickMode = 'auto'; ax.YTickMode = 'auto'; ax.ZTickMode = 'auto';
        xlabel(ax,'x [mm]'); ylabel(ax,'y [mm]'); zlabel(ax,'z [mm] (thickness exaggerated)');
        title(ax,strsplit(ttl,' | '),'Interpreter','none');                % two lines: the panel is narrow
    end

    function [td,cf,ex] = solidThickness(Res,isCore)
        % drawn ply thicknesses, core factor and thickness exaggeration of the real-thickness view (drawSolid)
        td = S.L.t(:); cf = 1;
        if edExag.Value == 0 && any(isCore)                     % auto, sandwich: the core is drawn as thick as the faces together, else the faces are hairlines
            cf = min(1,sum(td(~isCore))/sum(td(isCore))); td(isCore) = cf*td(isCore);
        end
        ex = edExag.Value; if ex == 0, ex = max(1,0.05*max(Res.a,Res.b)/sum(td)); end   % auto: the thickness shows as 5 % of the plate size
    end

    function ttl = solidPlyColour(ax,F,V,Sd,isCore,n,ttl)
        % real-thickness view coloured by ply, the core grey (drawSolid)
        patch(ax,'Faces',F,'Vertices',V,'FaceVertexCData',Sd.ply,'FaceColor','flat','EdgeColor',[.3 .3 .3],'EdgeAlpha',0.2);
        cm = lines(7); if n > 7, cm = turbo(n); else, cm = cm(1:n,:); end; cm(isCore,:) = 0.75;   % one colour per ply (lines has only 7), the core grey
        colormap(ax,cm); clim(ax,[0.5 n + 0.5]); cb = colorbar(ax); cb.Ticks = 1:n; cb.Label.String = 'ply (1 = bottom)'; ttl = ['Plies | ' ttl];
    end

    function ttl = solidFieldColour(ax,f,Res,Sd,V,F,N,n,nodal,ttl)
        % real-thickness view coloured by field f: per ply through the thickness (fields 12-18) or the same at every depth (drawSolid)
        if any(f == 12:18)                                  % through-thickness field: each ply its own bottom and top value, the top face at the chosen z
            C = zeros(size(V,1),1); zi = S.R.z;
            for k = 1:n
                C((2*k - 2)*N + (1:N)) = nodal(plateFieldAtZ(S.rec,S.R,f,zi(k),k)); C((2*k - 1)*N + (1:N)) = nodal(plateFieldAtZ(S.rec,S.R,f,zi(k + 1),k));
            end
            zc = zi(end); if ~isempty(edSolidZ.Value), zc = min(max(edSolidZ.Value,zi(1)),zi(end)); end; nt = nnz(~Sd.wall)/2;
            V = [V; V(end - N + 1:end,:)]; F(1:nt,:) = F(1:nt,:) + N; C = [C; nodal(plateFieldAtZ(S.rec,S.R,f,zc))];
            info = plateFieldInfo(f); ttl = sprintf('%s through the plies, top at z = %.3g mm | %s',info.name,zc,ttl);
        else                                                % no variation through the thickness here
            if f <= 5, flds = {Res.w,Res.u,Res.v,Res.bx,Res.by}; Cn = flds{f}(:); else, Cn = nodal(elemField(f)); end
            C = Cn(Sd.node); ttl = sprintf('%s (same at every depth) | %s',fieldTitle(f),ttl);
        end
        patch(ax,'Faces',F,'Vertices',V,'FaceVertexCData',C,'FaceColor','interp','EdgeColor',[.3 .3 .3],'EdgeAlpha',0.2);
        lim = fieldLimits(f,C); if ~(lim(2) > lim(1)), lim = lim(1) + [-1 1]; end
        nb = 256; if chkBands.Value, nb = 12; end
        info = plateFieldInfo(f); colormap(ax,feval(fieldColormap(f),nb)); clim(ax,lim); cb = colorbar(ax); cb.Label.String = sprintf('%s [%s]',info.name,info.unit); cb.Label.Interpreter = 'none';
    end

    function drawDeformed()
        % 3D height map of the SAME field that is selected in the "Show" list
        ax = resetAxes3();
        f = ddField.Value;
        if f == 22 && ~isempty(S.eig), drawEigMode(ax); return; end
        if isempty(S.plt)
            text(ax,0.5,0.5,'Solve the plate to see the 3D map of the selected field','Units','normalized','HorizontalAlignment','center');
            ax.XTick = []; ax.YTick = []; ax.ZTick = []; title(ax,'3D field map'); return;
        end
        if f == 22, f = 1; end
        if ddView3.Value == 1, drawTrueDeformed(f); return; end
        if ddView3.Value == 3, drawSolid(f); return; end
        Res = S.plt; info = plateFieldInfo(f);
        [Z,lim] = heightMapZ(f,Res);
        ax.XTickMode = 'auto'; ax.YTickMode = 'auto'; ax.ZTickMode = 'auto';
        patch(ax,'Faces',Res.nodes(plateClipMask(Res,cutNow()),:),'Vertices',[Res.X(:) Res.Y(:) Z(:)],'FaceVertexCData',Z(:),'FaceColor','interp','EdgeColor',[.5 .5 .5],'EdgeAlpha',0.3);   % patch on every mesh, so the cut applies
        colormap(ax,fieldColormap(f)); clim(ax,lim); zlim(ax,lim); colorbar(ax);
        applyView(ax); grid(ax,'on'); box(ax,'on');
        xlabel(ax,'x [mm]'); ylabel(ax,'y [mm]'); zlabel(ax,sprintf('%s [%s]',info.name,info.unit),'Interpreter','none');
        tt_ = fieldTitle(f); if f > 5, tt_ = [tt_ nodalNote(Res)]; end
        title(ax,tt_,'Interpreter','none');
    end

    function ax = resetAxes3()
        % the 3D view cleared for a redraw (drawDeformed)
        if ddView3p.Value == 5 && isempty(S.animAx), S.view3Keep = axPl3.View; end   % keep mine: remember a rotation by hand before redrawing
        ax = drawAxes(); cla(ax); try, colorbar(ax,'off'); catch, end %#ok<NOCOMMA>
        ax.XLimMode = 'auto'; ax.YLimMode = 'auto'; ax.ZLimMode = 'auto'; daspect(ax,'auto'); try, legend(ax,'off'); catch, end %#ok<NOCOMMA>
    end

    function drawEigMode(ax)
        % normalised mode shape in the 3D view (drawDeformed)
        Eg = S.eig; ax.XTickMode = 'auto'; ax.YTickMode = 'auto'; ax.ZTickMode = 'auto';
        eigDraw(ax,S.animF,false);
        colormap(ax,'jet'); clim(ax,[-1 1]); zlim(ax,[-1.1 1.1]); colorbar(ax);
        applyView(ax); grid(ax,'on'); box(ax,'on');
        xlabel(ax,'x [mm]'); ylabel(ax,'y [mm]'); zlabel(ax,'normalised mode shape [-]');
        title(ax,Eg.titles{ddEig.Value},'Interpreter','none');
    end

    function [Z,lim] = heightMapZ(f,Res)
        % nodal values of field f for the height map and their colour limits; an animation frame scales or replaces a displacement (drawDeformed)
        quadRes = isfield(Res,'quad') && Res.quad;
        if f <= 5
            flds = {Res.w,Res.u,Res.v,Res.bx,Res.by}; Z = flds{f};
        elseif quadRes
            Z = plateSPR(Res.mesh,reshape(elemField(f),[],1));        % general mesh: superconvergent patch recovery (roadmap X58)
        else
            Z = elem2node(elemField(f),Res.nx,Res.ny);        % element values averaged to the nodes
        end
        lim = fieldLimits(f,Z);
        if f <= 5, Z = S.animF*Z; if ~isempty(S.animRes), fn_ = {'w','u','v','bx','by'}; Z = S.animRes.(fn_{f}); end, end   % animation frame, axes of the full result
    end

end   % ============================ end of main function ======================
