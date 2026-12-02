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

rows = [rows; loadsChecks(fig)];
push1(tg('v3MatOpen')); lib = findall(0,'Tag','v3Library');
if isscalar(lib), rows = [rows; hygChecks(fig,lib)]; delete(lib); end
delete(fig); rows(end+1,:) = identityCheck();
rows(end+1,:) = envIdentityCheck();
rows = [rows; failIdentityChecks()];
rows = [rows; failUiChecks()];
rows = [rows; freeEdgeChecks()];
results = finish(rows,verbose);
end

function [fig,f2,c2] = bothGuis()
% a fresh v3 window and a fresh old GUI (same start), closed by the returned cleanup
before = findall(0,'Type','figure'); CLT_Laminate_Analyzer('v3'); drawnow; fig = setdiff(findall(0,'Type','figure'),before);
before = findall(0,'Type','figure'); CLT_Laminate_Analyzer(); drawnow; f2 = setdiff(findall(0,'Type','figure'),before);
c2 = onCleanup(@() delete([fig(:); f2(:); findall(0,'Tag','v3Library')]));
end

function rows = failIdentityChecks()
% GV23, GV24, GV26, GV27: Analysis > Laminate options (plan W2b S3); report text against the old GUI's Failure settings tab
rows = cell(0,3); [fig,f2,c2] = bothGuis(); %#ok<ASGLU>
tg = @(t) findall(fig,'Tag',t); to = @(t) findall(f2,'Tag',t); bad = {};
lb = findall(tg('v3Page3'),'Type','uilabel'); okP = ~isempty(tg('v3Crit')) && ~any(contains(string({lb.Text}),'slice S3'));
if isempty(tg('v3Crit')), rows(end+1,:) = check('GV23 page 3 shows the laminate options',false,'no control v3Crit'); return; end
dd = findall(f2,'Type','uidropdown'); lF = findall(f2,'Type','uilabel','Text','Tsai-Wu F12* ='); ddC = findall(lF.Parent,'Type','uidropdown');   % the Failure settings criterion
for c = 1:7, setEd(ddC,c); setEd(tg('v3Crit'),c); bad = sameText(fig,f2,sprintf('criterion %d',c),bad); end
rows(end+1,:) = check('GV23 page 3 shows the laminate options (no S3 note); each of the 7 criteria gives the old GUI''s report text',okP && isempty(bad),strjoin(bad,'; '));
blk = tg('v3MechAdvBlock'); g = blk.Parent; r = blk.Layout.Row;
f0 = isequal(g.RowHeight{r},0); push1(tg('v3MechAdvanced')); f1 = isequal(g.RowHeight{r},'fit'); push1(tg('v3MechAdvanced')); fz = isequal(g.RowHeight{r},0);
inBlk = all(cellfun(@(t) isInside(tg(t),blk),{'v3MechOn1','v3MechCrit7','v3MechPhi0','v3MechEta'}));
dK = dd(arrayfun(@(x) isequal(x.Items,{'Max stress','Max strain','Kinking (Budiansky-Fleck)'}),dd)); gM = dK.Parent;
cbO = findall(gM,'Type','uicheckbox'); [~,i] = sort(arrayfun(@(x) x.Layout.Row,cbO)); cbO = cbO(i);
ddO = findall(gM,'Type','uidropdown'); [~,i] = sort(arrayfun(@(x) x.Layout.Row,ddO)); ddO = ddO(i);
setEd(ddC,6); setEd(tg('v3Crit'),6); setBox(cbO(2),false); setBox(tg('v3MechOn2'),false); setEd(ddO(1),3); setEd(tg('v3MechCrit1'),3);
setEd(oldBelow(f2,'kink phi0'),3); setEd(tg('v3MechPhi0'),3); m = getappdata(fig,'model');
b2 = sameText(fig,f2,'mechanism scenario',{});
ok = f0 && f1 && fz && inBlk && isempty(b2) && ~m.fail.mech.on(2) && m.fail.mech.crit(1) == 3 && m.fail.mech.phi0 == 3;
rows(end+1,:) = check('GV24 mechanisms block folded at start, unfolds; a mechanism scenario writes m.fail and gives the old GUI''s report text',ok, ...
    sprintf('fold %d %d %d, inside %d; %s',f0,f1,fz,inBlk,strjoin(b2,'; ')));
