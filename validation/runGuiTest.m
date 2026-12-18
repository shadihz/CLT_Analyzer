function results = runGuiTest(verbose,group,~)
% RUNGUITEST  scripted test of the workflow GUI (CLT_Laminate_Analyzer, plan W2b; rows GV1-GV165, GV170-GV192). Needs a display.
%   results = runGuiTest(verbose)  opens the workflow window, drives the controls by Tag; texts of the old v2 GUI are compared through
%   the golden files in validation/golden/gui (recorded from it in plan W2b S8a). Closes only its own windows. Table: Test, Pass, Detail.
%   results = runGuiTest(verbose,group)  runs one group of checks only, e.g. 'plateClickChecks'.
%   runGuiTest(verbose,'record') / runGuiTest(verbose,group,'record')  writes the current GUI's texts into those golden files (after an
%   intended text change; model files of the old GUI stay as they are: they are test inputs).
% Module: validation (public)
if nargin < 1, verbose = true; end
if nargin > 2 || (nargin > 1 && strcmp(group,'record')), setappdata(0,'cltGuiRecord',true); cR = onCleanup(@() rmappdata0('cltGuiRecord')); end
if nargin > 1 && ~strcmp(group,'record'), results = finish(feval(str2func(group)),verbose); return; end
old = findall(0,'Type','figure'); CLT_Laminate_Analyzer(); drawnow;
fig = setdiff(findall(0,'Type','figure'),old); closer = onCleanup(@() delete(setdiff(findall(0,'Type','figure'),old)));
rows = cell(0,3);
if ~isscalar(fig)
    rows(end+1,:) = check('GV1 v3 opens one window',false,sprintf('%d new windows',numel(fig)));
    results = finish(rows,verbose); return
end
tg = @(t) findall(fig,'Tag',t);
mn = findall(fig,'Type','uimenu'); top = mn(arrayfun(@(m) isa(m.Parent,'matlab.ui.Figure'),mn));
ok = isequal(sort({top.Text}),sort({'File','View','Help'})) && all(arrayfun(@(k) ~isempty(tg(sprintf('v3Step%d',k))),1:4)) ...
    && ~isempty(tg('v3Status')) && ~isempty(tg('v3Next')) && ~isempty(tg('v3Ex1'));
rows(end+1,:) = check('GV1 v3 opens one window: File / View / Help menus, four workflow steps, status line, Next button, example menu',ok,'shell');

m = getappdata(fig,'model'); R0 = modelLaminate(modelNew());
ok = startsWith(tg('v3Status').Text,'Analysis OK') && ~isempty(m) && abs(tg('v3Ex').UserData/R0.Ex - 1) < 1e-12 && abs(tg('v3Gxy').UserData/R0.Gxy - 1) < 1e-12;
rows(end+1,:) = check('GV2 (G1) start-up analyses example 1: status OK, Ex and Gxy shown equal modelLaminate of the default model (rel 1e-12)',ok,tg('v3Status').Text);

tL = tg('v3Layers'); d0 = tL.Data; n0 = size(d0,1);
selRow(tL,2); push1(tg('v3LayAdd')); dA = tL.Data;
okA = size(dA,1) == n0 + 1 && isequal(dA(3,:),{d0{2,1},0,d0{2,3}});
selRow(tL,3); push1(tg('v3LayDelete')); okD = isequal(tL.Data,d0);
selRow(tL,1); push1(tg('v3LayDown')); dW = tL.Data; okW = isequal(dW([2 1],:),d0(1:2,:));
selRow(tL,2); push1(tg('v3LayUp')); okU = isequal(tL.Data,d0);
push1(tg('v3LayMirror')); okM = isequal(tL.Data,[d0; flipud(d0)]);
setLayers(fig,d0);
m = getappdata(fig,'model');
rows(end+1,:) = check('GV3 (G85) layup buttons Add / Delete / Up / Down / Mirror give the expected layer lists and write the model',okA && okD && okW && okU && okM && isequal(m.layers,d0),'layup table');

ex0 = tg('v3Ex').UserData; editCell(tL,1,2,30); ex1 = tg('v3Ex').UserData;
bt = findall(fig,'Type','uibutton'); noAn = ~any(strcmpi({bt.Text},'Analyze'));
editCell(tL,1,2,d0{1,2});
rows(end+1,:) = check('GV4 an edited angle re-analyses at once (Ex changes) and the window has no Analyze button',ex1 ~= ex0 && noAn && tg('v3Ex').UserData == ex0,'updates as you type');

m = getappdata(fig,'model'); cards = findall(tg('v3Cards'),'Type','uilabel'); ct = strjoin(string({cards.Text}),' | ');
ok = all(arrayfun(@(k) contains(ct,m.mats{k,1}),1:size(m.mats,1))) && contains(ct,'E1 ');
rows(end+1,:) = check('GV5 the material cards list every project material with E1 / E2 / G12',ok,char(ct));

push1(tg('v3MatOpen')); lib = findall(0,'Tag','v3Library');
if isscalar(lib)
    rows = [rows; libraryChecks(fig,lib)];
    delete(lib);
else
    rows(end+1,:) = check('GV6 library window opens from Materials...',false,'no window with Tag v3Library');
end

push1(tg('v3Step4')); m = getappdata(fig,'model'); n = size(m.layers,1);
sT = tg('v3StressTab'); fT = tg('v3FailTab'); ok = ~isempty(sT) && size(sT.Data,1) == 2*n && ~isempty(fT) && size(fT.Data,1) == n;
for a = {'v3StressG','v3StressM','v3FailBar','v3FailEnv','v3StiffLine','v3StiffPolar','v3Hyg1','v3Hyg2','v3Hyg4','v3Lay3D','v3LayTop'}
    ax = tg(a{1}); ok = ok && ~isempty(ax) && ~isempty(ax.Children);
end
rp = tg('v3Report'); ok = ok && ~isempty(rp) && numel(rp.Value) > 10;
rows(end+1,:) = check('GV10 Results > Laminate: stress table 2 x plies, failure table, envelope, stiffness, environment and layup plots drawn, report filled',ok,'results pages');

m = getappdata(fig,'model'); [Ra,La,Ma] = modelLaminate(m); [Rb,Lb,Mb] = modelLaminate(m);
ok = isequaln(Ra,Rb) && isequaln(La,Lb) && isequaln(Ma,Mb) && isequaln(m.res.R,Ra);
rows(end+1,:) = check('GV13 modelLaminate is pure: twice the same result, equal to the results the window shows',ok,'model struct');

okS = true;
for k = 1:4
    push1(tg('v3Step1')); for j = 2:k, push1(tg('v3Next')); end
    okS = okS && getappdata(fig,'step') == k && strcmp(tg(sprintf('v3Step%d',k)).FontWeight,'bold') && strcmp(tg(sprintf('v3Page%d',k)).Visible,'on');
end
rows(end+1,:) = check('GV14 Next walks steps 1 -> 4 and the workflow column marks the current step',okS,'workflow');

rows = [rows; loadsChecks(fig)];
push1(tg('v3MatOpen')); lib = findall(0,'Tag','v3Library');
if isscalar(lib), rows = [rows; hygChecks(fig,lib)]; delete(lib); end
delete(fig); rows(end+1,:) = identityCheck();
rows(end+1,:) = envIdentityCheck();
rows = [rows; failIdentityChecks()];
rows = [rows; failUiChecks()];
rows = [rows; freeEdgeChecks()];
rows = [rows; plateInputChecks()];
rows = [rows; plateIdentityChecks()];
rows = [rows; plateViewChecks()];
rows = [rows; plateClickChecks()];
rows = [rows; studyChecks()];
rows = [rows; scatterChecks()];
rows = [rows; layupOptChecks()];
rows = [rows; zoneChecks()];
rows = [rows; massChecks()];
rows = [rows; feRerankChecks()];
rows = [rows; stackChecks()];
rows = [rows; fileChecks()];
rows = [rows; menuChecks()];
rows = [rows; portLamChecks()];
rows = [rows; portPlateChecks()];
rows = [rows; portQuadChecks()];
rows = [rows; portTriChecks()];
rows = [rows; portHoleChecks()];
rows = [rows; branchChecks()];
rows(end+1,:) = traceRow(rows);
results = finish(rows,verbose);
end

