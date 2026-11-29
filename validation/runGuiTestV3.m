function results = runGuiTestV3(verbose)
% RUNGUITESTV3  scripted test of the new workflow GUI (CLT_Laminate_Analyzer('v3'), plan W2b slice S1). Needs a display.
%   results = runGuiTestV3(verbose)  opens the v3 window (and the old GUI for the text identity), drives the controls by Tag,
%   closes only its own windows. Table: Test, Pass, Detail.
% Module: validation (public)
if nargin < 1, verbose = true; end
old = findall(0,'Type','figure'); CLT_Laminate_Analyzer('v3'); drawnow;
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
rows(end+1,:) = check('GV2 start-up analyses example 1: status OK, Ex and Gxy shown equal modelLaminate of the default model (rel 1e-12)',ok,tg('v3Status').Text);

tL = tg('v3Layers'); d0 = tL.Data; n0 = size(d0,1);
selRow(tL,2); push1(tg('v3LayAdd')); dA = tL.Data;
okA = size(dA,1) == n0 + 1 && isequal(dA(3,:),{d0{2,1},0,d0{2,3}});
selRow(tL,3); push1(tg('v3LayDelete')); okD = isequal(tL.Data,d0);
selRow(tL,1); push1(tg('v3LayDown')); dW = tL.Data; okW = isequal(dW([2 1],:),d0(1:2,:));
selRow(tL,2); push1(tg('v3LayUp')); okU = isequal(tL.Data,d0);
push1(tg('v3LayMirror')); okM = isequal(tL.Data,[d0; flipud(d0)]);
setLayers(fig,d0);
m = getappdata(fig,'model');
rows(end+1,:) = check('GV3 layup buttons Add / Delete / Up / Down / Mirror give the expected layer lists and write the model',okA && okD && okW && okU && okM && isequal(m.layers,d0),'layup table');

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

delete(fig); rows(end+1,:) = identityCheck();
results = finish(rows,verbose);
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
rows(end+1,:) = check('GV8 New gives the schema defaults; a form edit writes the model and re-analyses',okN && okE,'material form');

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
row = check('GV9 Import CSV adds the material with its statistics (Statistics tab); Save to my library writes the user library file',okI && okS && okU,findall(fig,'Tag','v3Status').Text);
end

function row = identityCheck()
% GV12: report text of every example preset, a fresh new GUI against a fresh old GUI (same start and sequence, so the project
% materials grow the same way; the report lists every project material)
before = findall(0,'Type','figure'); CLT_Laminate_Analyzer('v3'); drawnow; fig = setdiff(findall(0,'Type','figure'),before);
before = findall(0,'Type','figure'); CLT_Laminate_Analyzer(); drawnow; f2 = setdiff(findall(0,'Type','figure'),before);
c2 = onCleanup(@() delete([fig(:); f2(:)]));
dd = findall(f2,'Type','uidropdown'); ddEx = dd(arrayfun(@(x) any(strcmp(x.Items,'Load example...')),dd));
ta = findall(f2,'Type','uitextarea'); txOld = ta(strcmp(get(ta,'FontName'),'Courier New')); txOld = txOld(1);
nEx = numel(exampleLibrary()); bad = [];
for k = 1:nEx
    ddEx.Value = k; ddEx.ValueChangedFcn(ddEx,[]); drawnow;
    mi = findall(fig,'Tag',sprintf('v3Ex%d',k)); mi.MenuSelectedFcn(mi,[]); drawnow;
    a = strjoin(cellstr(txOld.Value),newline); b = strjoin(cellstr(findall(fig,'Tag','v3Report').Value),newline);
    if ~strcmp(a,b), bad(end+1) = k; end %#ok<AGROW>
end
row = check(sprintf('GV12 text identity: the laminate report of all %d example presets equals the old GUI''s',nEx),isempty(bad),sprintf('differ: %s',mat2str(bad)));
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