setEd(ddC,4); setEd(tg('v3Crit'),4);
setBox(to('inSitu'),true); setBox(tg('v3InSitu'),true); b3 = sameText(fig,f2,'in-situ',{});
ok = isempty(b3) && contains(reportText(fig),'In-situ strengths (Camanho') && getappdata(fig,'model').env.insitu;
setBox(to('inSitu'),false); setBox(tg('v3InSitu'),false);
rows(end+1,:) = check('GV26 in-situ strengths on: m.env.insitu set, the report equals the old GUI''s (in-situ block)',ok,strjoin(b3,'; '));
tb = findall(f2,'Type','uitable'); tM = tb(arrayfun(@(x) size(x.Data,2) == 30 && strcmp(x.ColumnName{1},'Name'),tb)); m = getappdata(fig,'model');
tM.Data(1,25:26) = {100,5}; setBox(to('nlShear'),true);
push1(tg('v3MatOpen')); lib = findall(0,'Tag','v3Library'); lt = @(t) findall(lib,'Tag',t);
push1(lt('libScopeProject')); pickList(lt('libList'),m.mats{1,1}); setEd(lt('libF_K12'),100); setEd(lt('libF_n12'),5); setBox(tg('v3NlShear'),true);
b4 = sameText(fig,f2,'nonlinear shear',{});
rows(end+1,:) = check('GV27 nonlinear shear with K, n of a material: m.nlShear set, the report equals the old GUI''s (+-45 block)', ...
    isempty(b4) && contains(reportText(fig),'+-45 SHEAR TEST') && getappdata(fig,'model').nlShear,strjoin(b4,'; '));
end

function ed = oldBelow(f2,labelStart)
% the old GUI's numeric field one grid row below the label that starts with labelStart (same column)
lb = findall(f2,'Type','uilabel'); lb = lb(startsWith({lb.Text},labelStart)); lb = lb(1);
eds = findall(lb.Parent,'Type','uinumericeditfield');
ed = eds(arrayfun(@(e) e.Layout.Row == lb.Layout.Row + 1 && isequal(e.Layout.Column,lb.Layout.Column),eds));
end