function row = traceRow(rows)
% GV161: every id of the old runGuiTest (frozen in validation/golden/gui/g_ids.txt) is named in a row title of this run (plan W2b S8)
ids = strtrim(splitlines(fileread(fullfile(fileparts(mfilename('fullpath')),'golden','gui','g_ids.txt')))); ids = ids(~cellfun(@isempty,ids));
miss = setdiff(ids,regexp(strjoin(rows(:,1)',' '),'(?<=\W)G\d+[a-z]?(?=\W)','match'));
row = check(sprintf('GV161 every one of the %d rows of the old runGuiTest is named in a row title (traceability)',numel(ids)),isempty(miss),['missing: ' strjoin(miss,' ')]);
end

function [fig,c] = newV3()
% a fresh v3 window, closed (with its library window) by the returned cleanup
before = findall(0,'Type','figure'); CLT_Laminate_Analyzer(); drawnow; fig = setdiff(findall(0,'Type','figure'),before);
c = onCleanup(@() delete([fig(:); findall(0,'Tag','v3Library')]));
end

function k = mcol(p)
% column of material property p in the model's material table (name first)
S = materialSchema(); k = find(strcmp({S.prop},p)) + 1;
end

function rows = portLamChecks()
% GV109-GV122: ports of old runGuiTest rows (plan W2b S8a): laminate, materials, and plate results that follow their inputs
rows = cell(0,3); [d,cS] = guiStubs(); [fig,c2] = newV3(); tg = @(t) findall(fig,'Tag',t); st = tg('v3Status'); %#ok<ASGLU>
m = getappdata(fig,'model'); m.env.on = true; m.env.moist = 'diffusion'; m.env.days = 30; n = size(m.mats,1);
m.matHyg = table(m.mats(:,1),zeros(n,1),1e-6*ones(n,1),1.2*ones(n,1),'VariableNames',{'name','k3','D3','Mm'}); setappdata(fig,'model',m); setLayers(fig,m.layers);
push1(tg('v3Step4')); pickList(tg('v3ResPages'),4); ax = [tg('v3Hyg1') tg('v3Hyg2') tg('v3Hyg3') tg('v3Hyg4')]; ok = true;
for v = 4:5
    pickList(tg('v3HygView'),v); t = arrayfun(@(a) strjoin(cellstr(a.Title.String),' '),ax,'UniformOutput',false);
    k = find(contains(t,ternary(v == 4,'Moisture profile','Moisture uptake')),1); ok = ok && ~isempty(k) && ~isempty(findall(ax(k),'Type','line'));
end
pickList(tg('v3HygView'),3); t = arrayfun(@(a) strjoin(cellstr(a.Title.String),' '),ax,'UniformOutput',false); k = find(contains(t,'vs moisture'),1); okS = false;
if ~isempty(k), l = findall(ax(k),'Type','line'); okS = ~isempty(l) && max(l(1).YData) - min(l(1).YData) > 0; end
rows(end+1,:) = check('GV109 (G54) diffusion: moisture profile and uptake plots are drawn, and the moisture sweep plot still varies with M',ok && okS && startsWith(st.Text,'Analysis OK'),st.Text);
pickList(tg('v3HygView'),1); m = getappdata(fig,'model'); m.env.on = false; m.env.moist = 'uniform'; m.matHyg.D3(:) = 0; m.matHyg.Mm(:) = 0; setappdata(fig,'model',m); setLayers(fig,m.layers);
fI = fullfile(d,'mat.csv'); fid = fopen(fI,'w'); fprintf(fid,['material,property,value,sd,n,unit,source\nImpGr,E1,127.5,2.1,12,GPa,lab report 7\nImpGr,E2,9.3,,,GPa,\nImpGr,G12,5.0,,,GPa,\n' ...
    'ImpGr,nu12,0.3,,,,\nImpGr,Xt,2200,110,18,MPa,\nImpGr,Xc,1400,,,MPa,\nImpGr,Yt,60,4,20,MPa,\nImpGr,Yc,220,,,MPa,\nImpGr,S,90,,,MPa,\n']); fclose(fid);
push1(tg('v3MatOpen')); lib = findall(0,'Tag','v3Library'); lt = @(t) findall(lib,'Tag',t);
setappdata(0,'cltGuiTestFile',fI); push1(lt('libImport')); uL = fullfile(d,'userlib.csv'); setappdata(0,'cltUserLibrary',uL); push1(lt('libSaveMine')); okL = false;
if isfile(uL), lb = materialLibrary(uL); i = find(strcmp(lb(:,2),'ImpGr'),1); okL = ~isempty(i) && strcmp(lb{i,24},'lab report 7'); end
rmappdata0('cltUserLibrary');
rows(end+1,:) = check('GV110 (G78) imported materials saved to my library appear in the library (source as notes)',okL && any(strcmp(getappdata(fig,'model').mats(:,1),'ImpGr')),st.Text);
fN = fullfile(fileparts(mfilename('fullpath')),'benchmarks','sources','NCP-RP-2009-028-Rev-B-HEXCEL-8552-IM7-Uni-SAR-4-16-2019.pdf');
if isfile(fN)                                                                    % the NCAMP report PDF is not in git
    n0 = size(getappdata(fig,'model').mats,1); set(lt('matBasis'),'Value',true); setappdata(0,'cltGuiTestFile',fN); push1(lt('libImport')); set(lt('matBasis'),'Value',false);   % read at import, no callback
    m = getappdata(fig,'model'); i = find(strcmp(m.mats(:,1),'Hexcel 8552 IM7 Unidirectional (RTD)'),1);
    rows(end+1,:) = check('GV111 (G79) import from an NCAMP report PDF: three environments added, strengths as B-basis take the report''s B-basis (RTD Xt 345.66 ksi)', ...
        size(m.mats,1) == n0 + 3 && ~isempty(i) && abs(m.mats{i,mcol('Xt')}/(345.66*6.894757) - 1) < 1e-6 && contains(st.Text,'Imported 3 material') && contains(st.Text,'NCAMP'),st.Text);
else
    rows(end+1,:) = check('GV111 (G79) import from an NCAMP report PDF (SKIPPED: the PDF is not in validation/benchmarks/sources)',true,'not in git');
end
delete(lib); tL = tg('v3Layers'); push1(tg('v3Step1')); okU = ~getappdata(fig,'stale'); n1 = tL.Data{1,1}; editCell(tL,1,1,'ImpGr');   % okU: the status still shows the import message
okZ = contains(st.Text,'ImpGr') && contains(st.Text,'Zt') && contains(st.Text,'not given'); s81 = st.Text; editCell(tL,1,1,n1);
rows(end+1,:) = check('GV112 (G81) imported materials without Zt, GIc, GIIc: unused they do not block the analysis, used in a layer the message names them',okU && okZ && startsWith(st.Text,'Analysis OK'),s81);
fm = fullfile(d,'m.mat'); setappdata(0,'cltGuiTestFile',fm); mi = tg('v3MenuSave'); mi.MenuSelectedFcn(mi,[]); drawnow;
mO = loadModel(fm); mt = mO.inputs.layers{1,1}; mO.inputs.materials = mO.inputs.materials(:,1:24); mO.inputs.materials(strcmp(mO.inputs.materials(:,1),mt),1) = {'Old 3501'};
mO.inputs.layers(strcmp(mO.inputs.layers(:,1),mt),1) = {'Old 3501'}; mO.inputs.fail.nlShear = true; fO = fullfile(d,'old.mat'); saveModel(fO,mO);
setappdata(0,'cltGuiTestFile',fO); mi = tg('v3MenuOpen'); mi.MenuSelectedFcn(mi,[]); drawnow; m = getappdata(fig,'model'); i = find(strcmp(m.mats(:,1),'Old 3501'),1);
rows(end+1,:) = check('GV113 (G84) a model saved before E8 with nonlinear shear on opens with the old name lookup as K, n', ...
    ~isempty(i) && size(m.mats,2) == 30 && isequal(cell2mat(m.mats(i,[mcol('K12') mcol('n12')])),shearLawData({'Old 3501'})) && m.nlShear,st.Text);
mi = tg('v3Ex1'); mi.MenuSelectedFcn(mi,[]); push1(tg('v3MatOpen')); lib = findall(0,'Tag','v3Library'); lt = @(t) findall(lib,'Tag',t); mn = matNames();
push1(lt('libScopeLibrary')); pickList(lt('libList'),mn.T700); sT = lt('libSource').Text; pickList(lt('libList'),mn.AS4W); sW = lt('libSource').Text; delete(lib);
rows(end+1,:) = check('GV114 (G127) library window: T700 is marked typical, unsourced; AS4/3501-6 (WWFE-I) is not and names its source',contains(sT,'typical, unsourced') && ~contains(sW,'unsourced') && contains(sW,'Soden, Hinton, Kaddour 1998'),[sT ' | ' sW]);
push1(tg('v3Step4')); pickList(tg('v3ResPages'),2); aE = tg('v3FailEnv'); pickList(tg('v3EnvView'),3);
okE = startsWith(strjoin(cellstr(aE.Title.String),' '),'Difference to') && numel(findall(aE,'Type','line')) >= 6; pickList(tg('v3EnvView'),1); x1 = aE.XLim; pickList(tg('v3EnvView'),4); okE = okE && ~isequal(aE.XLim,x1); pickList(tg('v3EnvView'),1);
rows(end+1,:) = check('GV115 (G137) failure envelope views: difference to the selected criterion (six curves) and zoomed to it (other limits)',okE,strjoin(cellstr(aE.Title.String),' '));
setEd(tg('v3PlP'),0.1); push1(tg('v3PlSolve')); a = plFailLine(fig); m = getappdata(fig,'model'); i = find(strcmp(m.mats(:,1),m.layers{1,1}),1); s0 = m.mats(i,:);
for p = {'Yt','Yc','S'}, m.mats{i,mcol(p{1})} = 4*m.mats{i,mcol(p{1})}; end; setappdata(fig,'model',m); setLayers(fig,m.layers); b = plFailLine(fig); push1(tg('v3PlSolve')); c = plFailLine(fig);
rows(end+1,:) = check('GV116 (G17) changing a strength updates the failure load of the kept plate solution',~isempty(a) && ~strcmp(a,b) && strcmp(b,c),[a ' | ' b]);
m = getappdata(fig,'model'); m.mats(i,:) = s0; setappdata(fig,'model',m); setLayers(fig,m.layers);
push1(tg('v3PlModal')); okM = ~isempty(getappdata(fig,'model').res.plate); m = getappdata(fig,'model'); m.mats{i,mcol('rho')} = 4*m.mats{i,mcol('rho')}; setappdata(fig,'model',m); setLayers(fig,m.layers);
rows(end+1,:) = check('GV117 (G18) changing the density clears the natural frequencies',okM && isempty(getappdata(fig,'model').res.plate),st.Text);
m = getappdata(fig,'model'); m.mats(i,:) = s0; m.mats(i,[mcol('K12') mcol('n12')]) = {100,5}; setappdata(fig,'model',m); setBox(tg('v3NlShear'),true); setEd(tg('v3PlP'),0.001);
push1(tg('v3PlSolve')); okS = startsWith(st.Text,'Solved') && ~isempty(getappdata(fig,'model').res.plate);
m = getappdata(fig,'model'); m.mats(i,[mcol('K12') mcol('n12')]) = {120,6}; setappdata(fig,'model',m); setLayers(fig,m.layers);
rows(end+1,:) = check('GV118 (G92) a new shear law (option 7 on, K, n set) invalidates the plate result of the old one',okS && isempty(getappdata(fig,'model').res.plate),st.Text);
m = getappdata(fig,'model'); m.mats(i,:) = s0; setappdata(fig,'model',m); setBox(tg('v3NlShear'),false);
setEd(tg('v3Crit'),7); push1(tg('v3PlSolve')); r = strjoin(cellstr(tg('v3PlReport').Value),newline); s7 = st.Text; setEd(tg('v3Crit'),4);
rows(end+1,:) = check('GV119 (G125b) the plate failure check runs with Puck and names it',startsWith(s7,'Solved') && contains(r,'FAILURE CHECK (Puck'),s7);
setEd(tg('v3PlShear'),'equilibrium'); push1(tg('v3PlSolve')); okQ = contains(strjoin(cellstr(tg('v3PlReport').Value),newline),'Transverse shear stiffness: equilibrium');
setEd(tg('v3PlShear'),'abaqus'); push1(tg('v3PlSolve')); okQ = okQ && startsWith(st.Text,'Solved') && contains(strjoin(cellstr(tg('v3PlReport').Value),newline),'Transverse shear stiffness: ABAQUS rule'); setEd(tg('v3PlShear'),'k');
rows(end+1,:) = check('GV120 (G146) transverse-shear rule list: equilibrium and ABAQUS rule (Theory Guide 3.6.8) solve and the plate text names the rule',okQ,st.Text);
setEd(tg('v3PlShear'),'3d'); push1(tg('v3PlSolve')); okD = startsWith(st.Text,'Solved') && contains(strjoin(cellstr(tg('v3PlReport').Value),newline),'Transverse shear stiffness: 3-D matched'); setEd(tg('v3PlShear'),'k');
rows(end+1,:) = check('GV170 transverse-shear list: 3-D matched (roadmap X92) solves and the plate text names the rule',okD,st.Text);
rows(end+1,:) = check('GV121 (G148) the transverse-shear list says which rule to choose for thick laminates (tooltip; 3-D check of X89)',contains(tg('v3PlShear').Tooltip,'pure +-theta'),'tooltip');
rows(end+1,:) = check('GV122 (G154) the finite-strain check box says where it is validated and that a load maximum may stop the solve after buckling (tooltip)',contains(tg('v3PlGreen').Tooltip,'load maximum'),'tooltip');
% GV164 / GV165 (X91 stage B): arc-length check box, status of an arc-length solve, refusal with the transient analysis, animation by steps
box(tg('v3PlNL'),true); box(tg('v3PlArc'),true); push1(tg('v3PlSolve')); s162 = st.Text; ok162 = isequal(getappdata(fig,'model').plate.nlin.arc,true);
push1(tg('v3PlTransient')); s162t = st.Text; push1(tg('v3PlSolve'));
pickList(tg('v3ResPages'),12); setEd(tg('v3PlFrames'),6); push1(tg('v3PlPlay')); s163 = st.Text; box(tg('v3PlArc'),false); box(tg('v3PlNL'),false);
rows(end+1,:) = check('GV164 (X91) arc-length check box: sets plate.nlin.arc, its tooltip says it passes load maxima, a pressure plate solves to the full load with the status naming the path, the transient analysis is refused, the finite-strain tooltip points to it', ...
    ok162 && startsWith(s162,'Solved (large deflection, arc length') && contains(tg('v3PlArc').Tooltip,'load maxima') && contains(s162t,'arc-length path is for the static') && contains(tg('v3PlGreen').Tooltip,'arc-length'),[s162 ' | ' s162t]);
rows(end+1,:) = check('GV165 (X91) animation of an arc-length result runs over the solved steps',contains(s163,'6 frames') && contains(s163,'arc-length path'),s163);
end

function rows = branchChecks()
% GV172, GV173 (X102 stage B): the bifurcation list, its refusal under load control, and the status of a perfect compressed plate
rows = cell(0,3); [fig,c,tg,st] = plateWin(); %#ok<ASGLU>
b = tg('v3PlBranch'); ok = isscalar(b) && contains(b.Tooltip,'arc-length');
if ok, setEd(b,'switch'); box(tg('v3PlNL'),true); push1(tg('v3PlSolve')); sR = st.Text; ok = strcmp(getappdata(fig,'model').plate.nlin.branch,'switch') && contains(sR,'needs the arc-length path'); else, sR = 'no list'; end
if ok, setEd(b,'detect'); box(tg('v3PlArc'),true); push1(tg('v3PlSolve')); sD = st.Text; ok = startsWith(sD,'Solved (large deflection, arc length') && ~contains(sD,'bifurcation'); else, sD = ''; end
box(tg('v3PlArc'),false); box(tg('v3PlNL'),false);
rows(end+1,:) = check('GV172 (X102) bifurcation list: tooltip names the arc-length path, sets plate.nlin.branch, ''switch branch'' with load control shows the refusal, ''detect'' on the arc path solves a pressure plate with the status unchanged (no critical point)',ok,[sR ' | ' sD]);
m = edHuModel(false); m.plate.nlin.imp = 0; m.plate.nlin.green = false; m.plate.nlin.branch = 'detect'; setappdata(fig,'model',m); setLayers(fig,m.layers);
push1(tg('v3PlSolve')); sL = st.Text; m = getappdata(fig,'model'); m.plate.nlin.arc = true; m.plate.nlin.branch = 'switch'; setappdata(fig,'model',m);
push1(tg('v3PlSolve')); sS = st.Text;
rows(end+1,:) = check('GV173 (X102) perfect compressed plate (Hu 1995 Fig. 4 model, no imperfection): load control with ''detect'' says the bifurcation was passed, the arc path with ''switch'' says where the branch was switched', ...
    contains(sL,'bifurcation passed at load factor') && contains(sS,'branch switched at load factor'),[sL ' | ' sS]);
end

function [fig,c,tg,st] = plateWin()
% a fresh v3 window on Analysis > Plate, with its Tag finder and status line
[fig,c] = newV3(); tg = @(t) findall(fig,'Tag',t); st = tg('v3Status'); push1(tg('v3Step3')); pickList(tg('v3AnaList'),2);
end

function s = plRep(fig)
s = strjoin(cellstr(findall(fig,'Tag','v3PlReport').Value),newline);
end

function plSet(fig,f,v)
% one field of m.plate (the solver reads the model)
m = getappdata(fig,'model'); m.plate.(f) = v; setappdata(fig,'model',m);
end

function box(cb,v)
% setBox / setEd, except for the inputs disconnected on purpose in the RED run of plan W2b S8b (appdata cltGuiTestRed: Tags)
if isappdata(0,'cltGuiTestRed') && ismember(cb.Tag,getappdata(0,'cltGuiTestRed')), return; end
if isa(cb,'matlab.ui.control.CheckBox'), setBox(cb,v); else, setEd(cb,v); end
end

function rows = portQuadChecks()
% GV139-GV142: ports of old runGuiTest rows (plan W2b S8b): the four-sided plate
rows = cell(0,3); [fig,c2,tg,st] = plateWin(); rp = @() plRep(fig); %#ok<ASGLU>
box(tg('v3PlQuad'),true); push1(tg('v3PlAddEdgeLoad')); n = size(getappdata(fig,'model').plate.distLoads,1); editCell(tg('v3PlCons'),1,2,'Fixed (all DOF)'); push1(tg('v3PlSolve'));
rows(end+1,:) = check('GV139 (G43) the four-sided plate solves with an edge line load',startsWith(st.Text,'Solved') && contains(rp(),'Quadrilateral plate'),st.Text);
editCell(tg('v3PlDist'),n,8,-10); push1(tg('v3PlBuckle')); okB = startsWith(st.Text,'buckle analysis done') && contains(rp(),'BUCKLING') && contains(rp(),'general mesh');
push1(tg('v3PlModal')); pickList(tg('v3ResPages'),12);
a3 = tg('v3PlAx3'); setEd(tg('v3PlField'),22); okM = startsWith(st.Text,'modal analysis done') && contains(rp(),'NATURAL FREQUENCIES') && contains(rp(),'general mesh') && ~isempty(a3.Children) && ~isempty(tg('v3PlFieldMap').Children) && contains(char(a3.Title.String),'Mode 1'); setEd(tg('v3PlField'),1);
rows(end+1,:) = check('GV140 (G106) four-sided plate: buckling under a compressive edge load and natural frequencies run, the report names the general mesh, the mode shape is drawn on the mesh in both views',okB && okM,st.Text);
setEd(tg('v3PlMesh'),'error'); setEd(tg('v3PlTarget'),10); okS = contains(tg('v3PlMeshInfo').Text,'start mesh'); push1(tg('v3PlSolve'));
rows(end+1,:) = check('GV141 (G115) four-sided plate: Auto error target adapts the mesh at Solve, the report lists the rounds (Zienkiewicz-Zhu estimate) and the mesh line names the start mesh', ...
    okS && startsWith(st.Text,'Solved') && contains(rp(),'ADAPTIVE MESH') && contains(rp(),'Zienkiewicz-Zhu') && contains(rp(),'Quadrilateral plate'),st.Text);
setEd(tg('v3PlMesh'),'manual'); box(tg('v3PlNL'),true); push1(tg('v3PlSolve')); s145 = st.Text; r145 = rp(); box(tg('v3PlNL'),false);
rows(end+1,:) = check('GV142 (G145) four-sided plate (parallelogram) with all DOF fixed on its inclined first support edge solves with large deflection (edge frames)',startsWith(s145,'Solved (large deflection') && contains(r145,'Quadrilateral plate'),s145);
end

function rows = portTriChecks()
% GV143-GV150: ports of old runGuiTest rows (plan W2b S8b): the free outline (triangle mesh, element MITC3 as the old rows)
rows = cell(0,3); [fig,c2,tg,st] = plateWin(); rp = @() plRep(fig); %#ok<ASGLU>
box(tg('v3PlTri'),true); setEd(tg('v3PlTriEl'),0); plSet(fig,'cutouts',{true,'Circle',100,100,30,0}); t0 = getappdata(fig,'model').plate.constraints{1,2}; editCell(tg('v3PlCons'),1,2,'Fixed (all DOF)');
push1(tg('v3PlConv')); okC = startsWith(st.Text,'Convergence study done') && contains(rp(),'triangle mesh');
delete(findall(0,'Type','figure','Name','Mesh convergence'));
rows(end+1,:) = check('GV143 (G108) free outline: the convergence study runs (element size h, h/2, h/4) and its note names the triangle mesh',okC,st.Text);
push1(tg('v3PlSolve')); setEd(tg('v3PlTrHist'),'step'); push1(tg('v3PlTransient'));
okT = startsWith(st.Text,'Transient response: peak') && contains(rp(),'TRANSIENT RESPONSE') && ~isempty(findall(tg('v3PlTrAx'),'Type','line'));
pickList(tg('v3ResPages'),12); setEd(tg('v3PlFrames'),24); push1(tg('v3PlPlay'));
rows(end+1,:) = check('GV144 (G111) free outline: the transient response runs on the triangle mesh (w(t) plotted, report block) and Play shows its history',okT && contains(st.Text,'Animation: 24 frames') && contains(rp(),'TRIANGLE mesh'),st.Text);
plSet(fig,'cutouts',{true,'V-notch bottom',150,40,60,5}); push1(tg('v3PlSolve'));
rows(end+1,:) = check('GV145 (G113) free outline: a V-notch on an outline edge solves on the triangle mesh',startsWith(st.Text,'Solved') && contains(rp(),'TRIANGLE mesh'),st.Text);
plSet(fig,'cutouts',{true,'V-notch on outline edge 3',228.9,143.4,60,2}); push1(tg('v3PlSolve'));   % inclined edge (300,120) -> (180,200), root 20 mm inside its middle
rows(end+1,:) = check('GV146 (G120) free outline: a V-notch on the inclined outline edge 3 solves on the triangle mesh',startsWith(st.Text,'Solved') && contains(rp(),'TRIANGLE mesh'),st.Text);
plSet(fig,'cutouts',{true,'Circle',100,100,30,0}); setEd(tg('v3PlMesh'),'error'); setEd(tg('v3PlTarget'),10); push1(tg('v3PlSolve'));
rows(end+1,:) = check('GV147 (G116) free outline: Auto error target adapts the triangle mesh at Solve (Zienkiewicz-Zhu size field) and the report lists the rounds', ...
    startsWith(st.Text,'Solved') && contains(rp(),'ADAPTIVE MESH') && contains(rp(),'Zienkiewicz-Zhu') && contains(rp(),'TRIANGLE mesh'),st.Text);
setEd(tg('v3PlMesh'),'scenario'); push1(tg('v3PlSolve'));
rows(end+1,:) = check('GV148 (G123) free outline: Auto scenario grades the triangle mesh and the report names the features',startsWith(st.Text,'Solved') && contains(rp(),'scenario rules) on the general mesh, graded toward'),st.Text);
setEd(tg('v3PlMesh'),'error'); editCell(tg('v3PlCons'),1,2,'Pinned / soft SS (w only)'); push1(tg('v3PlSolve'));
rows(end+1,:) = check('GV149 (G118) free outline: a soft simple support with Auto error target solves; the estimate includes the transverse shear (the report lists the rounds)', ...
    startsWith(st.Text,'Solved') && contains(rp(),'ADAPTIVE MESH') && contains(rp(),'TRIANGLE mesh'),st.Text);
setEd(tg('v3PlMesh'),'manual'); editCell(tg('v3PlCons'),1,2,t0); box(tg('v3PlNL'),true); push1(tg('v3PlSolve')); s124 = st.Text; r124 = rp(); box(tg('v3PlNL'),false);
rows(end+1,:) = check('GV150 (G124) free outline: large deflection solves on the triangle mesh',startsWith(s124,'Solved') && contains(r124,'TRIANGLE mesh'),s124);
end

function w = plW(fig)
% max |w| of the solved plate in the model (the report prints only 5 digits)
pr = getappdata(fig,'model').res.plate; w = NaN; if ~isempty(pr) && isfield(pr,'Res'), w = max(abs(pr.Res.w(:))); end
end

function rows = portHoleChecks()
% GV151-GV160: ports of old runGuiTest rows (plan W2b S8b): exact hole / notch mesh, sandwich, imperfection and option 7
rows = cell(0,3); [fig,c2,tg,st] = plateWin(); rp = @() plRep(fig); %#ok<ASGLU>
setEd(tg('v3PlCutPreset'),3); box(tg('v3PlMap'),true); box(tg('v3PlNs0'),500); setEd(tg('v3PlShear'),'equilibrium'); push1(tg('v3PlSolve'));
rows(end+1,:) = check('GV151 (G10) the notched strength line and the equilibrium shear option work',startsWith(st.Text,'Solved') && contains(rp(),'NOTCHED STRENGTH along x') && contains(rp(),'Transverse shear stiffness: equilibrium'),st.Text);
setEd(tg('v3PlNs0'),0); setEd(tg('v3PlShear'),'k');
push1(tg('v3PlSolve')); w4 = plW(fig); setEd(tg('v3PlOrder'),9); push1(tg('v3PlSolve')); w9 = plW(fig);
rows(end+1,:) = check(sprintf('GV152 (G93) element order 9-node (MITC9) on the exact hole mesh solves; max |w| within 5 %% of the 4-node result and not equal to it (ratio %.4f)',w9/w4), ...
    startsWith(st.Text,'Solved') && abs(w9/w4 - 1) < 0.05 && abs(w9/w4 - 1) > 0,st.Text);
box(tg('v3PlNL'),true); push1(tg('v3PlSolve')); s119 = st.Text; r119 = rp(); box(tg('v3PlNL'),false); setEd(tg('v3PlOrder'),4);
rows(end+1,:) = check('GV153 (G119) exact hole mesh with 9-node elements and large deflection solves',startsWith(s119,'Solved') && contains(r119,'circular hole') && contains(r119,'MAPPED mesh'),s119);
setEd(tg('v3PlMesh'),'error'); setEd(tg('v3PlTarget'),10); push1(tg('v3PlSolve')); okH = startsWith(st.Text,'Solved') && contains(rp(),'ADAPTIVE MESH') && contains(rp(),'circular hole');
setEd(tg('v3PlMesh'),'scenario'); push1(tg('v3PlSolve')); okH = okH && startsWith(st.Text,'Solved') && contains(rp(),'rectangular grid only'); setEd(tg('v3PlMesh'),'manual');
rows(end+1,:) = check('GV154 (G117) exact hole mesh: Auto error target adapts the counts of the mapped mesh and lists the rounds; Auto scenario says it works on the rectangular grid only',okH,st.Text);
setEd(tg('v3PlCutPreset'),5); push1(tg('v3PlAddEdgeLoad')); t0 = getappdata(fig,'model').plate.constraints{1,2}; editCell(tg('v3PlCons'),1,2,'Fixed (all DOF)'); push1(tg('v3PlSolve'));
rows(end+1,:) = check('GV155 (G42) a V-notch on the exact mesh with an edge line load on the right solves',startsWith(st.Text,'Solved') && contains(rp(),'with a V-notch'),st.Text);
box(tg('v3PlMap'),false); plSet(fig,'cutouts',cell(0,6)); n = size(getappdata(fig,'model').plate.distLoads,1); editCell(tg('v3PlDist'),n,8,-10);
box(tg('v3PlNL'),true); box(tg('v3PlNLimp'),0.01); push1(tg('v3PlSolve')); s144 = st.Text; r144 = rp(); setEd(tg('v3PlNLimp'),0); box(tg('v3PlNL'),false);
rows(end+1,:) = check('GV156 (G144) large deflection with an initial imperfection (lowest buckling mode, 0.01 mm) under an edge compression solves and the plate text names the imperfection', ...
    startsWith(s144,'Solved (large deflection') && contains(r144,'initial imperfection (X79)'),s144);
plSet(fig,'distLoads',cell(0,10)); editCell(tg('v3PlCons'),1,2,t0);
mi = tg('v3Ex32'); mi.MenuSelectedFcn(mi,[]); plSet(fig,'pointLoads',{150,100,0,0,50,0,0}); box(tg('v3PlContact'),20); push1(tg('v3PlSolve'));
rows(end+1,:) = check('GV157 (G14) a point load with a contact width reports indentation on a sandwich',startsWith(st.Text,'Solved') && contains(rp(),'Indentation (point load)'),st.Text);
setEd(tg('v3PlContact'),0); plSet(fig,'pointLoads',cell(0,7)); mi = tg('v3Ex1'); mi.MenuSelectedFcn(mi,[]);
push1(tg('v3PlSolve')); wL = plW(fig); m = getappdata(fig,'model'); i = find(strcmp(m.mats(:,1),m.layers{1,1}),1); s0 = m.mats(i,:);
m.mats(i,[mcol('K12') mcol('n12')]) = {100,5}; setappdata(fig,'model',m); box(tg('v3NlShear'),true); push1(tg('v3PlSolve')); wN = plW(fig); r = rp();
pickList(tg('v3ResPages'),12); setEd(tg('v3PlField'),30); okF = ~isempty(findall(tg('v3PlFieldMap'),'Type','patch')) && ~startsWith(st.Text,'Warning'); setEd(tg('v3PlField'),1);
rows(end+1,:) = check('GV158 (G91) option 7 in the plate: the nonlinear-shear plate result differs from the linear one, the plate text and its trust notes say so, the secant-ratio field is shown', ...
    contains(r,'NONLINEAR IN-PLANE SHEAR') && contains(r,'Nonlinear in-plane shear in the plate') && abs(wN/wL - 1) > 1e-9 && okF,sprintf('w %.6g -> %.6g',wL,wN));
box(tg('v3PlNL'),true); push1(tg('v3PlSolve')); s141 = st.Text; r = rp(); box(tg('v3PlNL'),false);
rows(end+1,:) = check('GV159 (G141) option 7 together with large deflection solves on the rectangular plate: status, nonlinear-shear block with Newton iterations, first-ply failure from the load history (or none up to the load)', ...
    startsWith(s141,'Solved (large deflection') && contains(r,'Newton iterations (with large deflection)') && (contains(r,'from the load history') || contains(r,'no first-ply failure up to the applied load')),s141);
ok3 = @(t) startsWith(st.Text,'Solved') && contains(rp(),'NONLINEAR IN-PLANE SHEAR') && contains(rp(),t); bad = {};
box(tg('v3PlQuad'),true); push1(tg('v3PlSolve')); if ~ok3('passes'), bad{end+1} = 'four-sided'; end; box(tg('v3PlQuad'),false);
setEd(tg('v3PlCutPreset'),3); box(tg('v3PlMap'),true); push1(tg('v3PlSolve')); if ~ok3('passes'), bad{end+1} = 'hole mesh'; end
setEd(tg('v3PlField'),30); setEd(tg('v3PlField'),1); box(tg('v3PlNL'),true); push1(tg('v3PlSolve')); if ~ok3('Newton iterations (with large deflection)'), bad{end+1} = 'hole mesh, large deflection'; end
box(tg('v3PlNL'),false); box(tg('v3PlMap'),false); plSet(fig,'cutouts',cell(0,6)); box(tg('v3PlTri'),true); push1(tg('v3PlSolve')); if ~ok3('passes') || ~contains(rp(),'TRIANGLE mesh'), bad{end+1} = 'free outline'; end
box(tg('v3PlTri'),false); m = getappdata(fig,'model'); m.mats(i,:) = s0; setappdata(fig,'model',m); box(tg('v3NlShear'),false);
rows(end+1,:) = check('GV160 (G143) option 7 solves on the four-sided plate, the exact hole mesh (also with large deflection) and the free outline: nonlinear-shear block in each plate text',isempty(bad),strjoin(bad,', '));
end

function s = plFailLine(fig)
% the first-ply failure line of the plate report ('' when there is none)
v = string(findall(fig,'Tag','v3PlReport').Value); i = find(contains(v,'THE LAMINATE FAILS'),1); s = '';
if ~isempty(i), s = char(extractBefore(v(i),' of the applied')); end
end

function rows = portPlateChecks()
% GV123-GV138: ports of old runGuiTest rows (plan W2b S8a): plate inputs, mesh line and refusals
rows = cell(0,3); [fig,c2] = newV3(); tg = @(t) findall(fig,'Tag',t); st = tg('v3Status'); %#ok<ASGLU>
rep = @() strjoin(cellstr(tg('v3PlReport').Value),newline); setCut = @(c) setappdata(fig,'model',setfield(getappdata(fig,'model'),'plate',setfield(getappdata(fig,'model').plate,'cutouts',c))); %#ok<SFLD>
push1(tg('v3Step3')); pickList(tg('v3AnaList'),2);
setEd(tg('v3PlCutPreset'),5); setBox(tg('v3PlMap'),true);
rows(end+1,:) = check('GV123 (G4) the mesh line follows the notch (768 elements on the default numbers)',startsWith(tg('v3PlMeshInfo').Text,'Mapped mesh: 768 elements'),tg('v3PlMeshInfo').Text);
setBox(tg('v3PlMap'),false); push1(tg('v3PlSolve'));
rows(end+1,:) = check('GV124 (G5) a V-notch on the standard mesh solves and is flagged',startsWith(st.Text,'Solved') && contains(rep(),'V-notch root at'),st.Text);
setBox(tg('v3PlMap'),true); setCut({true,'V-notch left',180,100,30,2}); push1(tg('v3PlSolve'));
rows(end+1,:) = check('GV125 (G7) a deep notch with a chosen edge reaches the solver',startsWith(st.Text,'Solved') && contains(rep(),'root at 180, 100'),st.Text);
setCut({true,'V-notch left',180,100,60,2}); push1(tg('v3PlSolve'));
rows(end+1,:) = check('GV126 (G8) a notch that does not fit shows the solver message',startsWith(st.Text,'Warning: The notch mouth'),st.Text);
setEd(tg('v3PlCutPreset'),5); nm = {'V-notch right','V-notch bottom','V-notch top','V-notch left'}; want = {'root at 240, 100','root at 150, 60','root at 150, 140','root at 60, 100'}; bad = {};
for k = 1:4, editCell(tg('v3PlCuts'),1,2,nm{k}); push1(tg('v3PlSolve')); if ~startsWith(st.Text,'Solved') || ~contains(rep(),want{k}), bad{end+1} = nm{k}; end, end %#ok<AGROW>
rows(end+1,:) = check('GV127 (G11) changing the shape to a V-notch on another edge moves the root to that edge and solves (all four edges)',isempty(bad),strjoin(bad,', '));
setEd(tg('v3PlCutPreset'),3); m = getappdata(fig,'model'); m.plate.pointLoads = {150,100,0,0,50,0,0}; setappdata(fig,'model',m); push1(tg('v3PlSolve'));
rows(end+1,:) = check('GV128 (G15) a point load inside the hole is refused with a clear message, exact mesh',startsWith(st.Text,'Warning: Point load 1'),st.Text);
setBox(tg('v3PlMap'),false); push1(tg('v3PlSolve'));
rows(end+1,:) = check('GV129 (G16) a point load inside the hole is refused, standard mesh',startsWith(st.Text,'Warning: Point load 1'),st.Text);
m = getappdata(fig,'model'); m.plate.pointLoads = cell(0,7); setappdata(fig,'model',m); setCut(cell(0,6));
tL = tg('v3Layers'); t0 = tL.Data{1,3}; editCell(tL,1,3,0); push1(tg('v3PlSolve')); s19 = st.Text; editCell(tL,1,3,t0);
rows(end+1,:) = check('GV130 (G19) the plate refuses to solve while the laminate inputs have an error',contains(s19,'The laminate inputs have an error'),s19);
ab = @() [getappdata(fig,'model').plate.a getappdata(fig,'model').plate.b]; ab0 = ab();
setBox(tg('v3PlQuad'),true); abQ = ab(); setBox(tg('v3PlQuad'),false);
rows(end+1,:) = check('GV131 (G37) switching the four-sided plate off restores the rectangle a, b',~isequal(abQ,ab0) && isequal(ab(),ab0) && tg('v3PlA').Value == ab0(1),mat2str([abQ ab()]));
setBox(tg('v3PlTri'),true); offT = strcmp(tg('v3PlA').Enable,'off'); setBox(tg('v3PlTri'),false);   % the default outline's box is 300 x 200 too
rows(end+1,:) = check('GV132 (G104) switching the free outline off restores the rectangle a, b (a, b editable again)',offT && isequal(ab(),ab0) && strcmp(tg('v3PlA').Enable,'on'),mat2str(ab()));
on = @(t) strcmp(tg(t).Enable,'on'); setEd(tg('v3PlMesh'),'scenario'); okE = ~on('v3PlGx') && ~on('v3PlGy');
setBox(tg('v3PlQuad'),true); okE = okE && on('v3PlMesh'); setBox(tg('v3PlQuad'),false); okE = okE && on('v3PlMesh'); setEd(tg('v3PlMesh'),'manual'); okE = okE && on('v3PlGx') && on('v3PlGy');
rows(end+1,:) = check('GV133 (G40) manual grading is off in the Auto modes, Auto stays on with the four-sided outline',okE,'enable states');
mi = tg('v3Ex32'); mi.MenuSelectedFcn(mi,[]); setEd(tg('v3PlTheory'),'rzt'); setBox(tg('v3PlNL'),true); push1(tg('v3PlSolve')); s45 = st.Text; setBox(tg('v3PlNL'),false);
rows(end+1,:) = check('GV134 (G45) RZT with large deflection: the status line shows the refusal',startsWith(s45,'Warning: The refined zigzag theory'),s45);
push1(tg('v3PlModal')); s46 = st.Text; setEd(tg('v3PlTheory'),'fsdt'); mi = tg('v3Ex1'); mi.MenuSelectedFcn(mi,[]);
rows(end+1,:) = check('GV135 (G46) RZT with natural frequencies: the status line shows the refusal',startsWith(s46,'Warning: The refined zigzag theory'),s46);
P = @() getappdata(fig,'model').plate; sel = @(t,r) tg(t).CellSelectionCallback(tg(t),struct('Indices',[r(:) ones(numel(r),1)]));
c0 = size(P().constraints,1); push1(tg('v3PlAddEdge')); push1(tg('v3PlAddPointC')); sel('v3PlCons',c0 + 2); push1(tg('v3PlDupC')); okC = size(P().constraints,1) == c0 + 3;
sel('v3PlCons',(c0 + 1):(c0 + 3)); push1(tg('v3PlDelC')); okC = okC && size(P().constraints,1) == c0;
k0 = size(P().cutouts,1); push1(tg('v3PlAddRect')); push1(tg('v3PlAddHole')); okK = size(P().cutouts,1) == k0 + 2; sel('v3PlCuts',(k0 + 1):(k0 + 2)); push1(tg('v3PlDelCut')); okK = okK && size(P().cutouts,1) == k0;
p0 = size(P().pointLoads,1); push1(tg('v3PlAddPoint')); okP = size(P().pointLoads,1) == p0 + 1; sel('v3PlPts',p0 + 1); push1(tg('v3PlDelPoint')); okP = okP && size(P().pointLoads,1) == p0;
q0 = size(P().distLoads,1); push1(tg('v3PlAddPatch')); okQ = size(P().distLoads,1) == q0 + 1; sel('v3PlDist',q0 + 1); push1(tg('v3PlDelDist')); okQ = okQ && size(P().distLoads,1) == q0;
cD = P().constraints; push1(tg('v3PlClearC')); okL = isempty(P().constraints); m = getappdata(fig,'model'); m.plate.constraints = cD; setappdata(fig,'model',m);
rows(end+1,:) = check('GV136 (G87) plate input buttons: add edge / point, duplicate, delete constraints; add / delete cutouts, point loads, patch loads; clear all constraints', ...
    okC && okK && okP && okQ && okL,sprintf('constraints %d, cutouts %d, point loads %d, patch loads %d, clear %d',okC,okK,okP,okQ,okL));
setEd(tg('v3PlGr'),50); setEd(tg('v3PlGx'),'start'); okW = contains(tg('v3PlMeshInfo').Text,'slender elements'); setEd(tg('v3PlGx'),'uniform'); setEd(tg('v3PlGr'),3);
rows(end+1,:) = check('GV137 (G136) a strongly graded manual mesh: the mesh line warns about slender elements',okW && ~contains(tg('v3PlMeshInfo').Text,'slender elements'),tg('v3PlMeshInfo').Text);
setBox(tg('v3PlQuad'),true); editCell(tg('v3PlCons'),1,2,'Fixed (all DOF)'); setBox(tg('v3PlNL'),true); push1(tg('v3PlTransient')); s52 = st.Text; setBox(tg('v3PlNL'),false); setBox(tg('v3PlQuad'),false);
rows(end+1,:) = check('GV138 (G152) the large-deflection transient with constraints on inclined edges solves (refused before X87)',startsWith(s52,'Transient response: peak'),s52);
end

function rows = plateViewChecks()
% GV46-GV55, GV163, GV171, GV186: Results > Plate: field maps (plan W2b S4b) with the fixes V1-V5 and the H1 rule; GV47 against the old GUI
rows = cell(0,3); [d,cS] = guiStubs(); %#ok<ASGLU>
[fig,c2] = newV3(); tg = @(t) findall(fig,'Tag',t); st = tg('v3Status'); %#ok<ASGLU>
if isempty(tg('v3PlFieldMap')), rows(end+1,:) = check('GV46 (G34, G138) Results > Plate: field maps',false,'no field-map page'); return; end
push1(tg('v3PlSolve')); pickList(tg('v3ResPages'),12); bad = [];
for f = setdiff(1:30,22), setEd(tg('v3PlField'),f); if isempty(findall(tg('v3PlFieldMap'),'Type','patch','-or','Type','contour')) || ~startsWith(st.Text,'Solved'), bad(end+1) = f; end, end %#ok<AGROW>
setEd(tg('v3PlField'),15); r = strjoin(cellstr(tg('v3PlReport').Value),newline);
rows(end+1,:) = check('GV46 (G34, G138) field maps: all 29 result fields draw in the 2-D map; the worst-element list of the report follows the shown field',isempty(bad) && contains(r,'WORST ELEMENTS (sigma_x'),sprintf('failed fields %s',mat2str(bad)));
a = gold('GV47 plate report sigma_x',@() maskTime(r));
rows(end+1,:) = check('GV47 with the field sigma_x shown, the plate report (worst elements included) equals the old GUI''s',strcmp(a,maskTime(r)),'text identity');
ok = true;
for v = 1:3, setEd(tg('v3PlView3'),v); ok = ok && ~isempty(findall(tg('v3PlAx3'),'Type','patch')); end
setEd(tg('v3PlSolidCol'),1); cm = colormap(tg('v3PlAx3')); n = size(getappdata(fig,'model').res.L.t,1);
rows(end+1,:) = check('GV48 (G23, G25) 3-D views: true deformed, height map and real thickness draw; the real-thickness ply colouring has one colour per ply',ok && size(cm,1) == n,sprintf('%d colours, %d plies',size(cm,1),n));
[okF,tF] = solidFieldView(fig);
rows(end+1,:) = check('GV163 real thickness coloured by field: a ply field is drawn through the plies, another field the same at every depth (ROADMAP X97)',okF,tF);
ax = tg('v3PlAx3'); okC = true;
for c = 2:3
    setEd(tg('v3PlCut'),c); p0 = getappdata(fig,'model').plate; mid = [p0.a p0.b]/2; nrm = double((1:3) == c - 1);
    okC = okC && dot(ax.CameraPosition - ax.CameraTarget,nrm) > 0 && ~isempty(findall(ax,'Type','patch')) && abs(tg('v3PlCutAt').Value - mid(c - 1)) < 1e-9;
end
setEd(tg('v3PlCut'),1); setEd(tg('v3PlView3p'),6); okB = ax.CameraPosition(3) < ax.CameraTarget(3); setEd(tg('v3PlView3p'),1);
rows(end+1,:) = check('GV49 (G24, G35, G36) V1 / V2: with a cut the camera looks at the cut face (x and y cut) and the first cut keeps material (cut at mid-plate); From below looks at the bottom',okC && okB,sprintf('cut %d, below %d',okC,okB));
mi = findall(fig,'Tag','v3Ex32'); mi.MenuSelectedFcn(mi,[]); push1(tg('v3PlSolve')); pickList(tg('v3ResPages'),12); setEd(tg('v3PlView3'),3); setEd(tg('v3PlScale3'),1e-12);
pz = findall(tg('v3PlAx3'),'Type','patch'); z = pz(1).Vertices(:,3); cm = colormap(tg('v3PlAx3')); isC = getappdata(fig,'model').res.M.Ez(getappdata(fig,'model').res.L.mat) > 0;
rows(end+1,:) = check('GV50 (G26, G27, G28) V3: the sandwich drawn in real thickness is centred on the mid-plane; the core is grey in the ply colouring',abs(max(z) + min(z)) < 1e-6*max(abs(z)) && all(all(abs(cm(isC,:) - 0.75) < 1e-12)),sprintf('z %.4g .. %.4g',min(z),max(z)));
setEd(tg('v3PlScale3'),0); mi = findall(fig,'Tag','v3Ex1'); mi.MenuSelectedFcn(mi,[]); m = getappdata(fig,'model'); m.plate.cutouts = {true,'Circle',150,100,30,0}; m.plate.map(1) = 1; setappdata(fig,'model',m);
push1(tg('v3PlSolve')); pickList(tg('v3ResPages'),12); setEd(tg('v3PlField'),15); setEd(tg('v3PlPly'),0); p1 = get(findall(tg('v3PlFieldMap'),'Type','patch'),'FaceColor'); t1 = tg('v3PlFieldMap').Title.String;
setEd(tg('v3PlPly'),1); p2 = get(findall(tg('v3PlFieldMap'),'Type','patch'),'FaceColor');
rows(end+1,:) = check('GV51 (G109, G112) H1: a field that picks the critical ply per element is drawn with element values (no smoothing across plies, the title says so); one ply is smoothed', ...
    any(strcmp(p1,'flat')) && contains(char(t1),'element values') && any(strcmp(p2,'interp')),char(t1));
push1(tg('v3PlModal')); pickList(tg('v3ResPages'),12); setEd(tg('v3PlField'),22); setEd(tg('v3PlView3'),3); t2 = tg('v3PlAx3').Title.String; e = getappdata(fig,'model').res.plate.eig;
rows(end+1,:) = check('GV52 (G110) V4 / M1: mode shapes: the title names the mode and that mode shapes have one 3-D view; the exact hole mesh gives no spring modes (mode 1 bending)', ...
    contains(char(t2),'Mode 1') && contains(char(t2),'one 3-D view') && endsWith(e.titles{1},'(bending)'),char(t2));
% GV171: an eigen solve shows mode 1 in the field maps (old GUI afterEigen: field 22, mode 1); a static solve goes back to w
setEd(tg('v3PlView3'),1); setEd(tg('v3PlField'),1); push1(tg('v3PlModal')); fM = tg('v3PlField').Value; tM = char(tg('v3PlFieldMap').Title.String);
push1(tg('v3PlSolve')); fS = tg('v3PlField').Value;
rows(end+1,:) = check('GV171 after Natural frequencies the field maps show mode 1 (field 22, as the old GUI); a static solve goes back to w (field 1)', ...
    fM == 22 && startsWith(tM,'Mode 1') && fS == 1,sprintf('field %g after the modal solve (%s), %g after the static solve',fM,tM,fS));
setEd(tg('v3PlField'),1); push1(tg('v3PlSolve')); pickList(tg('v3ResPages'),12); old = findall(0,'Type','figure');
push1(tg('v3PlPath')); fp = setdiff(findall(0,'Type','figure','Name','Field along path'),old); okP = isscalar(fp) && any(isfinite(fp.UserData.v)); delete(fp);
setEd(tg('v3PlQx'),150); setEd(tg('v3PlQy'),60); push1(tg('v3PlQuery')); q = tg('v3PlReport').Value;
rows(end+1,:) = check('GV53 (G33) path plot opens a window with the field along the path; Query puts node and element values on top of the report',okP && startsWith(q{1},'QUERY at (150, 60)'),q{1});
setEd(tg('v3PlFrames'),6); setEd(tg('v3PlFps'),60); push1(tg('v3PlPlay')); okA = contains(st.Text,'6 frames');
fg = fullfile(d,'anim.gif'); setappdata(0,'cltGuiTestFile',fg); push1(tg('v3PlExport')); okG = isfile(fg) && numel(imfinfo(fg)) == 6;
rows(end+1,:) = check('GV54 (G29, G30, G31, G32, G139) animation: Play draws the chosen number of frames; Export writes a GIF with that many frames',okA && okG,st.Text);
m = getappdata(fig,'model'); m.plate.cutouts = cell(0,6); m.plate.map(1) = 0; m.plate.tri(1) = 1; setappdata(fig,'model',m); push1(tg('v3PlSolve')); pickList(tg('v3ResPages'),12);
C = reshape(cell2mat(m.plate.outline),[],2); ln = findall(tg('v3PlFieldMap'),'Type','line','Tag','plvSupport'); xy = [];
for k = 1:numel(ln), xy = [xy; ln(k).XData(:) ln(k).YData(:)]; end %#ok<AGROW>
xy = xy(all(isfinite(xy),2),:); dmin = arrayfun(@(i) min(arrayfun(@(e) ptSegDist(xy(i,:),[C(e,:) C(mod(e,size(C,1)) + 1,:)]),1:size(C,1))),1:size(xy,1));
rows(end+1,:) = check('GV55 V5: on the free outline the supports are drawn only where the outline has an edge',~isempty(xy) && max(dmin) < 1e-6*300,sprintf('%d points, largest distance %.3g mm',size(xy,1),max([dmin 0])));
% GV186 (X99): a rigid edge (normal only, u0 = 0.05 mm) together with option 7 solves and the plate text has the nonlinear-shear line
mi = findall(fig,'Tag','v3Ex1'); mi.MenuSelectedFcn(mi,[]); m = getappdata(fig,'model'); sch = materialSchema(); j = @(p) find(strcmp({sch.prop},p)) + 1;
m.mats(1,[j('K12') j('n12')]) = {100,5}; T = 'Rigid edge (normal only)'; a = m.plate.a; b = m.plate.b; m.plate.rigidDisp = [0.05 0];
m.plate.constraints(end+1,:) = [{true,T,'Right edge (x=a)',a,0,a,b} num2cell(logical(typeFlags(T,'v')))]; setappdata(fig,'model',m);
setBox(tg('v3NlShear'),true); push1(tg('v3PlSolve')); txt = strjoin(cellstr(tg('v3PlReport').Value),' '); setBox(tg('v3NlShear'),false);
rows(end+1,:) = check('GV186 (X99) a rigid edge with nonlinear in-plane shear (option 7) solves: no refusal, the plate text has the smallest secant ratio line', ...
    contains(txt,'smallest secant ratio') && ~contains(st.Text,'not available'),st.Text);
end

function [ok,txt] = solidFieldView(fig)
% GV163: the real-thickness view coloured by field 15 (a ply field) and field 1 (w); restores field and ply colouring after
tg = @(t) findall(fig,'Tag',t); ax = tg('v3PlAx3'); ttl = @() strjoin(cellstr(ax.Title.String),' ');
f0 = tg('v3PlField').Value; setEd(tg('v3PlSolidCol'),3);
setEd(tg('v3PlField'),15); t15 = ttl(); ok = contains(t15,'through the plies') && ~isempty(findall(ax,'Type','patch')) && ~isempty(ax.Colorbar.Label.String);
setEd(tg('v3PlField'),1); t1 = ttl(); ok = ok && contains(t1,'same at every depth') && ~isempty(findall(ax,'Type','patch'));
setEd(tg('v3PlField'),f0); setEd(tg('v3PlSolidCol'),1); txt = [t15 ' / ' t1];
end

function rows = plateInputChecks()
% GV32, GV33, GV44, GV45, GV162: Analysis > Plate inputs, the pure plate input and the Results > Plate pages (plan W2b S4a)
rows = cell(0,3); before = findall(0,'Type','figure'); CLT_Laminate_Analyzer(); drawnow; fig = setdiff(findall(0,'Type','figure'),before);
c2 = onCleanup(@() delete(fig)); tg = @(t) findall(fig,'Tag',t); %#ok<NASGU>
if isempty(tg('v3AnaList')) || isempty(tg('v3PlA')), rows(end+1,:) = check('GV32 Analysis > Plate',false,'no analysis list or plate controls'); return; end
push1(tg('v3Step3')); pickList(tg('v3AnaList'),2); drawnow; m = getappdata(fig,'model'); p = m.plate;
tabs = findall(tg('v3PlTabs'),'Type','uitab'); tr = {'v3PlTrHist','v3PlTrTd','v3PlTrT','v3PlTrDt','v3PlTrZeta'}; vis = true;
for k = 1:numel(tabs), if any(strcmp(tabs(k).Title,'Solve')), tabs(k).Parent.SelectedTab = tabs(k); end, end; drawnow;
for k = 1:numel(tr), h = tg(tr{k}); vis = vis && ~isempty(h) && strcmp(h.Visible,'on') && all(h.Position(3:4) > 5); end
ok = numel(tabs) == 4 && p.a == 300 && p.b == 200 && size(p.constraints,1) == 4 && vis && ~isempty(tg('v3PlPreview').Children);
rows(end+1,:) = check('GV32 Analysis > Plate: four tabs, the old start-up plate (300 x 200, SSSS), the transient inputs visible (W2a bug), preview drawn',ok, ...
    sprintf('%d tabs, a %g, b %g, %d constraints, transient visible %d',numel(tabs),p.a,p.b,size(p.constraints,1),vis));
setEd(tg('v3PlA'),250); set(tg('v3PlPreset'),'Value',3); push1(tg('v3PlPresetApply')); push1(tg('v3PlAddPoint')); push1(tg('v3PlAddHole')); m = getappdata(fig,'model'); p = m.plate;
ok = p.a == 250 && size(p.constraints,1) == 1 && strcmp(p.constraints{1,2},'Fixed (all DOF)') && size(p.pointLoads,1) == 1 && isequal(p.pointLoads{1,5},100) ...
    && size(p.cutouts,1) == 1 && strcmp(p.cutouts{1,2},'Circle') && isequal(p.cutouts{1,3},125);
rows(end+1,:) = check('GV33 plate inputs write m.plate: a, support preset (cantilever), Add point load, Add circular hole (old GUI defaults)',ok,sprintf('a %g, %d constraints, %d point loads, %d cutouts',p.a,size(p.constraints,1),size(p.pointLoads,1),size(p.cutouts,1)));
setEd(tg('v3PlA'),300); set(tg('v3PlPreset'),'Value',1); push1(tg('v3PlPresetApply')); setappdata(fig,'model',setfield(getappdata(fig,'model'),'plate',setfield(setfield(getappdata(fig,'model').plate,'pointLoads',cell(0,7)),'cutouts',cell(0,6)))); %#ok<SFLD>
m = getappdata(fig,'model'); [P1,i1] = modelPlateInput(m); [P2,i2] = modelPlateInput(m);
push1(tg('v3PlSolve')); m = getappdata(fig,'model'); pr = m.res.plate;
rows(end+1,:) = check('GV44 modelPlateInput is pure: twice the same input, equal to the input of the solved plate',isequaln(P1,P2) && isequaln(i1,i2) && isequaln(pr.P,P1),'model struct');
ok = numel(tg('v3PlReport').Value) > 10; push1(tg('v3PlModal')); t = tg('v3PlEigTab'); ok = ok && ~isempty(t) && size(t.Data,1) == m.plate.nmodes;
push1(tg('v3PlTransient')); ok = ok && numel(findall(tg('v3PlTrAx'),'Type','line')) >= 1;
nC = numel(findall(0,'Type','figure','Name','Mesh convergence'));   % windows left by other tests do not count
push1(tg('v3PlConv')); t = tg('v3PlConvTab'); ok = ok && ~isempty(t) && size(t.Data,1) >= 3 && numel(findall(0,'Type','figure','Name','Mesh convergence')) == nC;
rows(end+1,:) = check('GV45 Results > Plate: report after Solve, mode table after Natural frequencies, w(t) after Transient, convergence table (no extra window)',ok,tg('v3Status').Text);
rows(end+1,:) = check('GV162 an edited constraint coordinate sets the region: off the edge -> Segment / point, back on it -> the edge again (rectangle and four-sided plate)',consRegionEdits(fig),'ROADMAP X97');
end

function ok = consRegionEdits(fig)
% GV162: edit one coordinate of constraint row 1 (left edge) away from the edge and back, on the rectangle and the four-sided plate
tg = @(t) findall(fig,'Tag',t); reg = @() getappdata(fig,'model').plate.constraints{1,3}; ok = true;
for q = [false true]
    setBox(tg('v3PlQuad'),q); r0 = reg(); v0 = getappdata(fig,'model').plate.constraints{1,5};
    editCell(tg('v3PlCons'),1,5,v0 + 10); ok = ok && strcmp(reg(),'Segment / point');
    editCell(tg('v3PlCons'),1,5,v0); ok = ok && strcmp(reg(),r0) && startsWith(r0,'Left edge');
end
setBox(tg('v3PlQuad'),false);
end

function rows = plateIdentityChecks()
% GV34-GV43: plate text and status line of the new GUI against the old GUI, scenario by scenario; each scenario is an old model
% file (plate part changed) loaded into both windows, then the same analysis is run in each. Solve times are masked.
rows = cell(0,3); [d,cS] = guiStubs(); %#ok<ASGLU>
[fig,c2] = newV3(); %#ok<ASGLU>
if isempty(findall(fig,'Tag','v3PlSolve')), rows(end+1,:) = check('GV34 (G2, G2b, G3, G6) plate text identity',false,'no plate solve button'); return; end
P = @(varargin) struct(varargin{:}); nl0 = P('on',false,'steps',10,'imp',0,'green',false,'arc',false,'branch','off');
hole = {true,'Circle',150,100,30,0}; notch = {true,'V-notch left',60,100,60,3}; ssw = @(xy) {true,'Pinned / soft SS (w only)','Segment / point',xy(1),xy(2),xy(3),xy(4),false,false,true,false,false};
quadC = [ssw([0 0 300 0]); ssw([300 0 360 200]); ssw([360 200 60 200]); ssw([60 200 0 0])];
triC = [ssw([0 0 300 0]); ssw([300 0 300 120]); ssw([300 120 180 200]); ssw([180 200 0 200]); ssw([0 200 0 0])];
B = saveBase(fig,d,'GV34 example 1'); B0 = B;      % B0: the pristine plate part of every base
cant = {true,'Fixed (all DOF)','Left edge (x=0)',0,0,0,200,true,true,true,true,true}; eLoad = {true,'Edge line load (q [N/mm])','Right',0,0,0,0,-10,0,0};
b = {}; b = plateSame(fig,d,B,'plain',@(in) in,nl0,'v3PlSolve',b);
b = plateSame(fig,d,B,'notch exact',@(in) setPl(setfield(in,'cutouts',notch),'map',[1 24 16 12 1.5]),nl0,'v3PlSolve',b); %#ok<SFLD>
b = plateSame(fig,d,B,'hole exact',@(in) setPl(setfield(in,'cutouts',hole),'map',[1 24 16 12 1.5]),nl0,'v3PlSolve',b); %#ok<SFLD>
rows(end+1,:) = check('GV34 (G2, G2b, G3, G6) plate text identity: plain rectangle, V-notch and circular hole on the exact mesh',isempty(b),strjoin(b,'; '));
mi = findall(fig,'Tag','v3Ex32'); mi.MenuSelectedFcn(mi,[]);
B = saveBase(fig,d,'GV35 example 32',B0);
b = plateSame(fig,d,B,'sandwich',@(in) in,nl0,'v3PlSolve',{});
b = plateSame(fig,d,B,'sandwich RZT',@(in) setPl(in,'theory','rzt'),nl0,'v3PlSolve',b);
rows(end+1,:) = check('GV35 (G9, G44) plate text identity: sandwich example (FSDT and RZT)',isempty(b),strjoin(b,'; '));
mi = findall(fig,'Tag','v3Ex1'); mi.MenuSelectedFcn(mi,[]); B = saveBase(fig,d,'GV36 example 1 again',B0);
b = plateSame(fig,d,B,'four-sided',@(in) setfield(setPl(in,'quad',[1 300 0 360 200 60 200]),'constraints',quadC),nl0,'v3PlSolve',{}); %#ok<SFLD>
b = plateSame(fig,d,B,'free outline MITC3',@(in) setfield(setPl(in,'tri',[1 12 0]),'constraints',triC),nl0,'v3PlSolve',b);
rows(end+1,:) = check('GV36 (G101, G102) plate text identity: four-sided plate and free outline (MITC3)',isempty(b),strjoin(b,'; '));
b = plateSame(fig,d,B,'auto scenario',@(in) setPl(setfield(in,'cutouts',hole),'mesh','scenario'),nl0,'v3PlSolve',{}); %#ok<SFLD>
b = plateSame(fig,d,B,'auto error',@(in) setPl(setPl(in,'mesh','error'),'target',10),nl0,'v3PlSolve',b);
rows(end+1,:) = check('GV37 (G38, G39) plate text identity: Auto scenario (hole) and Auto error target',isempty(b),strjoin(b,'; '));
b = plateSame(fig,d,B,'frequencies',@(in) setfield(setPl(in,'tri',[1 12 1]),'constraints',triC),nl0,'v3PlModal',{});
b = plateSame(fig,d,B,'buckling',@(in) setfield(setfield(setPl(in,'p',0),'constraints',cant),'distLoads',eLoad),nl0,'v3PlBuckle',b); %#ok<SFLD>
rows(end+1,:) = check('GV38 (G107) text identity: natural frequencies (free outline) and buckling (cantilever under edge compression)',isempty(b),strjoin(b,'; '));
b = plateSame(fig,d,B,'transient',@(in) setfield(in,'trans',P('hist','halfsine','td',0.005,'T',0,'dt',0,'zeta',2)),nl0,'v3PlTransient',{}); %#ok<SFLD>
rows(end+1,:) = check('GV39 (G57) plate text identity: transient response (half-sine pulse, 2 % damping)',isempty(b),strjoin(b,'; '));
b = plateSame(fig,d,B,'large deflection',@(in) setPl(in,'p',0.002),P('on',true,'steps',10,'imp',0,'green',true,'arc',false,'branch','off'),'v3PlSolve',{});
rows(end+1,:) = check('GV40 (G147) plate text identity: large deflection with finite membrane strain (10 load steps)',isempty(b),strjoin(b,'; '));
m = getappdata(fig,'model'); sch = materialSchema(); j = @(p) find(strcmp({sch.prop},p)) + 1; m.mats(1,[j('K12') j('n12')]) = {100,5}; setappdata(fig,'model',m);
setBox(findall(fig,'Tag','v3NlShear'),true); B = saveBase(fig,d,'GV41 nonlinear shear',B0);
b = plateSame(fig,d,B,'option 7',@(in) in,nl0,'v3PlSolve',{});
rows(end+1,:) = check('GV41 plate text identity: nonlinear in-plane shear (option 7)',isempty(b),strjoin(b,'; '));
b = plateSame(fig,d,B,'option 7 transient',@(in) in,nl0,'v3PlTransient',{});
setBox(findall(fig,'Tag','v3NlShear'),false); B = saveBase(fig,d,'GV43 after option 7',B0);
b = plateSame(fig,d,B,'imperfection without compression',@(in) in,P('on',true,'steps',5,'imp',1,'green',false,'arc',false,'branch','off'),'v3PlSolve',b);
b = plateSame(fig,d,B,'buckling without in-plane loads',@(in) in,nl0,'v3PlBuckle',b);
b = plateSame(fig,d,B,'imperfection with transient',@(in) in,P('on',true,'steps',5,'imp',1,'green',false,'arc',false,'branch','off'),'v3PlTransient',b);
rows(end+1,:) = check('GV43 (G149, G150, G151, G153) refusals (W1 rows G149-G151, G153) reach the one status line in red with the old GUI''s text',isempty(b),strjoin(b,'; '));
b = plateSame(fig,d,B,'convergence',@(in) in,nl0,'v3PlConv',{});
delete(findall(0,'Type','figure','Name','Mesh convergence'));
rows(end+1,:) = check('GV42 (G12, G13) text identity: mesh convergence study (current mesh x1, x2, x4)',isempty(b),strjoin(b,'; '));
end

function [d,cS] = guiStubs()
% a temporary folder on the path with stubs of the file dialogs (they return appdata cltGuiTestFile), uialert and inputdlg
d = tempname; mkdir(d); w = warning('off','MATLAB:dispatcher:nameConflict'); addpath(d); warning(w);
st = {'uiputfile','function [f,p] = uiputfile(varargin)\n[p,n,e] = fileparts(getappdata(0,''cltGuiTestFile'')); f = [n e]; p = [p filesep];\nend\n'; ...
    'uigetfile','function [f,p] = uigetfile(varargin)\n[p,n,e] = fileparts(getappdata(0,''cltGuiTestFile'')); f = [n e]; p = [p filesep];\nend\n'; ...
    'uialert','function uialert(varargin)\nend\n'; 'inputdlg','function a = inputdlg(varargin)\na = {''''};\nend\n'};
for k = 1:4, fid = fopen(fullfile(d,[st{k,1} '.m']),'w'); fprintf(fid,st{k,2}); fclose(fid); end
cS = onCleanup(@() cellfun(@(c) c(),{@() rmpath(d),@() rmdir(d,'s'),@() rmappdata0('cltGuiTestFile')})); rehash path;
end

function rows = plateClickChecks()
% GV56-GV67: clicks on the plate (plan W2b S4c): probe and query by click on the field map (probe text against the old GUI's),
% edits by click on the Analysis > Plate preview (ports of G90, G114, G121, G122, G133-G135)
rows = cell(0,3); [d,cS] = guiStubs(); %#ok<ASGLU>
[fig,c2] = newV3(); tg = @(t) findall(fig,'Tag',t); st = tg('v3Status'); %#ok<ASGLU>
if isempty(tg('v3PlClick')) || isempty(tg('v3PlMapClick')), rows(end+1,:) = check('GV56 clicks on the plate',false,'no click-mode lists'); return; end
p0 = getappdata(fig,'model').plate; B = saveBase(fig,d,'GV56 example 1');
push1(tg('v3PlSolve')); pickList(tg('v3ResPages'),12);
b = [probeBoth(fig,15,[40 40],'grid') probeBoth(fig,15,[211.3 37.9],'grid') probeBoth(fig,1,[40 40],'grid')];
old = findall(0,'Type','figure'); push1(tg('v3PlPath')); fp = setdiff(findall(0,'Type','figure','Name','Field along path'),old); okPa = isscalar(fp) && all(isfinite(fp.UserData.v)); delete(fp);
rows(end+1,:) = check('GV56 probe by click on the 2-D map (grid): status text identical to the old GUI''s (sigma_x element value, w); the path plot of w on the grid works', ...
    isequal(b(1:2:end),b(2:2:end)) && startsWith(b{5},'Probe at (40, 40): w') && okPa,strjoin(b(5:6),' | '));
mc = tg('v3PlMapClick'); am = tg('v3PlFieldMap'); s0 = st.Text; mc.Value = 'probe'; clickAt(am,-20,50); okO = strcmp(st.Text,s0);
mc.Value = 'query'; clickAt(am,150,60); q1 = tg('v3PlReport').Value; okF = tg('v3PlQx').Value == 150 && tg('v3PlQy').Value == 60;
setEd(tg('v3PlQx'),150); setEd(tg('v3PlQy'),60); push1(tg('v3PlQuery')); q2 = tg('v3PlReport').Value;
rows(end+1,:) = check('GV57 query by click equals the query by the x / y fields (fields follow the click); a click outside the plate changes nothing', ...
    isequal(q1,q2) && startsWith(q1{1},'QUERY at (150, 60)') && okF && okO,q1{1});
nl0 = struct('on',false,'steps',10,'imp',0,'green',false,'arc',false,'branch','off'); hole = {true,'Circle',150,100,30,0};
bad = plateSame(fig,d,B,'hole exact for the probe',@(in) setPl(setfield(in,'cutouts',hole),'map',[1 24 16 12 1.5]),nl0,'v3PlSolve',{}); %#ok<SFLD>
pickList(tg('v3ResPages'),12); b = [probeBoth(fig,1,[40 40],'hole') probeBoth(fig,6,[40 40],'hole')];
setEd(tg('v3PlField'),15); setEd(tg('v3PlPly'),0); mc.Value = 'probe'; clickAt(am,40,40); okH = contains(st.Text,'value of element');
rows(end+1,:) = check('GV58 probe on the exact hole mesh: w and Nx (patch recovery) identical to the old GUI''s; a critical-ply field probes the element value (H1)', ...
    isempty(bad) && isequal(b(1:2:end),b(2:2:end)) && contains(b{4},'patch recovery') && okH,strjoin([bad b(3:4) {st.Text}],' | '));
m = getappdata(fig,'model'); m.plate = p0; setappdata(fig,'model',m); push1(tg('v3Step3')); pickList(tg('v3AnaList'),2);
ax = tg('v3PlPreview'); cm = tg('v3PlClick'); P = @() getappdata(fig,'model').plate; c0 = size(p0.constraints,1);
cm.Value = 'support'; set(tg('v3PlPlace'),'Value','Clamped'); clickAt(ax,150,100); p = P();
okA = size(p.constraints,1) == c0 + 1 && isequal(p.constraints(end,1:3),{true,'Clamped','Segment / point'}) ...
    && isequal(cell2mat(p.constraints(end,4:7)),[150 100 150 100]) && isequal(cell2mat(p.constraints(end,8:12)),logical(typeFlags('Clamped','p')));
cm.Value = 'delete'; clickAt(ax,151,99); okD = size(P().constraints,1) == c0;
cm.Value = 'load'; clickAt(ax,150,100); okP = isequal(P().pointLoads(end,:),{150,100,0,0,100,0,0});
rows(end+1,:) = check('GV59 clicks on the preview write m.plate: place a point support of the chosen type, delete the nearest support, add a point load (G90)',okA && okD && okP, ...
    sprintf('place %d, delete %d, load %d',okA,okD,okP));
push1(tg('v3PlSolve')); m1 = getappdata(fig,'model'); cm.Value = 'support'; clickAt(ax,-10,50); clickAt(ax,350,100); cm.Value = 'load'; clickAt(ax,150,-5);
cm.Value = 'delete'; clickAt(ax,310,100); cm.Value = 'none'; clickAt(ax,150,100); m2 = getappdata(fig,'model');
rows(end+1,:) = check('GV60 a click outside the plate (or with click mode none) changes nothing: inputs and the plate result kept',isequaln(m1.plate,m2.plate) && ~isempty(m2.res.plate),st.Text);
m = getappdata(fig,'model'); m.plate = p0; setappdata(fig,'model',m);
set(tg('v3PlSnap'),'Value',true); cm.Value = 'support'; clickAt(ax,101.3,98.7); xyS = cell2mat(P().constraints(end,4:7)); cm.Value = 'load'; clickAt(ax,101.3,98.7); xyL = cell2mat(P().pointLoads(end,1:2));
set(tg('v3PlSnap'),'Value',false); cm.Value = 'support'; clickAt(ax,101.3,98.7); xyN = cell2mat(P().constraints(end,4:5)); set(tg('v3PlSnap'),'Value',true);
rows(end+1,:) = check('GV61 snap to node: on the grid a clicked support and point load move to the nearest grid node; without snap the click point is kept', ...
    isequal(xyS,[100 100 100 100]) && isequal(xyL,[100 100]) && isequal(xyN,[101.3 98.7]),mat2str([xyS xyL xyN]));
okSn = false(1,2); box = {'v3PlQuad','v3PlTri'};
for k = 1:2
    m = getappdata(fig,'model'); m.plate = p0; m.plate.constraints = cell(0,12); m.plate.outline = num2cell([0 0; 200 0; 200 150; 0 150]); setappdata(fig,'model',m);
    setBox(tg(box{k}),true); cm.Value = 'support'; clickAt(ax,101.3,98.7); p1 = cell2mat(P().constraints(end,4:5)); clickAt(ax,p1(1),p1(2)); p = P(); p2 = cell2mat(p.constraints(end,4:5));
    okSn(k) = size(p.constraints,1) == 2 && ~isequal(p1,[101.3 98.7]) && isequal(p1,p2);
    if k == 1, mq = plateSkewMesh([0 0; 300 0; 360 200; 60 200],linspace(0,1,25),linspace(0,1,17)); okSn(k) = okSn(k) && min(hypot(mq.X(:,1) - p1(1),mq.X(:,2) - p1(2))) < 1e-12; end
    setBox(tg(box{k}),false);
end
rows(end+1,:) = check('GV62 four-sided plate: a clicked point support moves to a node of its mesh, a click on that node keeps it (G134)',okSn(1),'mesh node');
rows(end+1,:) = check('GV63 free outline: a clicked point support moves to a node of the triangle mesh, a click on that node keeps it (G135)',okSn(2),'mesh node');
m = getappdata(fig,'model'); m.plate = p0; setappdata(fig,'model',m); cm.Value = 'vertex'; clickAt(ax,310,100); okR = isequal(P().outline,p0.outline) && startsWith(st.Text,'Warning: Add outline vertex');
setBox(tg('v3PlTri'),true); n = size(P().outline,1); clickAt(ax,310,100); p = P(); okV = size(p.outline,1) == n + 1 && isequal(cell2mat(p.outline(end,:)),[310 100]) && p.a == 310;
push1(tg('v3PlDelVertex')); okV = okV && size(P().outline,1) == n && P().a == 300;
rows(end+1,:) = check('GV64 (G103) add outline vertex: the click is appended (also outside the outline: a follows), Delete last vertex undoes it; with the free outline off the status says so (G114)',okR && okV, ...
    sprintf('refusal %d, vertex %d',okR,okV));
push1(tg('v3PlNewOutline')); okN = isempty(P().outline) && strcmp(cm.Value,'vertex') && P().tri(1) == 1;
for q = [0 0; 200 0; 200 150; 0 150]', clickAt(ax,q(1),q(2)); end
okN = okN && size(P().outline,1) == 4; push1(tg('v3PlSolve')); r = strjoin(cellstr(tg('v3PlReport').Value),newline);
rows(end+1,:) = check('GV65 New outline empties the vertex list and switches to adding vertices; four clicks give a rectangle that solves on the triangle mesh (G121)', ...
    okN && startsWith(st.Text,'Solved') && contains(r,'TRIANGLE mesh'),st.Text);
push1(tg('v3Step3')); pickList(tg('v3AnaList'),2); cm.Value = 'move'; ax.ButtonDownFcn(ax,struct('IntersectionPoint',[199 151 0])); drawnow;
fig.WindowButtonUpFcn(fig,struct('IntersectionPoint',[220 160 0])); drawnow; p = P();
rows(end+1,:) = check('GV66 move outline vertex: the press picks the nearest vertex, the release moves it (vertex list and a follow) (G122)',isequal(cell2mat(p.outline(3,:)),[220 160]) && p.a == 220, ...
    mat2str(cell2mat(p.outline)));
setBox(tg('v3PlTri'),false); set(tg('v3PlPreset'),'Value',6); push1(tg('v3PlPresetApply')); xy = cell2mat(P().constraints(:,4:7));
rows(end+1,:) = check('GV67 preset Four corner point supports: four point supports at the plate corners (G133)', ...
    size(xy,1) == 4 && isequal(xy(:,1:2),xy(:,3:4)) && numel(unique(xy(:,1))) == 2 && numel(unique(xy(:,2))) == 2 && min(xy(:)) == 0,mat2str(xy));
end

function rows = studyChecks()
% GV68-GV79: Analysis > Studies, question-first (plan W2b S5a: sweep, sensitivity, design of experiments, basis values); status line and
% study table against the old GUI's Studies tab; ports of G61-G63, G68, G88, G131, G132, G142
rows = cell(0,3); [d,cS] = guiStubs(); %#ok<ASGLU>
[fig,c2] = newV3(); tg = @(t) findall(fig,'Tag',t); st = tg('v3Status'); %#ok<ASGLU>
if isempty(tg('v3SdQ')), rows(end+1,:) = check('GV68 Analysis > Studies',false,'no question list'); return; end
push1(tg('v3Step3')); pickList(tg('v3AnaList'),3); vis = @(t) strcmp(tg(t).Visible,'on'); S = @() getappdata(fig,'model').study;
pickList(tg('v3SdQ'),1); ok1 = vis('v3SdBlkSweep') && ~vis('v3SdBlkData') && strcmp(S().kind,'Parameter sweep') && isequal(tg('v3SdKind').Items,{'Parameter sweep'});
pickList(tg('v3SdQ'),4); ok4 = vis('v3SdBlkData') && ~vis('v3SdBlkSweep') && ~vis('v3SdBlkRv') && strcmp(S().kind,'Basis values from test data');
pickList(tg('v3SdQ'),2); ok2 = numel(tg('v3SdKind').Items) == 5 && vis('v3SdBlkOut'); pickList(tg('v3SdKind'),'Design of experiments (central composite)'); ok2 = ok2 && vis('v3SdBlkRv') && ~vis('v3SdBlkSweep');
rows(end+1,:) = check('GV68 Studies: the question list shows only the inputs of the chosen question; the method list holds the old study kinds of that question',ok1 && ok2 && ok4, ...
    sprintf('q1 %d, q2 %d, q4 %d',ok1,ok2,ok4));
pickList(tg('v3SdQ'),1); s0 = st.Text; setEd(tg('v3SdTarget'),'1 2'); setEd(tg('v3SdN'),5); pickList(tg('v3SdOut'),'fpf'); s = S();
rows(end+1,:) = check('GV69 the study controls write m.study (the old model file''s study part) without re-analysing the laminate',strcmp(s.target,'1 2') && s.n == 5 && strcmp(s.out,'fpf') && strcmp(st.Text,s0),st.Text);
P = @(varargin) struct(varargin{:}); rv2 = {'Material property','1 Xt','weibull',8; 'Material property','1 Yt','weibull',10};
b = runBoth(fig,P('kind','Parameter sweep','par','Ply angle (group)','target','1','from',0,'to',90,'n',7,'out','Ex'),'sweep angle',{},'study');
b = runBoth(fig,P('kind','Parameter sweep','par','Material property','target','1 Xt','from',1000,'to',2000,'n',5,'out','fpf'),'sweep Xt',b,'study');
b = runBoth(fig,P('kind','Parameter sweep','par','Temperature','target','1','from',20,'to',120,'n',6,'out','fpf'),'sweep T',b,'study');
rows(end+1,:) = check('GV70 text identity: parameter sweeps (ply angle, material property, temperature): status line and table equal the old GUI''s',isempty(b),strjoin(b,'; '));
b = runBoth(fig,P('kind','Sensitivity (one at a time)','delta',5,'out','Ex'),'sensitivity Ex',{},'study');
b = runBoth(fig,P('kind','Sensitivity (one at a time)','delta',10,'out','fpf'),'sensitivity fpf',b,'study');
rows(end+1,:) = check('GV71 text identity: one-at-a-time sensitivity (Ex, 5 %; first-ply failure, 10 %)',isempty(b),strjoin(b,'; '));
b = {}; kd = {'2-level factorial','3-level factorial','central composite','Box-Behnken'};
for k = 1:4, b = runBoth(fig,P('kind',['Design of experiments (' kd{k} ')'],'out','fpf','rv',{rv2}),kd{k},b,'study'); end
b = runBoth(fig,P('kind','Design of experiments (Box-Behnken)','out','Ex','rv',{[rv2; {'Ply thickness','1 2','normal',5}]}),'Box-Behnken 3 factors',b,'study');
rows(end+1,:) = check('GV72 text identity: design of experiments, all four designs (two strength factors; Box-Behnken also with three factors)',isempty(b),strjoin(b,'; '));
cmh = {'106.358 105.899 88.464 103.902 80.206 109.200 61.014 99.321 115.862 82.613 85.369';'115.802 44.322 117.328 88.678 107.677 108.960 116.123 80.233 106.146 104.668 104.235'};
b = runBoth(fig,P('kind','Basis values from test data','data',{cmh},'modcv',true),'basis CMH-17',{},'study');
b = runBoth(fig,P('kind','Basis values from test data','data',{{'5 5 5 5 5 5 6 7 8 9'}},'modcv',false),'basis ties',b,'study');
b = runBoth(fig,P('kind','Basis values from test data','data',{{'1 2 abc'}}),'basis refusal',b,'study');
tE = readtable(fullfile(fileparts(mfilename('fullpath')),'benchmarks','cmh17_example1.csv'),'TextType','char');
b = runBoth(fig,P('kind','Basis values (batches, environments)','data',{cellstr(compose('%s %d %.1f',string(tE.env),tE.batch,tE.value))}),'pooled',b,'study');
rows(end+1,:) = check('GV73 (G142) text identity: basis values (CMH-17 example with modified CV, ties at the bottom, a refusal) and pooled across environments (CMH-17 Example 1)',isempty(b),strjoin(b,'; '));
m = getappdata(fig,'model'); r = m.res.study; t = tg('v3SdTab');
rows(end+1,:) = check('GV74 Results > Studies: a Run switches to the study page; pooled basis values: 5 environments, 3 pooled (G131)', ...
    get(tg('v3ResPages'),'Value') == 13 && contains(st.Text,'5 environments, 3 pooled') && nnz(strcmp(t.Data(:,6),'pooled across environments')) == 3 && isequal(r.data,t.Data),st.Text);
ax = tg('v3SdAx'); ok = true; dr = {};
m.study = setStudy(m.study,P('kind','Parameter sweep','par','Ply angle (group)','target','1','from',0,'to',90,'n',7,'out','Ex')); setappdata(fig,'model',m); push1(tg('v3SdRun'));
ln = findall(ax,'Type','line'); ok = ok && ~isempty(ln) && numel(ln(1).XData) == 7 && size(t.Data,1) == 7; dr{end+1} = 'sweep';
m.study.kind = 'Sensitivity (one at a time)'; setappdata(fig,'model',m); push1(tg('v3SdRun')); ok = ok && ~isempty(findall(ax,'Type','bar')) && any(contains(string(t.Data(:,1)),'thickness')); dr{end+1} = 'tornado';
m.study = setStudy(m.study,P('kind','Design of experiments (central composite)','out','fpf','rv',{rv2})); setappdata(fig,'model',m); push1(tg('v3SdRun'));
ok = ok && contains(st.Text,'9 runs of 2 factors') && ~isempty(findall(ax,'Type','contour')); dr{end+1} = 'contour';
m.study.kind = 'Design of experiments (2-level factorial)'; setappdata(fig,'model',m); push1(tg('v3SdRun')); ok = ok && contains(st.Text,'4 runs of 2 factors') && ~isempty(findall(ax,'Type','bar')); dr{end+1} = 'effects';
m.study = setStudy(m.study,P('kind','Basis values from test data','data',{cmh})); setappdata(fig,'model',m); push1(tg('v3SdRun'));
ok = ok && numel(findall(ax,'Type','line')) >= 4 && any(contains(string(t.Data),'37.89'),'all') && any(contains(string(t.Data),'44.322'),'all'); dr{end+1} = 'basis';
rows(end+1,:) = check('GV75 study plots: sweep line (7 points), sensitivity tornado with the thickness, central-composite contour (9 runs), 2-level effects bars, basis-value fits with B = 37.89 and the outlier (G61, G62, G68, G132)',ok,strjoin(dr,', '));
m = getappdata(fig,'model'); m.study = setStudy(m.study,P('kind','Design of experiments (central composite)','out','fpf','rv',{rv2})); r1 = modelStudy(m); r2 = modelStudy(m);
setappdata(fig,'model',m); push1(tg('v3SdRun')); np = @(r) rmfield(r,'plot');      % the plot data holds the fit's predict handle, new per call
rows(end+1,:) = check('GV76 modelStudy is pure: twice the same result, equal to the study the window shows (plot data aside: it holds a function handle)', ...
    isequaln(np(r1),np(r2)) && isequaln(np(r1),np(getappdata(fig,'model').res.study)) && isequaln(r1.plot.Rd.runs,r2.plot.Rd.runs),'model struct');
fc = fullfile(d,'study.csv'); setappdata(0,'cltGuiTestFile',fc);
m.study = setStudy(m.study,P('kind','Parameter sweep','par','Ply angle (group)','target','1','from',0,'to',90,'n',7,'out','Ex')); setappdata(fig,'model',m); push1(tg('v3SdRun')); push1(tg('v3SdExport'));
tc = table(); if isfile(fc), tc = readtable(fc); end
rows(end+1,:) = check('GV77 Export CSV writes the study table (7 rows, column Ex; G63)',height(tc) == 7 && any(strcmp(tc.Properties.VariableNames,'Ex')) && contains(st.Text,'study.csv'),st.Text);
push1(tg('v3Step1')); tL = tg('v3Layers'); d0 = tL.Data; editCell(tL,1,2,30); okL = isempty(getappdata(fig,'model').res.study) && isempty(t.Data); editCell(tL,1,2,d0{1,2});
push1(tg('v3SdRun')); push1(tg('v3Step3')); pickList(tg('v3AnaList'),2); setEd(tg('v3PlA'),250); okP = isempty(getappdata(fig,'model').res.study); setEd(tg('v3PlA'),300);
push1(tg('v3SdExport')); okE = startsWith(st.Text,'Study: run a study first');
rows(end+1,:) = check('GV78 a laminate change and a plate change drop the shown study (user decision); Export without a study says so',okL && okP && okE,sprintf('laminate %d, plate %d, export %d',okL,okP,okE));
pickList(tg('v3AnaList'),3); pickList(tg('v3SdQ'),2); tR = tg('v3SdRv'); n0 = size(S().rv,1); push1(tg('v3SdAddRv')); okA = size(S().rv,1) == n0 + 1 && size(tR.Data,1) == n0 + 1;
selRow(tR,n0 + 1); push1(tg('v3SdDelRv')); okD = size(S().rv,1) == n0; tR.Data{1,4} = 13; tR.CellEditCallback(tR,struct('Indices',[1 4])); drawnow; okE = S().rv{1,4} == 13;
B = saveBase(fig,d,'GV79 example 1'); in = B.inputs; in.study = setStudy(in.study,P('kind','Design of experiments (Box-Behnken)','target','1 2')); mi = modelImportOld(getappdata(fig,'model'),in);
rows(end+1,:) = check('GV79 random inputs: Add, Delete and a cell edit write m.study.rv (G88); modelImportOld reads the study part of an old model file', ...
    okA && okD && okE && strcmp(mi.study.kind,'Design of experiments (Box-Behnken)') && strcmp(mi.study.target,'1 2'),sprintf('add %d, delete %d, edit %d',okA,okD,okE));
end

function rows = scatterChecks()
% GV80-GV86: Analysis > Studies, question "How likely is failure, with scatter?" (plan W2b S5b: Monte Carlo and FORM / SORM of the
% laminate and of the solved plate, correlations, random inputs from material SD); against the old GUI; ports of G65, G66, G77, G80, G129, G130
rows = cell(0,3); [d,cS] = guiStubs(); %#ok<ASGLU>
[fig,c2] = newV3(); tg = @(t) findall(fig,'Tag',t); st = tg('v3Status'); %#ok<ASGLU>
if isempty(tg('v3SdMcN')), rows(end+1,:) = check('GV80 Studies: Monte Carlo inputs',false,'no sample field'); return; end
push1(tg('v3Step3')); pickList(tg('v3AnaList'),3); vis = @(t) strcmp(tg(t).Visible,'on'); S = @() getappdata(fig,'model').study;
pickList(tg('v3SdQ'),3); ok3 = vis('v3SdBlkMc') && vis('v3SdBlkRv') && numel(tg('v3SdKind').Items) == 4 && strcmp(S().kind,'Monte Carlo');
setEd(tg('v3SdMcN'),321); setEd(tg('v3SdSeed'),7); setBox(tg('v3SdUlt'),true); setEd(tg('v3SdCorr'),'1 2 0.5'); s = S();
okW = s.mcN == 321 && s.seed == 7 && s.ult && strcmp(s.corr,'1 2 0.5'); setBox(tg('v3SdUlt'),false); setEd(tg('v3SdCorr'),'');
pickList(tg('v3SdQ'),2); ok2 = ~vis('v3SdBlkMc');
rows(end+1,:) = check('GV80 question "How likely is failure": four methods, the random inputs and the Monte Carlo inputs (samples, seed, ultimate, correlations) write m.study; other questions hide them', ...
    ok3 && okW && ok2,sprintf('q3 %d, write %d, q2 %d',ok3,okW,ok2));
P = @(varargin) struct(varargin{:}); rv0 = studyDefaultRv(); rvM = rv0(1:2,:);
b = runBoth(fig,P('kind','Monte Carlo','out','fpf','rv',{rv0},'mcN',300,'seed',1,'ult',false,'corr',''),'MC',{},'study');
b = runBoth(fig,P('kind','Monte Carlo','out','ult','rv',{rv0},'mcN',60,'seed',3,'ult',true,'corr',''),'MC ultimate',b,'study');
b = runBoth(fig,P('kind','Monte Carlo','out','fpf','rv',{rvM},'mcN',300,'seed',1,'ult',false,'corr','1 2 0.8'),'MC correlated',b,'study');
b = runBoth(fig,P('kind','Monte Carlo','out','fpf','rv',{rvM},'mcN',300,'seed',1,'ult',false,'corr','1 2 1.5'),'MC wrong correlation',b,'study');
b = runBoth(fig,P('kind','Monte Carlo','out','fpf','rv',{rvM},'mcN',300,'seed',1,'ult',false,'corr','1 5 0.3'),'MC wrong pair',b,'study');
rows(end+1,:) = check('GV81 (G80) text identity: Monte Carlo of the laminate (first-ply, ultimate, correlated) and two refusals (rho 1.5, row 5 of 2)',isempty(b),strjoin(b,'; '));
b = runBoth(fig,P('kind','Reliability (FORM / SORM)','rv',{rv0},'corr',''),'FORM',{},'study');
b = runBoth(fig,P('kind','Reliability (FORM / SORM)','rv',{rvM},'corr','1 2 0.5'),'FORM correlated',b,'study');
rows(end+1,:) = check('GV82 text identity: FORM / SORM of the laminate, independent and correlated inputs',isempty(b),strjoin(b,'; '));
m = getappdata(fig,'model'); m.study = setStudy(m.study,P('kind','Monte Carlo (plate)','mcN',20)); setappdata(fig,'model',m); push1(tg('v3SdRun')); okR = startsWith(st.Text,'Study failed: solve the plate first');
push1(tg('v3PlSolve'));
b = runBoth(fig,P('kind','Monte Carlo (plate)','rv',{rvM},'mcN',50,'seed',1,'corr',''),'plate MC',{},'study');
b = runBoth(fig,P('kind','Reliability (plate)','rv',{rvM},'corr',''),'plate FORM',b,'study');
rows(end+1,:) = check('GV83 (G129) text identity: Monte Carlo (50 samples) and FORM / SORM of the solved plate; before a plate solve the plate kinds are refused',isempty(b) && okR,strjoin([b {st.Text}],'; '));
ax = tg('v3SdAx'); t = tg('v3SdTab');
m = getappdata(fig,'model'); m.study = setStudy(m.study,P('kind','Monte Carlo','out','fpf','rv',{rv0},'mcN',200,'seed',1,'ult',false,'corr','')); setappdata(fig,'model',m); push1(tg('v3SdRun'));
okM = ~isempty(findall(ax,'Type','line')) && any(contains(string(t.Data(:,1)),'probability of failure')) && any(contains(string(t.Data(:,1)),'B-basis')) && contains(st.Text,'Monte Carlo');
fm = fullfile(d,'mc.csv'); setappdata(0,'cltGuiTestFile',fm); push1(tg('v3SdExport')); tm = table(); if isfile(fm), tm = readtable(fm); end
m.study.kind = 'Reliability (FORM / SORM)'; setappdata(fig,'model',m); push1(tg('v3SdRun'));
okF = ~isempty(findall(ax,'Type','bar')) && any(strcmp(t.Data(:,1),'reliability index beta')) && any(startsWith(t.Data(:,1),'design point'));
rows(end+1,:) = check('GV84 Monte Carlo plot and summary (probability of failure, B-basis; G65), its samples exported as CSV (200 rows, column lambda; G66), FORM / SORM importance bars and design point (G130)', ...
    okM && height(tm) == 200 && any(strcmp(tm.Properties.VariableNames,'lambda')) && okF,sprintf('MC %d, CSV %d rows, FORM %d',okM,height(tm),okF));
m = getappdata(fig,'model'); m.matStats = m.matStats([],:); setappdata(fig,'model',m); pickList(tg('v3SdQ'),3); push1(tg('v3SdFromSD')); okN = startsWith(st.Text,'Warning: No imported material statistics');
nm = m.mats{1,1}; m.matStats = cell2table({nm,'E1',130,2.6,12,'lab';nm,'Xt',2000,100,18,'lab';nm,'Yt',60,4,20,'lab';nm,'E2',9,0,5,'lab'},'VariableNames',m.matStats.Properties.VariableNames);
setappdata(fig,'model',m); push1(tg('v3SdFromSD')); rv = S().rv;
okS = size(rv,1) == 3 && isequal(rv(:,2)',{'1 E1','1 Xt','1 Yt'}) && strcmp(rv{2,3},'weibull') && abs(rv{2,4} - 5) < 1e-9 && strcmp(rv{1,3},'normal') && isequal(tg('v3SdRv').Data,rv);
rows(end+1,:) = check('GV85 Random inputs from material SD: one input per property with an SD (strengths Weibull, others normal, CoV = SD / mean; G77); none imported: the status says so',okS && okN,st.Text);
m = getappdata(fig,'model'); m.study = setStudy(m.study,P('kind','Monte Carlo','out','fpf','rv',{rv0},'mcN',100,'seed',2,'ult',false,'corr','')); r1 = modelStudy(m); r2 = modelStudy(m);
rows(end+1,:) = check('GV86 modelStudy is pure for Monte Carlo (same seed: the same samples and summary twice)',isequaln(r1,r2),'model struct');
end

function rows = layupOptChecks()
% GV87-GV94: Analysis > Layup optimisation and its Results page (plan W2b S6); status line and designs table against the old GUI's
% Layup optimisation tab; ports of G71-G75, G140
rows = cell(0,3); [d,cS] = guiStubs(); %#ok<ASGLU>
[fig,c2] = newV3(); tg = @(t) findall(fig,'Tag',t); st = tg('v3Status'); %#ok<ASGLU>
if isempty(tg('v3OpObj')), rows(end+1,:) = check('GV87 Analysis > Layup optimisation',false,'no objective list'); return; end
push1(tg('v3Step3')); pickList(tg('v3AnaList'),4); L0 = @() getappdata(fig,'model').lo; m = getappdata(fig,'model');
okF = isequal(tg('v3OpRules').Parent.RowHeight{tg('v3OpRules').Layout.Row},0); push1(tg('v3OpRulesLink')); okF = okF && ~isequal(tg('v3OpRules').Parent.RowHeight{tg('v3OpRules').Layout.Row},0);
okM = isequal(tg('v3OpMat').Items,m.mats(:,1)') && numel(tg('v3OpObj').Items) == 7; s0 = st.Text;
setEd(tg('v3OpPlies'),'24'); setEd(tg('v3OpMat'),2); setBox(tg('v3OpMin10'),true); setEd(tg('v3OpAng'),'0 30 90'); lo = L0();
okW = strcmp(lo.plies,'24') && lo.mat == 2 && lo.min10 && strcmp(lo.ang,'0 30 90') && strcmp(st.Text,s0);
setEd(tg('v3OpPlies'),'16'); setEd(tg('v3OpMat'),1); setBox(tg('v3OpMin10'),false); setEd(tg('v3OpAng'),'0 45 90');
rows(end+1,:) = check('GV87 Layup optimisation page: seven objectives (two double-double, X33), the materials by name, the design rules folded at first; the controls write m.lo (the old model file''s lo part) without re-analysing', ...
    okF && okM && okW,sprintf('fold %d, lists %d, write %d',okF,okM,okW));
P = @(varargin) struct(varargin{:});
b = runBoth(fig,P('obj','both','plies','16'),'default',{},'lo');
b = runBoth(fig,P('obj','failure','plies','16'),'failure',b,'lo');
b = runBoth(fig,P('obj','buckling','plies','16'),'buckling',b,'lo');
b = runBoth(fig,P('obj','stiffness','plies','16','ang','0 30 60 90'),'stiffest, angles',b,'lo');
b = runBoth(fig,P('obj','minplies','plies','16 32','ang','0 45 90'),'fewest plies',b,'lo');
b = runBoth(fig,P('obj','both','plies','24','min10',true,'outer',true,'n090',true,'share',60),'design rules',b,'lo');
rows(end+1,:) = check('GV88 text identity: maximum of the smaller, failure, buckling, stiffest with angles 0 30 60 90, fewest plies 16-32, design rules on',isempty(b),strjoin(b,'; '));
v0 = [tg('v3Load1').Value tg('v3Load3').Value]; setEd(tg('v3Load1'),-50); setEd(tg('v3Load3'),100);
b = runBoth(fig,P('obj','buckling','plies','16','min10',false,'outer',false,'n090',false,'share',0),'shear and compression',{},'lo');
setEd(tg('v3Load1'),v0(1)); setEd(tg('v3Load3'),v0(2));
setEd(tg('v3Crit'),6);
b = runBoth(fig,P('obj','failure','plies','16'),'mechanism criterion',b,'lo'); setEd(tg('v3Crit'),4);
b = runBoth(fig,P('obj','both','plies','abc'),'plies refusal',b,'lo');
b = runBoth(fig,P('obj','both','plies','16','min10',true,'share',10),'no design',b,'lo');
rows(end+1,:) = check('GV89 text identity: shear and compression (G140), a mechanism criterion (searched with Tsai-Wu), refusals (plies not a number; no design satisfies the rules)',isempty(b),strjoin(b,'; '));
m = getappdata(fig,'model'); m.lo = setStudy(m.lo,P('obj','stiffness','plies','16','ang','0 45 90','min10',false,'share',0)); setappdata(fig,'model',m); push1(tg('v3OpRun'));
t = tg('v3OpTab'); cn = string(t.ColumnName); pc = findall(tg('v3OpAx'),'Type','patch'); ec = arrayfun(@(p) isequal(p.EdgeColor,[1 0 0]),pc);
rows(end+1,:) = check('GV90 Results > Layup optimisation: a Run switches to the page; designs tabulated with stiffness index, the five criteria, critical ply and required ply t; stack drawn, critical ply outlined (G71, G74)', ...
    get(tg('v3ResPages'),'Value') == 14 && size(t.Data,1) >= 1 && all(arrayfun(@(w) any(contains(cn,w)),["stiffness index","Hashin","max strain","critical ply","ply t for factor 1"])) && numel(pc) >= 16 && any(ec) && startsWith(st.Text,'Layup optimisation:'),st.Text);
lay = str2num(t.Data{1,2}); push1(tg('v3OpUse')); m = getappdata(fig,'model'); %#ok<ST2NM>
rows(end+1,:) = check('GV91 Use this layup: the layer table holds the optimised 16 plies of the chosen material and ply t, step 1 shows it, the optimisation stays (G72)', ...
    size(m.layers,1) == 16 && isequal(cell2mat(m.layers(:,2))',lay) && all(strcmp(m.layers(:,1),m.mats{m.lo.mat,1})) && getappdata(fig,'step') == 1 && ~isempty(m.res.lo) && ~isempty(t.Data),sprintf('%d layers',size(m.layers,1)));
push1(tg('v3Step2')); setEd(tg('v3Load2'),5); ok1 = isempty(getappdata(fig,'model').res.lo) && isempty(t.Data); setEd(tg('v3Load2'),0);
push1(tg('v3OpRun')); push1(tg('v3Step3')); pickList(tg('v3AnaList'),2); setEd(tg('v3PlB'),150); ok2 = isempty(getappdata(fig,'model').res.lo); setEd(tg('v3PlB'),200);
push1(tg('v3OpRun')); push1(tg('v3Step3')); pickList(tg('v3AnaList'),2); setEd(tg('v3PlNx'),20); ok3 = ~isempty(getappdata(fig,'model').res.lo);
rows(end+1,:) = check('GV92 a load change and a plate-size change drop the shown optimisation; a mesh change keeps it (user decision: dropped only when its inputs change)',ok1 && ok2 && ok3,sprintf('load %d, size %d, mesh %d',ok1,ok2,ok3));
fo = fullfile(d,'opt.csv'); setappdata(0,'cltGuiTestFile',fo); push1(tg('v3OpExport')); to = table(); if isfile(fo), to = readtable(fo,'Delimiter',','); end
okE = height(to) == size(t.Data,1) && width(to) == numel(t.ColumnName); push1(tg('v3Step2')); setEd(tg('v3Load2'),5); push1(tg('v3OpExport')); okN = startsWith(st.Text,'Run the layup optimisation first'); setEd(tg('v3Load2'),0);
rows(end+1,:) = check('GV93 Export CSV writes the designs table (G75); without a shown optimisation the status says so',okE && okN,sprintf('CSV %d x %d, table %d x %d, refusal %d',size(to),size(t.Data,1),numel(t.ColumnName),okN));
m = getappdata(fig,'model'); r1 = modelLayupOpt(m); r2 = modelLayupOpt(m); B = saveBase(fig,d,'GV94 after the optimisations'); in = B.inputs; in.lo.plies = '24'; in.lo.obj = 'stiffness'; mi = modelImportOld(m,in);
rows(end+1,:) = check('GV94 modelLayupOpt is pure (twice the same result); modelImportOld reads the lo part of an old model file (G73)',isequaln(r1,r2) && strcmp(mi.lo.plies,'24') && strcmp(mi.lo.obj,'stiffness'),'model struct');
% GV174-GV176: double-double objectives (roadmap X33 stage A)
setEd(tg('v3OpObj'),'ddStrength'); push1(tg('v3OpRun')); t = tg('v3OpTab'); r = getappdata(fig,'model').res.lo;
sc = findall(tg('v3OpAx'),'Type','scatter'); cb = findall(fig,'Type','colorbar');
rows(end+1,:) = check('GV174 Double-double: strongest: the Phi-Psi map drawn with a colour bar, the designs table lists [+-Phi/+-Psi]_nT, the status names the homogenized model', ...
    numel(sc) == 1 && ~isempty(cb) && startsWith(t.Data{1,2},'[+-') && startsWith(st.Text,'Layup optimisation (double-double):') && size(r.map,1) == 4186,sprintf('%s; %s',t.Data{1,2},st.Text(1:min(60,end))));
push1(tg('v3OpUse')); m = getappdata(fig,'model'); a = cell2mat(m.layers(:,2))';
rows(end+1,:) = check('GV175 Use this layup with a DD: the block repeated, not mirrored ([+Phi -Phi +Psi -Psi] n times), material and ply t of the optimisation', ...
    isequal(a,r.full(1,1:r.np(1))) && isequal(a(1:4),[r.full(1,1) -r.full(1,1) r.full(1,3) -r.full(1,3)]) && all(strcmp(m.layers(:,1),m.mats{m.lo.mat,1})),mat2str(a,4));
push1(tg('v3Step2')); v0 = tg('v3Load1').Value; setEd(tg('v3Load1'),-300); push1(tg('v3Step3')); pickList(tg('v3AnaList'),4);
setEd(tg('v3OpObj'),'ddPlies'); push1(tg('v3OpRun')); t = tg('v3OpTab'); n = cellfun(@(c) sscanf(c(strfind(c,'(')+1:end),'%d'),t.Data(:,2));
okP = all(mod(n,4) == 0) && strcmp(t.Data{1,6},'buckling') && startsWith(st.Text,'Layup optimisation (double-double):');
push1(tg('v3Step2')); setEd(tg('v3Load4'),10); push1(tg('v3Step3')); pickList(tg('v3AnaList'),4); push1(tg('v3OpRun'));
okR = startsWith(st.Text,'Layup optimisation failed: Bending moments'); setEd(tg('v3Load4'),0); setEd(tg('v3Load1'),v0); setEd(tg('v3OpObj'),'both');
rows(end+1,:) = check('GV176 Double-double: fewest plies under compression: plies in blocks of 4, buckling governs; bending moments refused (X34)',okP && okR,sprintf('plies %s, refusal %d',mat2str(n'),okR));
end

function rows = zoneChecks()
% GV177-GV179: laminate zones on Analysis > Plate (roadmap X33 stage B, ply drops)
rows = cell(0,3); [d,cS] = guiStubs(); [fig,c2,tg,st] = plateWin(); rp = @() plRep(fig); %#ok<ASGLU>
push1(tg('v3PlAddZone')); m = getappdata(fig,'model'); z = m.plate.zones; push1(tg('v3PlSolve')); r = rp(); pr = getappdata(fig,'model').res.plate;
w = modelPlateSolve(getappdata(fig,'model'),'static').Res.w; okW = abs(max(abs(pr.Res.w(:)))/max(abs(w(:))) - 1) < 1e-12;
rows(end+1,:) = check('GV177 Add zone writes a row (right third, DD block x 2); Solve reports the plate with laminate zones and a first-ply factor per zone, the field map says there are no ply maps; same deflection as modelPlateSolve', ...
    size(z,1) == 1 && isequal(z(1,6:7),{'20 -20 66 -66',2}) && startsWith(st.Text,'Solved') && contains(r,'Plate with laminate zones') && contains(r,'zone 1 [') && okW ...
    && contains(tg('v3PlFieldMap').Title.String,'No ply field maps'),st.Text);
editCell(tg('v3PlCons'),1,2,'Fixed (all DOF)'); push1(tg('v3PlAddEdgeLoad')); n = size(getappdata(fig,'model').plate.distLoads,1); editCell(tg('v3PlDist'),n,8,-10); push1(tg('v3PlBuckle'));
l1 = getappdata(fig,'model').res.plate.eig.val(1); okB = startsWith(st.Text,'buckle analysis done');
P = modelPlateInput(getappdata(fig,'model')); P.analysis = 'buckle'; P.nmodes = 1; lS = plateSolve(P).buck.lambda(1);
editCell(tg('v3PlZones'),1,1,false); push1(tg('v3PlBuckle')); l0 = getappdata(fig,'model').res.plate.eig.val(1); editCell(tg('v3PlZones'),1,1,true);
rows(end+1,:) = check('GV178 Buckling with a laminate zone: the factor equals the solver''s (modelPlateInput, plateSolve) and differs from the plate without the zone', ...
    okB && abs(l1/lS - 1) < 1e-10 && abs(l1/l0 - 1) > 1e-3,sprintf('with zone %.5g, solver %.5g, without %.5g',l1,lS,l0));
fz = fullfile(d,'zones.mat'); setappdata(0,'cltGuiTestFile',fz); mi = tg('v3MenuSave'); mi.MenuSelectedFcn(mi,[]); drawnow;
push1(tg('v3PlDelZone')); mi = tg('v3MenuOpen'); mi.MenuSelectedFcn(mi,[]); drawnow; okF = isequal(getappdata(fig,'model').plate.zones,z) || isequal(getappdata(fig,'model').plate.zones(:,2:7),z(:,2:7));
m = getappdata(fig,'model'); m.plate.map(1) = 1; m.plate.cutouts = {true,'Circle',150,100,30,0}; setappdata(fig,'model',m); push1(tg('v3PlSolve'));
okR = contains(st.Text,'Laminate zones work on the rectangular grid mesh only');
rows(end+1,:) = check('GV179 laminate zones are saved with the model file and read back; the exact hole mesh refuses them',okF && okR,sprintf('file %d, refusal %d (%s)',okF,okR,st.Text));
end

function rows = massChecks()
% GV187-GV192: self-weight and masses on Analysis > Plate > Loads (roadmap X105)
rows = cell(0,3); [d,cS] = guiStubs(); [fig,c2,tg,st] = plateWin(); rp = @() plRep(fig); md = @() getappdata(fig,'model'); %#ok<ASGLU>
box(tg('v3PlGrav'),true); on = md().plate.grav; box(tg('v3PlGrav'),false); off = md().plate.grav;
rows(end+1,:) = check('GV187 the self-weight box and the gravity vector write plate.grav [on gx gy gz] (default gz = -9.81 m/s2); off, the model file has no gravity field', ...
    isequal(on,[1 0 0 -9.81]) && off(1) == 0 && tg('v3PlGravZ').Value == -9.81 && ~isfield(modelExportOld(md()).plate,'grav'),mat2str(on));
push1(tg('v3PlAddMass')); push1(tg('v3PlAddMassPatch')); push1(tg('v3PlAddMass')); setappdata(fig,'plSel_v3PlMass',3); push1(tg('v3PlDelMass'));
m = md(); P = modelPlateInput(m); a = m.plate.a; b = m.plate.b;
rows(end+1,:) = check('GV188 Add point mass / Add mass patch / Delete selected mass edit the masses table; the solver input gets masses [a/2 b/2 1 kg] in tonne and the patch 10 kg/m2 in tonne/mm2', ...
    size(m.plate.masses,1) == 2 && isequal(P.masses,[a/2 b/2 1e-3]) && isequal(P.mpatch,[1e-8 0 0 a b 0]),mat2str(P.mpatch));
box(tg('v3PlGrav'),true); push1(tg('v3PlSolve')); r = rp(); R = modelPlateSolve(md(),'static').Res;
rows(end+1,:) = check('GV189 Solve with self-weight: the report gives the weight, the mass (plate and masses) and its centre; same weight as modelPlateSolve', ...
    startsWith(st.Text,'Solved') && contains(r,'of which weight') && contains(r,sprintf('mass %.4g kg',R.weight.mass)),st.Text);
push1(tg('v3PlModal')); f1 = md().res.plate.eig.val(1); P = modelPlateInput(md()); P.analysis = 'modal'; P.nmodes = 2; fS = plateSolve(P).modal.f(1);
editCell(tg('v3PlMass'),1,1,false); editCell(tg('v3PlMass'),2,1,false); push1(tg('v3PlModal')); f0 = md().res.plate.eig.val(1);
rows(end+1,:) = check('GV190 Natural frequencies with a point mass and a mass patch: the first frequency equals the solver''s and is below the plate''s own', ...
    abs(f1/fS - 1) < 1e-10 && f1 < f0,sprintf('with masses %.5g Hz, solver %.5g, without %.5g',f1,fS,f0));
editCell(tg('v3PlMass'),1,1,true); m = md(); fz = fullfile(d,'masses.mat'); setappdata(0,'cltGuiTestFile',fz); mi = tg('v3MenuSave'); mi.MenuSelectedFcn(mi,[]); drawnow;
push1(tg('v3PlDelMass')); box(tg('v3PlGrav'),false); mi = tg('v3MenuOpen'); mi.MenuSelectedFcn(mi,[]); drawnow; m2 = md();
rows(end+1,:) = check('GV191 gravity and masses are saved with the model file and read back',isequal(m2.plate.grav,m.plate.grav) && isequal(m2.plate.masses,m.plate.masses), ...
    sprintf('%d mass rows',size(m2.plate.masses,1)));
m = md(); m.res.M.rho(:) = 0; setappdata(fig,'model',m); push1(tg('v3PlSolve'));   % the laminate result without densities
rows(end+1,:) = check('GV192 self-weight with a material without density: Solve is refused and the status names the density',contains(st.Text,'density'),st.Text);
end

function rows = feRerankChecks()
% GV180-GV182: layup optimisation re-ranked on the plate model (roadmap X32b)
rows = cell(0,3); [d,cS] = guiStubs(); [fig,c2] = newV3(); tg = @(t) findall(fig,'Tag',t); st = tg('v3Status'); %#ok<ASGLU>
push1(tg('v3Step2')); setEd(tg('v3Load1'),-100); push1(tg('v3Step3')); pickList(tg('v3AnaList'),4);
setEd(tg('v3OpObj'),'buckling'); setEd(tg('v3OpPlies'),'16'); setBox(tg('v3OpFE'),true); setEd(tg('v3OpFEK'),5); push1(tg('v3OpRun'));
t = tg('v3OpTab'); r = getappdata(fig,'model').res.lo; rk = cell2mat(t.Data(:,end));
rows(end+1,:) = check('GV180 re-rank on the plate model: K designs in FE order with FE buckling, FE failure and closed-form rank columns; the status names the re-ranking', ...
    size(t.Data,1) == 5 && numel(t.ColumnName) == 17 && isequal(sort(rk)',1:5) && contains(st.Text,'Re-ranked on the plate model') && issorted(-cell2mat(t.Data(:,15))),st.Text(max(1,end-150):end));
push1(tg('v3OpUse')); m = getappdata(fig,'model'); a = cell2mat(m.layers(:,2))';
rows(end+1,:) = check('GV181 Use this layup on a re-ranked table: the first row is the FE best (its closed-form candidate), not the closed-form first',isequal(a,r.full(r.row2cand(1),1:r.np(r.row2cand(1)))),mat2str(a));
push1(tg('v3Step3')); pickList(tg('v3AnaList'),4); push1(tg('v3OpRun')); push1(tg('v3Step3')); pickList(tg('v3AnaList'),2); setEd(tg('v3PlNx'),20);
okD = isempty(getappdata(fig,'model').res.lo); fz = fullfile(d,'fe.mat'); setappdata(0,'cltGuiTestFile',fz); mi = tg('v3MenuSave'); mi.MenuSelectedFcn(mi,[]); drawnow;
lo = loadModel(fz).inputs.lo; pickList(tg('v3AnaList'),4); setBox(tg('v3OpFE'),false); push1(tg('v3OpRun'));
rows(end+1,:) = check('GV182 a mesh change drops a re-ranked optimisation (it depends on the plate); the model file keeps the re-rank setting; re-ranking off gives the 14 columns back', ...
    okD && lo.feOn && lo.feK == 5 && numel(tg('v3OpTab').ColumnName) == 14,sprintf('dropped %d, file %d / %d, columns %d',okD,lo.feOn,lo.feK,numel(tg('v3OpTab').ColumnName)));
end

function rows = stackChecks()
% GV183-GV185: layup optimisation with moments, single plies and the real double-double stack (roadmap X34)
rows = cell(0,3); [fig,c2] = newV3(); tg = @(t) findall(fig,'Tag',t); st = tg('v3Status'); %#ok<ASGLU>
push1(tg('v3Step2')); setEd(tg('v3Load4'),20); push1(tg('v3Step3')); pickList(tg('v3AnaList'),4);
setEd(tg('v3OpObj'),'failure'); setEd(tg('v3OpPlies'),'16'); push1(tg('v3OpRun')); s1 = st.Text; t = tg('v3OpTab');
rows(end+1,:) = check('GV183 a bending moment in the loads: the layup optimisation runs the moment-aware search (symmetric stacks, all 81 evaluated, proven) and tabulates the designs', ...
    contains(s1,'moments and coupling included') && contains(s1,'proven optimum') && size(t.Data,1) >= 1,s1);
push1(tg('v3OpRulesLink')); setBox(tg('v3OpSingle'),true); setBox(tg('v3OpBal'),true); setEd(tg('v3OpPlies'),'8'); push1(tg('v3OpRun')); s2 = st.Text;
lay = str2num(tg('v3OpTab').Data{1,2}); push1(tg('v3OpUse')); a = cell2mat(getappdata(fig,'model').layers(:,2))'; %#ok<ST2NM>
rows(end+1,:) = check('GV184 single plies, balanced: all 65 536 stacks of 0, +-45, 90 evaluated; the best 8-ply stack has as many -45 as +45 plies; Use this layup writes it as it is (unsymmetric allowed)', ...
    contains(s2,'single plies') && contains(s2,'proven optimum (all 65536') && sum(lay == 45) == sum(lay == -45) && isequal(a,lay),sprintf('%s; %s',mat2str(lay),s2));
push1(tg('v3Step3')); pickList(tg('v3AnaList'),4); setBox(tg('v3OpSingle'),false); setEd(tg('v3OpObj'),'ddStrength'); setBox(tg('v3OpDDReal'),true); setEd(tg('v3OpPlies'),'16');
push1(tg('v3OpRun')); r = getappdata(fig,'model').res.lo;
rows(end+1,:) = check('GV185 Double-double, real stack: the map of [+-Phi/+-Psi]_4T stacks with the moment (16 plies each), the status names the double-double result', ...
    startsWith(st.Text,'Layup optimisation (double-double)') && contains(st.Text,'_4T (16 plies)') && contains(st.Text,'Real stack') && all(r.map(:,5) == 16),st.Text(1:min(80,end)));
end

function rows = fileChecks()
% GV95-GV103: File > Open model / Save model (plan W2b S7a): old model files open in v3 with the old GUI's texts and status, v3 files
% round-trip and open in the old GUI, same inputs give the same hash; ports of G20, G20b, G21, G41, G47, G49, G51, G53, G56, G58, G64,
% G67, G70, G73, G77, G84, G105
rows = cell(0,3); [d,cS] = guiStubs(); %#ok<ASGLU>
[fig,c2] = newV3(); tg = @(t) findall(fig,'Tag',t); st = tg('v3Status'); %#ok<ASGLU>
if isempty(tg('v3MenuOpen')) || isempty(tg('v3MenuSave')), rows(end+1,:) = check('GV95 (G21) File > Open / Save model',false,'no menu items'); return; end
B = saveBase(fig,d,'GV95 example 1'); B0 = B;
b = openBoth(fig,d,B,'default',false,{});
B = saveBase(fig,d,'GV95 sandwich solved');
b = openBoth(fig,d,B,'sandwich with a plate result',true,b);
rows(end+1,:) = check('GV95 (G21) an old model file opens in v3: status (results reproduce, laminate and plate), laminate report and info line equal the old GUI''s after its own load (default; sandwich with a solved plate; G21)', ...
    isempty(b),strjoin(b,'; '));
B = saveBase(fig,d,'GV96 example 1',B0); in = B.inputs;
nM = size(in.materials,1); ls = @(v) strjoin(compose('%g',v(1:nM)),', ');                % one value per material, as the old GUI asks
in.env = setStudy(in.env,struct('on',true,'T',80,'Mc',0.5,'dTz',30,'k3',ls([0.6 0.04 0.3 0.2]),'moist','diffusion','D3',ls([1e-6 2e-6 3e-6 4e-6]),'Mm',ls([1.5 1.2 1.1 1]),'days',30));
b = openBoth(fig,d,setfield(B,'inputs',in),'hot / wet, gradient with k3, diffusion with D3 / Mm',false,{}); %#ok<SFLD>
in.env.k3 = ls([0.6 0.04 0.3 0.2]); in.env.k3 = in.env.k3(1:find(in.env.k3 == ',',1,'last') - 1); fw = fullfile(d,'wrong.mat'); saveModel(fw,setfield(B,'inputs',in)); %#ok<SFLD>
setappdata(0,'cltGuiTestFile',fw); mi = tg('v3MenuOpen'); mi.MenuSelectedFcn(mi,[]); drawnow;
if ~startsWith(st.Text,'Warning: The file does not fit this program version: k3 in the model file'), b{end+1} = ['k3 list one short: ' st.Text]; end
in = B.inputs; in.fail.crit = 6; in.fail.nlShear = true; in.fe.b = 14;
b = openBoth(fig,d,setfield(B,'inputs',in),'mechanism criterion, nonlinear shear, free-edge width',false,b); %#ok<SFLD>
ssw = @(xy) {true,'Pinned / soft SS (w only)','Segment / point',xy(1),xy(2),xy(3),xy(4),false,false,true,false,false};
in = B.inputs; in.plate.tri = [1 12 1]; in.constraints = [ssw([0 0 300 0]); ssw([300 0 300 120]); ssw([300 120 180 200]); ssw([180 200 0 200]); ssw([0 200 0 0])];
in.plate.mesh = 'scenario'; in.plate.target = 7; in.plate.theory = 'fsdt'; in.trans.zeta = 3;
b = openBoth(fig,d,setfield(B,'inputs',in),'free outline, mesh mode, transient settings',true,b); %#ok<SFLD>
rows(end+1,:) = check('GV96 cross-load: hot / wet with k3, D3, Mm (a list one value short is refused with the reason); mechanism criterion with nonlinear shear and free-edge width; free outline with mesh mode and transient settings: the same texts and status in both GUIs (G41, G49, G51, G53, G56, G58, G105)', ...
    isempty(b),strjoin(b,'; '));
in = B.inputs; in.materials = in.materials(:,1:24); in.fail.nlShear = true;
b = openBoth(fig,d,setfield(B,'inputs',in),'material table of an older version (24 columns), nonlinear shear',false,{}); %#ok<SFLD>
m = getappdata(fig,'model');
rows(end+1,:) = check('GV97 a model file of an older version (24 material columns) opens in v3 with the current 30 columns and the old GUI''s report (G84)',isempty(b) && size(m.mats,2) == 30,strjoin(b,'; '));
Bt = B; Bt.results.lam.Ex = 1.1*Bt.results.lam.Ex; b = openBoth(fig,d,Bt,'tampered results',false,{});
in = B.inputs; in.layers{1,3} = -1; fb = fullfile(d,'bad.mat'); saveModel(fb,setfield(B,'inputs',in)); setappdata(0,'cltGuiTestFile',fb); %#ok<SFLD>
mi = tg('v3MenuOpen'); mi.MenuSelectedFcn(mi,[]); drawnow; okB = startsWith(st.Text,'Model loaded, but its inputs cannot be analysed');
rows(end+1,:) = check('GV98 (G20b) saved results that differ are reported as not reproduced (old GUI''s text); a file that cannot be analysed is reported, not called reproduced (G20b)', ...
    isempty(b) && okB,strjoin([b {st.Text}],'; '));
mi = findall(fig,'Tag','v3Ex1'); mi.MenuSelectedFcn(mi,[]); fr = fullfile(d,'rt.mat'); bad = {};
P = @(varargin) struct(varargin{:}); m0 = getappdata(fig,'model');
cases = {@(m) m, @(m) modelExample(m,32), @(m) setfield(setfield(m,'env',setStudy(m.env,P('on',true,'T',70,'Mc',0.4,'dTz',20))),'matHyg',table(m.mats(:,1),0.1*(1:size(m.mats,1))',zeros(size(m.mats,1),1),zeros(size(m.mats,1),1),'VariableNames',{'name','k3','D3','Mm'})), ...
    @(m) setfield(setfield(m,'fail',setfield(m.fail,'crit',6)),'nlShear',true), @(m) setfield(setfield(m,'study',setStudy(m.study,P('kind','Monte Carlo','mcN',321,'target','1 2','data',{{'1 2 3'}},'modcv',true))),'lo',setStudy(m.lo,P('plies','24','obj','stiffness'))), ...
    @(m) setfield(m,'plate',setStudy(m.plate,P('tri',[1 12 0],'pointLoads',{{150,100,0,0,50,0,0}})))}; %#ok<SFLD>
nm = {'default','sandwich example','hot with k3 gradient','mechanism + nonlinear shear','study and optimisation settings','free outline with a point load'};
for k = 1:numel(cases)
    m = cases{k}(m0); setappdata(fig,'model',m); push1(tg('v3Step1')); setLayers(fig,m.layers); m1 = getappdata(fig,'model');
    setappdata(0,'cltGuiTestFile',fr); if isfile(fr), delete(fr); end
    mi = tg('v3MenuSave'); mi.MenuSelectedFcn(mi,[]); drawnow; mi = tg('v3MenuOpen'); mi.MenuSelectedFcn(mi,[]); drawnow; m2 = getappdata(fig,'model');
    if ~isfile(fr) || ~isequaln(rmfield(m1,'res'),rmfield(m2,'res')), bad{end+1} = nm{k}; end %#ok<AGROW>
end
rows(end+1,:) = check('GV99 round trip: Save then Open gives the same inputs (default, sandwich, hot with k3 gradient, mechanism with nonlinear shear, study / optimisation settings, free outline with a point load; G47, G64, G67, G70, G73)', ...
    isempty(bad),strjoin(bad,', '));
B = saveBase(fig,d,'GV100 sandwich'); ho = B.meta.hash; fb = fullfile(d,'base.mat');   % the old GUI's own file (sandwich example, golden)
setappdata(0,'cltGuiTestFile',fb); mi = tg('v3MenuOpen'); mi.MenuSelectedFcn(mi,[]); drawnow;
setappdata(0,'cltGuiTestFile',fr); mi = tg('v3MenuSave'); mi.MenuSelectedFcn(mi,[]); drawnow; hv = loadModel(fr).meta.hash;
fo = fullfile(d,'o3.mat'); copyfile(fr,fo); setappdata(0,'cltGuiTestFile',fo); mi = tg('v3MenuOpen'); mi.MenuSelectedFcn(mi,[]); drawnow; lo = st.Text;
rows(end+1,:) = check('GV100 the same inputs saved by v3 and by the old GUI carry the same input hash; a v3 file opens again and reproduces its results',strcmp(hv,ho) && startsWith(lo,'Model loaded. Results reproduce'), ...
    sprintf('v3 %s, old %s',hv(1:12),ho(1:12)));
m = getappdata(fig,'model'); i1 = modelExportOld(m); i2 = modelExportOld(m); m2 = modelImportOld(m,i1);
rows(end+1,:) = check('GV101 modelExportOld is pure and modelImportOld is its inverse (the model without results)',isequaln(i1,i2) && isequaln(rmfield(m2,'res'),rmfield(m,'res')),'model struct');
fn = fullfile(d,'nosave.mat'); setappdata(0,'cltGuiTestFile',fn); tL = tg('v3Layers'); d0 = tL.Data; editCell(tL,1,3,-1); mi = tg('v3MenuSave'); mi.MenuSelectedFcn(mi,[]); drawnow;
okS = ~isfile(fn) && startsWith(st.Text,'Warning:'); editCell(tL,1,3,d0{1,3});
rows(end+1,:) = check('GV102 a model is not saved while the inputs have an error (G20)',okS,st.Text);
setappdata(0,'cltGuiTestFile',fr); mi = tg('v3MenuSave'); mi.MenuSelectedFcn(mi,[]); drawnow; okH = startsWith(st.Text,'Model saved: rt.mat  (input hash');
rows(end+1,:) = check('GV103 Save model reports the file and the input hash on the status line, as the old GUI',okH,st.Text);
end

function rows = menuChecks()
% GV104-GV108: File > Export report / Export materials / Batch run, View > Maximise window, Help > Plate guide (plan W2b S7b); batch
% rows against the old GUI's; ports of G22, G59, G60, G69, G89 (window parts) and the materials export of the old GUI
rows = cell(0,3); [d,cS] = guiStubs(); %#ok<ASGLU>
[fig,c2] = newV3(); tg = @(t) findall(fig,'Tag',t); st = tg('v3Status'); %#ok<ASGLU>
mn = {'v3MenuReport','v3MenuExportMats','v3MenuBatch','v3MenuMax','v3MenuGuide'};
if any(cellfun(@(t) isempty(tg(t)),mn)), rows(end+1,:) = check('GV104 File > Export report',false,'menu items missing'); return; end
menu = @(t) tg(t).MenuSelectedFcn(tg(t),[]);
fm = fullfile(d,'m.mat'); setappdata(0,'cltGuiTestFile',fm); menu('v3MenuSave'); drawnow; h = loadModel(fm).meta.hash;
fD = fullfile(d,'r.docx'); setappdata(0,'cltGuiTestFile',fD); menu('v3MenuReport'); drawnow; tD = ''; zD = {};
if isfile(fD), tD = char(extractFileText(fD)); zD = unzip(fD,fullfile(d,'xd')); end
okW = contains(tD,h) && contains(tD,'LAMINATE RECOGNITION') && any(contains(zD,[filesep 'media' filesep])) && startsWith(st.Text,'Report saved');
fP = fullfile(d,'r.pdf'); setappdata(0,'cltGuiTestFile',fP); menu('v3MenuReport'); drawnow; tP = ''; if isfile(fP), tP = char(extractFileText(fP)); end
rows(end+1,:) = check('GV104 Export report writes a Word file with the input hash of the saved model, the report text and the plots, and a PDF with the hash (G59, G60)', ...
    okW && contains(tP,h) && startsWith(st.Text,'Report saved'),sprintf('Word %d, PDF %d',okW,contains(tP,h)));
setappdata(0,'cltGuiTestFile',fullfile(d,'no_such_folder','r.txt')); menu('v3MenuReport'); drawnow; ok1 = startsWith(st.Text,'Warning: report not saved');
tL = tg('v3Layers'); d0 = tL.Data; editCell(tL,1,3,-1); setappdata(0,'cltGuiTestFile',fullfile(d,'r2.txt')); menu('v3MenuReport'); drawnow;
ok2 = startsWith(st.Text,'Warning: report not saved, the inputs have an error') && ~isfile(fullfile(d,'r2.txt')); editCell(tL,1,3,d0{1,3});
rows(end+1,:) = check('GV105 a report that cannot be written is reported (G22); no report while the inputs have an error',ok1 && ok2,sprintf('unwritable %d, stale %d',ok1,ok2));
fX = fullfile(d,'mats.csv'); setappdata(0,'cltGuiTestFile',fX); menu('v3MenuExportMats'); drawnow; m = getappdata(fig,'model'); okX = false;
if isfile(fX), rX = importMaterialCSV(fX); okX = size(rX,1) == size(m.mats,1) && isequal(rX(:,1),m.mats(:,1)); end
rows(end+1,:) = check('GV106 Export materials (CSV) writes every project material, read back by the importer with the same names',okX && startsWith(st.Text,'Materials saved to'),st.Text);
bad = {}; m0 = getappdata(fig,'model');
for k = [1 32]
    fk = fullfile(d,sprintf('b%d.mat',k)); setappdata(0,'cltGuiTestFile',fk);
    o = gold(sprintf('GV107 batch example %d',k),@() v3Batch(fig,k,fk)); saveModel(fk,o.file); to = o.row;
    menu('v3MenuBatch'); drawnow; tn = tg('v3SdTab').Data;
    if ~isequaln(to,tn), bad{end+1} = sprintf('example %d: row old [%s] new [%s]',k,strjoin(cellfun(@num2str,to,'UniformOutput',false),' '),strjoin(cellfun(@num2str,tn,'UniformOutput',false),' ')); end %#ok<AGROW>
end
B = loadModel(fk); B.inputs.layers{1,3} = -1; fb = fullfile(d,'bad.mat'); saveModel(fb,B); setappdata(0,'cltGuiTestFile',fb); menu('v3MenuBatch'); drawnow; tn = tg('v3SdTab').Data;
okB = size(tn,1) == 1 && startsWith(tn{1,end},'failed: ') && isnan(tn{1,3}); m1 = getappdata(fig,'model');
rows(end+1,:) = check('GV107 (G69) Batch run: the row of a model file (hash, stiffness, largest failure index) equals the old GUI''s (example 1 and sandwich); a file that cannot be analysed gives a failed row; the window''s model is unchanged; the table is on Results > Studies (G69)', ...
    isempty(bad) && okB && isequaln(rmfield(m0,'res'),rmfield(m1,'res')) && get(tg('v3ResPages'),'Value') == 13 && startsWith(st.Text,'Batch run: 1 model files'),strjoin([bad {st.Text}],'; '));
p0 = fig.Position; menu('v3MenuMax'); drawnow; okM = strcmp(fig.WindowState,'maximized') || ~isequal(fig.Position,p0); fig.WindowState = 'normal';
old = findall(0,'Type','figure'); menu('v3MenuGuide'); drawnow; gd = setdiff(findall(0,'Type','figure','Name','Plate & constraints - guide'),old);
tgd = strjoin(cellstr(findall(gd,'Type','uitextarea').Value),newline); go = gold('GV108 plate guide',@() tgd);   % the old GUI's guide text
okG = isscalar(gd) && strcmp(tgd,go); delete(gd);
rows(end+1,:) = check('GV108 View > Maximise window maximises; Help > Plate guide opens the plate guide text in a window of its own (G89)',okM && okG,sprintf('maximise %d, guide %d',okM,okG));
end

function o = v3Batch(fig,k,fk)
% record mode: example k saved by v3 to fk and that file batch-run (the window's model is restored): the model file and the batch row
m0 = getappdata(fig,'model'); mi = findall(fig,'Tag',sprintf('v3Ex%d',k)); mi.MenuSelectedFcn(mi,[]); drawnow;
mi = findall(fig,'Tag','v3MenuSave'); mi.MenuSelectedFcn(mi,[]); drawnow; o.file = loadModel(fk);
mi = findall(fig,'Tag','v3MenuBatch'); mi.MenuSelectedFcn(mi,[]); drawnow; o.row = findall(fig,'Tag','v3SdTab').Data;
setappdata(fig,'model',m0); setLayers(fig,m0.layers);
end

function bad = openBoth(fig,d,B,name,plate,bad)
% one old model file B opened by File > Open model: status line, laminate report and info line, and with plate = true the plate
% text after Solve, compared with the golden values of the old GUI
fm = fullfile(d,'open.mat'); saveModel(fm,B); setappdata(0,'cltGuiTestFile',fm);
mi = findall(fig,'Tag','v3MenuOpen'); mi.MenuSelectedFcn(mi,[]); drawnow; sn = findall(fig,'Tag','v3Status').Text; v = v3Texts(fig); v.status = sn;
if plate, push1(findall(fig,'Tag','v3PlSolve')); v.plate = maskTime(strjoin(cellstr(findall(fig,'Tag','v3PlReport').Value),newline)); end
o = gold(['open ' name],@() v);
if ~strcmp(o.status,sn), bad{end+1} = sprintf('%s: status old [%s] new [%s]',name,o.status,sn); return; end
bad = cmpText(fig,o,name,bad);
if plate && ~strcmp(o.plate,v.plate), bad{end+1} = [name ': plate text']; end
end

function s = maskTime(s)
s = regexprep(s,'\d+\.\d+ s\>','# s');
end

function bad = runBoth(fig,c,name,bad,part)
% one study ('study') or layup optimisation ('lo') scenario: settings c into m.(part), Run; status line, table and column names
% compared with the golden values of the old GUI
s = {'study ','v3SdRun','v3SdTab','Study failed'}; if strcmp(part,'lo'), s = {'layup optimisation ','v3OpRun','v3OpTab','Layup optimisation failed'}; end
m = getappdata(fig,'model'); m.(part) = setStudy(m.(part),c); setappdata(fig,'model',m); push1(findall(fig,'Tag',s{2}));
sn = findall(fig,'Tag','v3Status').Text; tN = findall(fig,'Tag',s{3});
o = gold([s{1} name],@() struct('status',sn,'data',{tN.Data},'cols',{reshape(cellstr(tN.ColumnName),1,[])}));
bad = cmpRun(o,sn,tN,name,s{4},bad);
end

function rv = studyDefaultRv()
% the old GUI's start-up random-input table
rv = {'Material property','1 Xt','weibull',8; 'Material property','1 Yt','weibull',10; 'Load component','1','lognormal',10};
end

function s = setStudy(s,c)
% study settings s with the fields of c
for f = fieldnames(c)', s.(f{1}) = c.(f{1}); end
end

function bad = cmpRun(o,sn,tN,name,failLead,bad)
if ~strcmp(o.status,sn), bad{end+1} = sprintf('%s: status old [%s] new [%s]',name,o.status,sn); return; end
if startsWith(o.status,failLead), return; end           % a refusal: the old GUI keeps an older table, v3 drops a stale one
if ~isequaln(o.data,tN.Data), bad{end+1} = sprintf('%s: table differs (%d x %d old, %d x %d new)',name,size(o.data),size(tN.Data)); end
cN = cellstr(tN.ColumnName); if ~isequal(o.cols(:),cN(:)), bad{end+1} = sprintf('%s: column names differ',name); end
end

function b = probeBoth(fig,f,xy,mesh)
% probe field f at xy by a click on the v3 field map: {golden status of the old GUI, new status}
setEd(findall(fig,'Tag','v3PlField'),f); set(findall(fig,'Tag','v3PlMapClick'),'Value','probe'); clickAt(findall(fig,'Tag','v3PlFieldMap'),xy(1),xy(2));
s = findall(fig,'Tag','v3Status').Text; b = {gold(sprintf('probe %s field %d at %g %g',mesh,f,xy),@() s), s};
end

function clickAt(ax,x,y)
% a scripted click on axes ax (a struct event with IntersectionPoint, as the old runGuiTest)
ax.ButtonDownFcn(ax,struct('IntersectionPoint',[x y 0])); drawnow;
end

function in = setPl(in,f,v)
in.plate.(f) = v;
end

function bad = plateSame(fig,~,B,name,edit,nl,newTag,bad)
% one scenario: old model file B -> edit -> v3 (nl = large-deflection settings, not in old model files), its button newTag; plate text
% and status compared with the golden values of the old GUI
M = B; M.inputs = edit(M.inputs);                                   % every scenario starts from the base model B
m = modelImportOld(getappdata(fig,'model'),M.inputs); m.plate.nlin = nl; setappdata(fig,'model',m);
push1(findall(fig,'Tag','v3Step1')); tL = findall(fig,'Tag','v3Layers'); setLayers(fig,tL.Data);      % re-analyse the laminate with the new model
push1(findall(fig,'Tag',newTag));
b = maskTime(strjoin(cellstr(findall(fig,'Tag','v3PlReport').Value),newline)); sn = maskTime(findall(fig,'Tag','v3Status').Text);
o = gold(['plate ' name],@() struct('text',b,'status',sn)); a = o.text; refused = startsWith(o.status,'Warning:');
if ~strcmp(a,b) && ~refused     % a refusal changes no report: compare the status only
    la = splitlines(a); lb2 = splitlines(b); n = min(numel(la),numel(lb2)); j = find(~strcmp(la(1:n),lb2(1:n)),1); if isempty(j), j = n + 1; la{end+1} = '(end)'; lb2{end+1} = '(end)'; end
    bad{end+1} = sprintf('%s: line %d old [%s] new [%s]',name,j,la{j},lb2{j});
end
if refused ~= any(strcmp(name,{'option 7 transient','imperfection without compression','buckling without in-plane loads','imperfection with transient'}))   % a scenario must solve, a refusal scenario must be refused
    bad{end+1} = sprintf('%s: unexpected outcome [%s]',name,sn);
end
if isempty(o.status) || ~strcmp(o.status,sn), bad{end+1} = sprintf('%s: status old [%s] new [%s]',name,o.status,sn); end
end


function rows = failIdentityChecks()
% GV23, GV24, GV26, GV27: Analysis > Laminate options (plan W2b S3); report text against the old GUI's Failure settings tab
rows = cell(0,3); [fig,c2] = newV3(); %#ok<ASGLU>
tg = @(t) findall(fig,'Tag',t); bad = {};
lb = findall(tg('v3Page3'),'Type','uilabel'); okP = ~isempty(tg('v3Crit')) && ~any(contains(string({lb.Text}),'slice S3'));
if isempty(tg('v3Crit')), rows(end+1,:) = check('GV23 (G125) page 3 shows the laminate options',false,'no control v3Crit'); return; end
for c = 1:7, setEd(tg('v3Crit'),c); bad = sameText(fig,sprintf('criterion %d',c),bad); end
rows(end+1,:) = check('GV23 (G125) page 3 shows the laminate options (no S3 note); each of the 7 criteria gives the old GUI''s report text',okP && isempty(bad),strjoin(bad,'; '));
blk = tg('v3MechAdvBlock'); g = blk.Parent; r = blk.Layout.Row;
f0 = isequal(g.RowHeight{r},0); push1(tg('v3MechAdvanced')); f1 = isequal(g.RowHeight{r},'fit'); push1(tg('v3MechAdvanced')); fz = isequal(g.RowHeight{r},0);
inBlk = all(cellfun(@(t) isInside(tg(t),blk),{'v3MechOn1','v3MechCrit7','v3MechPhi0','v3MechEta'}));
setEd(tg('v3Crit'),6); setBox(tg('v3MechOn2'),false); setEd(tg('v3MechCrit1'),3); setEd(tg('v3MechPhi0'),3); m = getappdata(fig,'model');
b2 = sameText(fig,'mechanism scenario',{});
ok = f0 && f1 && fz && inBlk && isempty(b2) && ~m.fail.mech.on(2) && m.fail.mech.crit(1) == 3 && m.fail.mech.phi0 == 3;
rows(end+1,:) = check('GV24 mechanisms block folded at start, unfolds; a mechanism scenario writes m.fail and gives the old GUI''s report text',ok, ...
    sprintf('fold %d %d %d, inside %d; %s',f0,f1,fz,inBlk,strjoin(b2,'; ')));
setEd(tg('v3Crit'),4);
setBox(tg('v3InSitu'),true); b3 = sameText(fig,'in-situ',{});
ok = isempty(b3) && contains(reportText(fig),'In-situ strengths (Camanho') && getappdata(fig,'model').env.insitu;
setBox(tg('v3InSitu'),false);
rows(end+1,:) = check('GV26 (G126) in-situ strengths on: m.env.insitu set, the report equals the old GUI''s (in-situ block)',ok,strjoin(b3,'; '));
m = getappdata(fig,'model'); push1(tg('v3MatOpen')); lib = findall(0,'Tag','v3Library'); lt = @(t) findall(lib,'Tag',t);
push1(lt('libScopeProject')); pickList(lt('libList'),m.mats{1,1}); setEd(lt('libF_K12'),100); setEd(lt('libF_n12'),5); setBox(tg('v3NlShear'),true);
b4 = sameText(fig,'nonlinear shear',{});
rows(end+1,:) = check('GV27 (G48, G82) nonlinear shear with K, n of a material: m.nlShear set, the report equals the old GUI''s (+-45 block)', ...
    isempty(b4) && contains(reportText(fig),'+-45 SHEAR TEST') && getappdata(fig,'model').nlShear,strjoin(b4,'; '));
end


function rows = failUiChecks()
% GV25 (refusals on the status line) and GV28 (Fit shear law in the library window, inputdlg stubbed)
rows = cell(0,3); d = tempname; mkdir(d); w = warning('off','MATLAB:dispatcher:nameConflict'); addpath(d); warning(w);
fid = fopen(fullfile(d,'inputdlg.m'),'w'); fprintf(fid,'function a = inputdlg(varargin)\na = getappdata(0,''cltGuiTestInput''); if isempty(a), a = {''''}; end\nend\n'); fclose(fid);
cS = onCleanup(@() cellfun(@(c) c(),{@() rmpath(d),@() rmdir(d,'s'),@() rmappdata0('cltGuiTestInput')})); rehash path; %#ok<NASGU>
before = findall(0,'Type','figure'); CLT_Laminate_Analyzer(); drawnow; fig = setdiff(findall(0,'Type','figure'),before);
c2 = onCleanup(@() delete([fig(:); findall(0,'Tag','v3Library')])); tg = @(t) findall(fig,'Tag',t); st = tg('v3Status'); %#ok<NASGU>
if isempty(tg('v3F12')), rows(end+1,:) = check('GV25 refusals of the laminate options',false,'no control v3F12'); return; end
red = @() isequal(st.FontColor,[0.75 0 0]) && getappdata(fig,'stale');
setEd(tg('v3F12'),1.2); a = red() && contains(st.Text,'F12'); setEd(tg('v3F12'),-0.5); a = a && startsWith(st.Text,'Analysis OK');
setEd(tg('v3MechVf'),1.5); b = red() && contains(st.Text,'Vf'); setEd(tg('v3MechVf'),0.6); b = b && startsWith(st.Text,'Analysis OK');
rows(end+1,:) = check('GV25 F12* = 1.2 and Vf = 1.5 are refused on the status line in red, results stale, no error escapes; valid values recover',a && b,st.Text);
push1(tg('v3MatOpen')); lib = findall(0,'Tag','v3Library'); lt = @(t) findall(lib,'Tag',t); m = getappdata(fig,'model');
push1(lt('libScopeProject')); pickList(lt('libList'),m.mats{1,1}); sch = materialSchema(); j = @(p) find(strcmp({sch.prop},p)) + 1;
G = m.mats{1,j('G12')}*1e3; tF = (10:10:100)'; gF = tF/G + (tF/120).^6;
setappdata(0,'cltGuiTestInput',{'-',sprintf('%.12g %.12g\n',[gF tF]')}); ok = false;
if ~isempty(lt('libFitShear')), push1(lt('libFitShear')); m = getappdata(fig,'model'); ok = abs(m.mats{1,j('K12')}/120 - 1) < 1e-4 && abs(m.mats{1,j('n12')}/6 - 1) < 1e-4 && contains(st.Text,'Shear law of'); end
delete(findall(0,'Tag','shearFitFig'));
rows(end+1,:) = check('GV28 (G83) Fit shear law in the library window: a pasted curve (gamma, tau) gives K, n of the selected material in the model',ok,st.Text);
end

function rows = freeEdgeChecks()
% GV29-GV31: Results > Laminate > Free edge with the edge delamination onset (roadmap X55)
rows = cell(0,3); [fig,c2] = newV3(); %#ok<ASGLU>
tg = @(t) findall(fig,'Tag',t);
push1(tg('v3Step4')); lst = tg('v3ResPages');
if ~any(lst.ItemsData == 7), rows(end+1,:) = check('GV29 (G55) Free edge page',false,'no seventh results page'); return; end
pickList(lst,7); m = getappdata(fig,'model'); r = m.res; ax = tg('v3FeAx'); tx = tg('v3FeTxt');
b = cellstr(tx.Value); a = splitlines(gold('GV29 free edge',@() strjoin(b,newline)));
ok = numel(findall(ax,'Type','line')) >= 3 && numel(b) > numel(a) && isequal(b(1:numel(a)),a(:));
rows(end+1,:) = check('GV29 (G55) Free edge page: three stress curves; the text starts with the old GUI''s free-edge lines (same interface and strip width)',ok,sprintf('%d old lines, %d new',numel(a),numel(b)));
o = struct('b',m.fe.b*r.R.h); F = freeEdge(r.M,r.L,r.R.loads(1),r.H,o); Ft = []; if r.H.on, Ft = freeEdge(r.M,r.L,0,r.H,o); end
O = freeEdgeDelam(r.M,r.L,F,Ft); u = tx.UserData;
ok = isstruct(u) && isequal(u.ifc,O.ifc) && abs(u.epsC/O.epsC - 1) < 1e-12 && tg('v3FeIf').Value == O.ifc(1) && contains(strjoin(b,' '),'EDGE DELAMINATION ONSET') ...
    && contains(reportText(fig),'EDGE DELAMINATION ONSET');
rows(end+1,:) = check('GV30 onset block equals freeEdgeDelam called directly (rel 1e-12); default interface = the chosen one; the report page carries the block',ok,sprintf('chosen %s',mat2str(O.ifc)));
setEd(tg('v3FeB'),14); m = getappdata(fig,'model');
ok = m.fe.b == 14 && contains(tg('v3FeTxt').Value{1},sprintf('half width %.3g mm',14*r.R.h));
rows(end+1,:) = check('GV31 strip width writes m.fe.b and, with the page open, the free-edge results are recomputed',ok,tg('v3FeTxt').Value{1});
end

function rows = loadsChecks(fig)
% GV22, GV15-GV18: step 2 loads & environment (plan W2b S2)
rows = cell(0,3); tg = @(t) findall(fig,'Tag',t); m = getappdata(fig,'model'); st = tg('v3Status');
push1(tg('v3Step1')); push1(tg('v3Next')); lb = findall(tg('v3Page2'),'Type','uilabel');
ok = getappdata(fig,'step') == 2 && ~isempty(tg('v3Load1')) && ~any(contains(string({lb.Text}),'Built in slice S2'));
rows(end+1,:) = check('GV22 Next from step 1 lands on step 2 with its controls (no placeholder note)',ok,'step 2');
if isempty(tg('v3Load1')), return; end
v = arrayfun(@(k) tg(sprintf('v3Load%d',k)).Value,1:6); r0 = reportText(fig);
setEd(tg('v3Load1'),v(1) + 50); m1 = getappdata(fig,'model'); r1 = reportText(fig); setEd(tg('v3Load1'),v(1));
rows(end+1,:) = check('GV15 step 2 shows the six loads of the model; editing Nx writes m.loads and re-analyses',isequal(v(:),m.loads(:)) && m1.loads(1) == v(1) + 50 && ~strcmp(r0,r1),st.Text);
setBox(tg('v3EnvOn'),true); setEd(tg('v3EnvT'),80); setEd(tg('v3EnvM'),1); m2 = getappdata(fig,'model');
ok = m2.env.on && m2.env.T == 80 && m2.env.Mc == 1 && startsWith(st.Text,'Analysis OK') && contains(reportText(fig),'service T = 80.0 C');
rows(end+1,:) = check('GV16 environment on, T and moisture write m.env and re-analyse; the report shows the environment',ok,st.Text);
ok18 = startsWith(tg('v3EnvInfo').Text,'dT = ');
setEd(tg('v3EnvT'),m.env.T); setEd(tg('v3EnvM'),m.env.Mc); setBox(tg('v3EnvOn'),m.env.on);
ok18 = ok18 && startsWith(tg('v3EnvInfo').Text,'Environment OFF');
blk = tg('v3EnvAdvBlock'); g = blk.Parent; r = blk.Layout.Row;
f0 = isequal(g.RowHeight{r},0); push1(tg('v3EnvAdvanced')); f1 = isequal(g.RowHeight{r},'fit'); push1(tg('v3EnvAdvanced')); f2 = isequal(g.RowHeight{r},0);
inBlk = all(cellfun(@(t) isInside(tg(t),blk),{'v3EnvDTz','v3EnvMoist','v3EnvRH','v3EnvDays','v3EnvFaces','v3EnvDeg'}));
rows(end+1,:) = check('GV17 the advanced block is folded at start, the link unfolds and folds it, and it holds the six advanced controls',f0 && f1 && f2 && inBlk,'folding');
rows(end+1,:) = check('GV18 the environment info line follows the inputs (dT and moisture when on, OFF text when off)',ok18,tg('v3EnvInfo').Text);
end

function rows = hygChecks(fig,lib)
% GV19-GV20: per-material k3 / D3 / Mm in the material form (m.matHyg)
rows = cell(0,3); lt = @(t) findall(lib,'Tag',t); tg = @(t) findall(fig,'Tag',t); st = tg('v3Status'); lst = lt('libList');
m = getappdata(fig,'model'); a = m.mats{1,1}; b = m.mats{2,1};
setBox(tg('v3EnvOn'),true); setEd(tg('v3EnvDTz'),40);
push1(lt('libScopeProject')); pickList(lst,a); setEd(lt('libH_k3'),0.7);
okP = contains(st.Text,'k3') && contains(st.Text,b) && isequal(st.FontColor,[0.75 0 0]) && getappdata(fig,'stale');
for k = 2:size(m.mats,1), pickList(lst,m.mats{k,1}); setEd(lt('libH_k3'),0.4); end; m1 = getappdata(fig,'model');   % every project material (GV9 imported one more)
okF = startsWith(st.Text,'Analysis OK') && isequal(sort(m1.matHyg.k3(ismember(m1.matHyg.name,{a,b})))',[0.4 0.7]);
rows(end+1,:) = check('GV19 k3 in the material form writes m.matHyg; k3 for only some materials (with a gradient) is refused in red, naming the missing one',okP && okF,st.Text);
pickList(lst,b); set(lt('libName'),'Value','Glass renamed'); lt('libName').ValueChangedFcn(lt('libName'),[]); drawnow; m2 = getappdata(fig,'model');
okR = any(strcmp(m2.matHyg.name,'Glass renamed')) && ~any(strcmp(m2.matHyg.name,b));
set(lt('libName'),'Value',b); lt('libName').ValueChangedFcn(lt('libName'),[]); drawnow; mb = getappdata(fig,'model'); okR = okR && any(strcmp(mb.matHyg.name,b));
push1(lt('libNew')); m3 = getappdata(fig,'model'); nw = m3.mats{end,1}; okN = contains(st.Text,nw);
pickList(lst,nw); push1(lt('libRemove')); m4 = getappdata(fig,'model');
okD = ~any(strcmp(m4.matHyg.name,nw)) && startsWith(st.Text,'Analysis OK');
rows(end+1,:) = check('GV20 rename and remove of a material keep m.matHyg in step (a new material without k3 is refused until removed)',okR && okN && okD,sprintf('rename %d, new refused %d, removed %d: %s',okR,okN,okD,st.Text));
setEd(tg('v3EnvDTz'),0); m = getappdata(fig,'model'); for k = 1:size(m.mats,1), pickList(lst,m.mats{k,1}); setEd(lt('libH_k3'),0); end; setBox(tg('v3EnvOn'),false);
end

function row = envIdentityCheck()
% GV21: report text and info line of three environment scenarios against the golden texts of the old GUI (its comma lists, here
% the material form values)
[fig,c2] = newV3(); tg = @(t) findall(fig,'Tag',t); bad = {}; %#ok<ASGLU>
setBox(tg('v3EnvOn'),true); setBox(tg('v3EnvDeg'),true); setEd(tg('v3EnvT'),80); setEd(tg('v3EnvM'),1);
bad = sameText(fig,'(a) hot/wet',bad);
push1(tg('v3MatOpen')); lib = findall(0,'Tag','v3Library'); lt = @(t) findall(lib,'Tag',t); lst = lt('libList'); m = getappdata(fig,'model');
push1(lt('libScopeProject')); kv = [0.7 0.4]; dv = [1e-6 1e-6]; mv = [1.2 1.5];
for k = 1:2, pickList(lst,m.mats{k,1}); setEd(lt('libH_k3'),kv(k)); end
setEd(tg('v3EnvDTz'),40);
bad = sameText(fig,'(b) gradient',bad);
for k = 1:2, pickList(lst,m.mats{k,1}); setEd(lt('libH_D3'),dv(k)); setEd(lt('libH_Mm'),mv(k)); end
setEd(tg('v3EnvMoist'),'diffusion'); setEd(tg('v3EnvDays'),30);
bad = sameText(fig,'(c) diffusion',bad);
row = check('GV21 (G50, G52) text identity of the environment scenarios (hot/wet, gradient with k3, diffusion with D3 / Mm): report and info line equal the old GUI''s', ...
    isempty(bad),strjoin(bad,'; '));
end

function bad = sameText(fig,name,bad)
% report text and environment info line of the new GUI against the old GUI's (golden)
bad = cmpText(fig,gold(['text ' name],@() v3Texts(fig)),name,bad);
end

function o = v3Texts(fig)
% the laminate report and environment info line (field order as in the golden files)
o.report = reportText(fig); o.info = findall(fig,'Tag','v3EnvInfo').Text;
end

function bad = cmpText(fig,o,name,bad)
a = o.report; b = reportText(fig);
if ~strcmp(a,b), la = splitlines(a); lb = splitlines(b); j = find(~strcmp(la(1:min(end,numel(lb))),lb(1:min(end,numel(la)))),1); if isempty(j), j = min(numel(la),numel(lb)) + 1; la{end+1} = ''; lb{end+1} = ''; end; bad{end+1} = sprintf('%s report line %d: old [%s] new [%s]',name,j,la{j},lb{j}); end
if isempty(o.info) || ~strcmp(o.info,findall(fig,'Tag','v3EnvInfo').Text), bad{end+1} = [name ' info line']; end
end


function s = reportText(fig)
s = strjoin(cellstr(findall(fig,'Tag','v3Report').Value),newline);
end

function tf = isInside(h,anc)
tf = false;
while ~isempty(h) && ~isa(h,'matlab.ui.Figure'), if h == anc, tf = true; return; end, h = h.Parent; end
end

function setBox(cb,value)
cb.Value = value; cb.ValueChangedFcn(cb,[]); drawnow;
end

function rows = libraryChecks(fig,lib)
% GV6-GV9 and GV11: the material library window
rows = cell(0,3); lt = @(t) findall(lib,'Tag',t); st = findall(fig,'Tag','v3Status'); lst = lt('libList');
m = getappdata(fig,'model'); sch = materialSchema();
push1(lt('libScopeLibrary')); nAll = numel(lst.Items); setEd(lt('libSearch'),'carbon'); nC = numel(lst.Items);
okS = nC > 0 && nC < nAll && all(contains(lower(string(lst.Items)),'carbon'));
setEd(lt('libSearch'),''); push1(lt('libScopeProject')); okP = isequal(sort(string(lst.Items)),sort(string(m.mats(:,1)')));
push1(lt('libScopeMine')); okY = iscell(lst.Items);
tabs = findall(lib,'Type','uitab'); okT = isequal({tabs.Title},{'Stiffness','Strength','Thermal & moisture','Failure parameters','Statistics'});
push1(lt('libScopeProject')); pickList(lst,m.mats{1,1}); jE = find(strcmp({sch.prop},'E1'));
okF = lt('libF_E1').Value == m.mats{1,jE + 1};
rows(end+1,:) = check('GV6 library window: search filters, the three scopes switch the list, five form tabs show the selected material',okS && okP && okY && okT && okF,'material library');

push1(lt('libScopeLibrary')); la = materialLibrary(); k = size(la,1); while any(strcmp(m.mats(:,1),la{k,2})), k = k - 1; end; nmNew = la{k,2};
pickList(lst,nmNew); push1(lt('libAdd')); m1 = getappdata(fig,'model'); cards = findall(findall(fig,'Tag','v3Cards'),'Type','uilabel');
okAdd = any(strcmp(m1.mats(:,1),nmNew)) && any(contains(string({cards.Text}),nmNew));
push1(lt('libScopeProject')); pickList(lst,m1.layers{1,1}); push1(lt('libRemove')); m2 = getappdata(fig,'model');
okRef = size(m2.mats,1) == size(m1.mats,1) && contains(st.Text,'used by');
pickList(lst,nmNew); push1(lt('libRemove')); m3 = getappdata(fig,'model');
rows(end+1,:) = check('GV7 Add to project adds a card; Remove refuses a material in use and removes an unused one',okAdd && okRef && ~any(strcmp(m3.mats(:,1),nmNew)),st.Text);

push1(lt('libNew')); m4 = getappdata(fig,'model'); nw = m4.mats(end,:); okN = isequal(nw(2:end),{sch.def});
setEd(lt('libF_E2'),12.5); m5 = getappdata(fig,'model'); jE2 = find(strcmp({sch.prop},'E2'));
okE = m5.mats{end,jE2 + 1} == 12.5 && startsWith(st.Text,'Analysis OK');
pickList(lst,nw{1}); push1(lt('libRemove'));
rows(end+1,:) = check('GV8 (G86) New gives the schema defaults; a form edit writes the model and re-analyses',okN && okE,'material form');

rows(end+1,:) = importCheck(fig,lib);

pickList(lst,m.layers{1,1}); nu0 = lt('libF_nu12').Value; err = '';
try setEd(lt('libF_nu12'),15); catch ME, err = ME.message; end
okG = isempty(err) && contains(st.Text,'not admissible') && isequal(st.FontColor,[0.75 0 0]) && getappdata(fig,'stale');
setEd(lt('libF_nu12'),nu0);
rows(end+1,:) = check('GV11 guard: an inadmissible material puts the message on the status line in red, no error escapes, results marked stale',okG && ~getappdata(fig,'stale'),[err ' | ' st.Text]);
end

function row = importCheck(fig,lib)
% GV9: CSV import through a stubbed file dialog, statistics tab, save to my library (a temporary user library file)
d = tempname; mkdir(d); w = warning('off','MATLAB:dispatcher:nameConflict'); addpath(d); warning(w);
fid = fopen(fullfile(d,'uigetfile.m'),'w'); fprintf(fid,'function [f,p] = uigetfile(varargin)\n[p,n,e] = fileparts(getappdata(0,''cltGuiTestFile'')); f = [n e]; p = [p filesep];\nend\n'); fclose(fid);
cl = onCleanup(@() cellfun(@(c) c(),{@() rmpath(d),@() rmdir(d,'s'),@() rmappdata0('cltGuiTestFile'),@() rmappdata0('cltUserLibrary')})); rehash path;
here = fileparts(fileparts(mfilename('fullpath'))); csv = fullfile(here,'docs','material_import_template.csv');
uf = fullfile(d,'mylib.csv'); setappdata(0,'cltGuiTestFile',csv); setappdata(0,'cltUserLibrary',uf);
m0 = getappdata(fig,'model'); lt = @(t) findall(lib,'Tag',t);
push1(lt('libImport')); m1 = getappdata(fig,'model'); nNew = size(m1.mats,1) - size(m0.mats,1);
okI = nNew > 0 && height(m1.matStats) > height(m0.matStats);
okS = false; okU = false;
if okI
    pickList(lt('libList'),m1.mats{end,1}); sT = lt('libStats'); okS = ~isempty(sT) && size(sT.Data,1) > 0;
    push1(lt('libSaveMine')); okU = isfile(uf);
end
row = check('GV9 (G76) Import CSV adds the material with its statistics (Statistics tab); Save to my library writes the user library file',okI && okS && okU,findall(fig,'Tag','v3Status').Text);
end

function row = identityCheck()
% GV12: report text of every example preset in a fresh window (the sequence of the recording, so the project materials grow the
% same way; the report lists every project material) against the golden texts of the old GUI
[fig,c2] = newV3(); %#ok<ASGLU>
nEx = numel(exampleLibrary()); bad = [];
for k = 1:nEx
    mi = findall(fig,'Tag',sprintf('v3Ex%d',k)); mi.MenuSelectedFcn(mi,[]); drawnow;
    b = strjoin(cellstr(findall(fig,'Tag','v3Report').Value),newline); a = gold(sprintf('GV12 example %02d',k),@() b);
    if ~strcmp(a,b), bad(end+1) = k; end %#ok<AGROW>
end
row = check(sprintf('GV12 (G1b, G1c) text identity: the laminate report of all %d example presets equals the old GUI''s',nEx),isempty(bad),sprintf('differ: %s',mat2str(bad)));
end

function v = gold(key,newFn)
% the golden value of a text identity (plan W2b S8): validation/golden/gui/<key>.txt (a text, or a struct of texts in sections) or
% <key>.mat (tables, model files), recorded from the old GUI in S8a; with appdata cltGuiRecord (runGuiTest(verbose,'record'))
% newFn() gives the current GUI's value, which is written instead (after an intended change of the texts)
f = fullfile(fileparts(mfilename('fullpath')),'golden','gui',regexprep(lower(key),'[^a-z0-9]+','_'));
if isappdata(0,'cltGuiRecord') && ~startsWith(key,'model file'), v = newFn(); goldWrite(f,v); return; end   % model files are inputs: never re-recorded
if isfile([f '.txt']), v = goldParse(f); return; end
if ~isfile([f '.mat']), error('runGuiTest:gold','no golden file for "%s" (record with runGuiTest(false,''record''))',key); end
S = load([f '.mat']); v = S.v;
end

function goldWrite(f,v)
if ~isfolder(fileparts(f)), mkdir(fileparts(f)); end
isTxt = ischar(v) || (isstruct(v) && isscalar(v) && all(structfun(@ischar,v)));
if ~isTxt, save([f '.mat'],'v'); return; end
if isstruct(v), n = fieldnames(v); v = strjoin([{'=== struct ==='}; cellfun(@(k) sprintf('=== %s ===\n%s',k,v.(k)),n,'UniformOutput',false)],newline); end
fid = fopen([f '.txt'],'w','n','UTF-8'); fprintf(fid,'%s',v); fclose(fid);
end

function v = goldParse(f)
% a golden text; '=== struct ===' files hold one section per field
fid = fopen([f '.txt'],'r','n','UTF-8'); t = fread(fid,[1 Inf],'*char'); fclose(fid); t = strrep(t,sprintf('\r\n'),newline);
h = ['=== struct ===' newline]; v = t; if ~startsWith(t,h), return; end
[tok,part] = regexp(t(numel(h) + 1:end),'^=== (\w+) ===\n','tokens','split','lineanchors'); v = struct();
for k = 1:numel(tok), s = part{k + 1}; if k < numel(tok), s = s(1:end - 1); end; v.(tok{k}{1}) = s; end
end

function results = finish(rows,verbose)
results = cell2table(rows,'VariableNames',{'Test','Pass','Detail'});
if verbose
    disp(results(:,1:2));
    fprintf('%d of %d v3 GUI checks passed.\n',nnz(results.Pass),height(results));
end
end

function rmappdata0(name)
if isappdata(0,name), rmappdata(0,name); end
end

function setLayers(fig,d)
tL = findall(fig,'Tag','v3Layers'); tL.Data = d; tL.CellEditCallback(tL,struct('Indices',[1 2],'PreviousData',d{1,2},'NewData',d{1,2})); drawnow;
end

function selRow(t,r)
t.CellSelectionCallback(t,struct('Indices',[r 1])); drawnow;
end

function pickList(lst,item)
lst.Value = item; lst.ValueChangedFcn(lst,[]); drawnow;
end

function push1(b)
b.ButtonPushedFcn(b,[]); drawnow;
end

function setEd(ed,value)
ed.Value = value; ed.ValueChangedFcn(ed,[]); drawnow;
end

function row = check(name,ok,detail)
row = {name,logical(ok),detail};
end

function B = saveBase(~,d,key,B0)
% a model file of the old GUI (golden test input, never re-recorded), written to d/base.mat, as the base of the next scenarios (each
% edits a copy of it); with B0 its plate part is B0's (a scenario's plate edits must not reach the next scenario)
fb = fullfile(d,'base.mat'); setappdata(0,'cltGuiTestFile',fb); B = gold(['model file ' key],[]); saveModel(fb,B);
if nargin > 3, for f = {'plate','constraints','pointLoads','distLoads','cutouts','trans'}, B.inputs.(f{1}) = B0.inputs.(f{1}); end, end
end