function rows = failUiChecks()
% GV25 (refusals on the status line) and GV28 (Fit shear law in the library window, inputdlg stubbed)
rows = cell(0,3); d = tempname; mkdir(d); w = warning('off','MATLAB:dispatcher:nameConflict'); addpath(d); warning(w);
fid = fopen(fullfile(d,'inputdlg.m'),'w'); fprintf(fid,'function a = inputdlg(varargin)\na = getappdata(0,''cltGuiTestInput''); if isempty(a), a = {''''}; end\nend\n'); fclose(fid);
cS = onCleanup(@() cellfun(@(c) c(),{@() rmpath(d),@() rmdir(d,'s'),@() rmappdata0('cltGuiTestInput')})); rehash path; %#ok<NASGU>
before = findall(0,'Type','figure'); CLT_Laminate_Analyzer('v3'); drawnow; fig = setdiff(findall(0,'Type','figure'),before);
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
rows(end+1,:) = check('GV28 Fit shear law in the library window: a pasted curve (gamma, tau) gives K, n of the selected material in the model',ok,st.Text);
end

function rows = freeEdgeChecks()
% GV29-GV31: Results > Laminate > Free edge with the edge delamination onset (roadmap X55)
rows = cell(0,3); [fig,f2,c2] = bothGuis(); %#ok<ASGLU>
tg = @(t) findall(fig,'Tag',t); to = @(t) findall(f2,'Tag',t);
push1(tg('v3Step4')); lst = tg('v3ResPages');
if ~any(lst.ItemsData == 7), rows(end+1,:) = check('GV29 Free edge page',false,'no seventh results page'); return; end
pickList(lst,7); m = getappdata(fig,'model'); r = m.res; ax = tg('v3FeAx'); tx = tg('v3FeTxt');
bt = findall(f2,'Type','uibutton'); bFE = bt(strcmp({bt.Text},'Compute free-edge stresses'));
push1(bFE); set(to('feIf'),'Value',tg('v3FeIf').Value); push1(bFE); a = cellstr(to('feTxt').Value); b = cellstr(tx.Value);   % the old interface list has no callback
ok = numel(findall(ax,'Type','line')) >= 3 && numel(b) > numel(a) && isequal(b(1:numel(a)),a(:));
rows(end+1,:) = check('GV29 Free edge page: three stress curves; the text starts with the old GUI''s free-edge lines (same interface and strip width)',ok,sprintf('%d old lines, %d new',numel(a),numel(b)));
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
% GV21: report text and info line of three environment scenarios, old GUI (comma lists) against new GUI (material form values)
before = findall(0,'Type','figure'); CLT_Laminate_Analyzer('v3'); drawnow; fig = setdiff(findall(0,'Type','figure'),before);
before = findall(0,'Type','figure'); CLT_Laminate_Analyzer(); drawnow; f2 = setdiff(findall(0,'Type','figure'),before);
c2 = onCleanup(@() delete([fig(:); f2(:); findall(0,'Tag','v3Library')]));
tg = @(t) findall(fig,'Tag',t); to = @(t) findall(f2,'Tag',t); bad = {};
cbs = findall(f2,'Type','uicheckbox'); cbHT = cbs(startsWith({cbs.Text},'Include thermal')); cbDeg = cbs(startsWith({cbs.Text},'Degrade matrix'));
setBox(cbHT,true); setBox(cbDeg,true); setEd(oldField(f2,'Service temperature'),80); setEd(oldField(f2,'Moisture content'),1);
setBox(tg('v3EnvOn'),true); setBox(tg('v3EnvDeg'),true); setEd(tg('v3EnvT'),80); setEd(tg('v3EnvM'),1);
bad = sameText(fig,f2,'(a) hot/wet',bad);
setEd(to('envDTz'),40); setEd(to('envK3'),'0.7, 0.4');
push1(tg('v3MatOpen')); lib = findall(0,'Tag','v3Library'); lt = @(t) findall(lib,'Tag',t); lst = lt('libList'); m = getappdata(fig,'model');
push1(lt('libScopeProject')); kv = [0.7 0.4]; dv = [1e-6 1e-6]; mv = [1.2 1.5];
for k = 1:2, pickList(lst,m.mats{k,1}); setEd(lt('libH_k3'),kv(k)); end
setEd(tg('v3EnvDTz'),40);
bad = sameText(fig,f2,'(b) gradient',bad);
setEd(to('envMoist'),'diffusion'); setEd(to('envD3'),'1e-6, 1e-6'); setEd(to('envMm'),'1.2, 1.5'); setEd(to('envDays'),30);
for k = 1:2, pickList(lst,m.mats{k,1}); setEd(lt('libH_D3'),dv(k)); setEd(lt('libH_Mm'),mv(k)); end
setEd(tg('v3EnvMoist'),'diffusion'); setEd(tg('v3EnvDays'),30);
bad = sameText(fig,f2,'(c) diffusion',bad);
row = check('GV21 text identity of the environment scenarios (hot/wet, gradient with k3, diffusion with D3 / Mm): report and info line equal the old GUI''s', ...
    isempty(bad),strjoin(bad,'; '));
end

function bad = sameText(fig,f2,name,bad)
% report text and environment info line of the new GUI against the old GUI
ta = findall(f2,'Type','uitextarea'); txOld = ta(strcmp(get(ta,'FontName'),'Courier New')); a = strjoin(cellstr(txOld(1).Value),newline);
lb = findall(f2,'Type','uilabel'); io = lb(startsWith({lb.Text},'dT = ') | startsWith({lb.Text},'Environment OFF'));
b = reportText(fig); if ~strcmp(a,b), la = splitlines(a); lb = splitlines(b); j = find(~strcmp(la(1:min(end,numel(lb))),lb(1:min(end,numel(la)))),1); if isempty(j), j = min(numel(la),numel(lb)) + 1; la{end+1} = ''; lb{end+1} = ''; end; bad{end+1} = sprintf('%s report line %d: old [%s] new [%s]',name,j,la{j},lb{j}); end
if isempty(io) || ~strcmp(io(1).Text,findall(fig,'Tag','v3EnvInfo').Text), bad{end+1} = [name ' info line']; end
end

function ed = oldField(f2,labelStart)
% the old GUI's numeric field in the grid row of the label that starts with labelStart
lb = findall(f2,'Type','uilabel'); lb = lb(startsWith({lb.Text},labelStart)); lb = lb(1);
eds = findall(lb.Parent,'Type','uinumericeditfield'); ed = eds(arrayfun(@(e) e.Layout.Row == lb.Layout.Row,eds));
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
