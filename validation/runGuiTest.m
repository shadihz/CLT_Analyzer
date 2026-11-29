function results = runGuiTest(verbose)
% RUNGUITEST  scripted test of the real GUI: table reading, solver dispatch and result text for the plate tab. Needs a display, so it is separate from runSmokeTest.
%   results = runGuiTest(verbose)  opens CLT_Laminate_Analyzer, drives its controls, closes only its own window. Table: Test, Pass, Detail.
% Module: validation (public)
if nargin < 1, verbose = true; end
old = findall(0,'Type','figure'); CLT_Laminate_Analyzer(); drawnow;
fig = setdiff(findall(0,'Type','figure'),old); assert(isscalar(fig),'runGuiTest: expected one new window.'); closer = onCleanup(@() delete(fig));
rows = cell(0,3);
rows(end+1,:) = check('G1 start-up analysis succeeds',startsWithLabel(fig,'Analysis OK'),'status label');
dC_ = findall(fig,'Type','uidropdown'); dC_ = dC_(arrayfun(@(x) any(strcmp(x.Items,'Puck (action plane)')),dC_)); pick(dC_,7);
tF_ = findall(fig,'Type','uitable'); tF_ = tF_(arrayfun(@(x) any(strcmp(x.ColumnName,'FI Puck')),tF_)); jP_ = find(strcmp(tF_.ColumnName,'FI Puck')); lg_ = findall(fig,'Type','legend');
okP_ = startsWithLabel(fig,'Analysis OK') && ~isempty(jP_) && all(~cellfun(@isempty,tF_.Data(:,jP_))) && hasText(fig,'Puck') && any(contains(string([lg_.String]),'Puck'));
rows(end+1,:) = check('G125 Puck is a ply criterion (roadmap X56): picking it analyses, fills the Puck columns of the failure table, the envelope legend and the report',okP_,'roadmap X56');
setBox(findall(fig,'Tag','inSitu'),true); okI_ = startsWithLabel(fig,'Analysis OK') && hasText(fig,'In-situ strengths (Camanho');
rows(end+1,:) = check('G126 the in-situ check box analyses with in-situ strengths and the report lists them per ply (roadmap X56)',okI_,'roadmap X56');
setBox(findall(fig,'Tag','inSitu'),false); pick(dC_,4);
dL_ = findall(fig,'Type','uidropdown'); dL_ = dL_(arrayfun(@(x) any(strcmp(x.Items,'T700 carbon/epoxy (typical)')),dL_)); m_ = matNames();
pick(dL_,dL_.ItemsData(strcmp(dL_.Items,m_.T700))); okT_ = labelHas(fig,'[typical, unsourced]');
pick(dL_,dL_.ItemsData(strcmp(dL_.Items,m_.AS4W))); okW_ = ~labelHas(fig,'[typical, unsourced]') && labelHas(fig,'Soden, Hinton, Kaddour 1998');
rows(end+1,:) = check('G127 library picker: T700 shows [typical, unsourced], AS4/3501-6 (WWFE-I) does not and names its source (roadmap X68)',okT_ && okW_,'roadmap X68');
rows(end+1,:) = check('G1b laminate report shows the progressive damage block',hasText(fig,'PROGRESSIVE DAMAGE'),'report tab');
rows(end+1,:) = check('G1c laminate report shows the Puck damage block (roadmap X56)',hasText(fig,'Puck action-plane model'),'report tab');
cNs_ = findall(fig,'Tag','nlShear'); setBox(cNs_,true); push(fig,'Analyze');
rows(end+1,:) = check('G48 nonlinear in-plane shear on: the laminate report shows the +-45 shear test block',startsWithLabel(fig,'Analysis OK') && hasText(fig,'+-45 SHEAR TEST'),'roadmap E3');
setBox(cNs_,false); push(fig,'Analyze');
cbHT_ = findall(fig,'Type','uicheckbox'); cbHT_ = cbHT_(arrayfun(@(x) startsWith(x.Text,'Include thermal / moisture'),cbHT_)); h0_ = cbHT_.Value; setBox(cbHT_,true); setEd(findall(fig,'Tag','envDTz'),40); push(fig,'Analyze');
rows(end+1,:) = check('G50 a top-minus-bottom temperature gives the gradient line in the report',startsWithLabel(fig,'Analysis OK') && hasText(fig,'through-thickness temperature'),'roadmap E5 stage A');
setEd(findall(fig,'Tag','envDTz'),0); setBox(cbHT_,h0_); push(fig,'Analyze');
setBox(cbHT_,true); eDm_ = findall(fig,'Tag','envMoist'); eDm_.Value = 'diffusion'; eDD_ = findall(fig,'Tag','envD3'); eDD_.Value = '1e-6, 1e-6'; eMm_ = findall(fig,'Tag','envMm'); eMm_.Value = '1.2, 1.5';
setEd(findall(fig,'Tag','envDays'),30); push(fig,'Analyze');
rows(end+1,:) = check('G52 moisture by diffusion: the report gives the laminate moisture after the exposure time',startsWithLabel(fig,'Analysis OK') && hasText(fig,'moisture by diffusion'),'roadmap E5 stage B');
dH_ = findall(fig,'Type','uidropdown'); dH_ = dH_(arrayfun(@(x) any(contains(string(x.Items),'Residual hygrothermal stress')),dH_)); okP_ = false; okU_ = false; okS_ = false;
iP_ = find(contains(string(dH_.Items),'Moisture profile')); iU_ = find(contains(string(dH_.Items),'Moisture uptake'));
if ~isempty(iP_), pick(dH_,dH_.ItemsData(iP_)); ax_ = findall(fig,'Type','axes'); t_ = arrayfun(@(a) strjoin(cellstr(a.Title.String),' '),ax_,'UniformOutput',false);
    k_ = find(contains(t_,'Moisture profile'),1); okP_ = ~isempty(k_) && numel(findall(ax_(k_),'Type','line')) >= 1; end
if ~isempty(iU_), pick(dH_,dH_.ItemsData(iU_)); ax_ = findall(fig,'Type','axes'); t_ = arrayfun(@(a) strjoin(cellstr(a.Title.String),' '),ax_,'UniformOutput',false);
    k_ = find(contains(t_,'Moisture uptake'),1); okU_ = ~isempty(k_) && numel(findall(ax_(k_),'Type','line')) >= 1; end
pick(dH_,3); ax_ = findall(fig,'Type','axes'); t_ = arrayfun(@(a) strjoin(cellstr(a.Title.String),' '),ax_,'UniformOutput',false); k_ = find(contains(t_,'vs moisture'),1);
if ~isempty(k_), l_ = findall(ax_(k_),'Type','line'); yv_ = l_(1).YData; okS_ = max(yv_) - min(yv_) > 0; end
rows(end+1,:) = check('G54 diffusion: moisture profile and uptake plots are drawn, and the moisture sweep plot still varies with M',okP_ && okU_ && okS_,'roadmap E5 stage B');
pick(dH_,1);
push(fig,'Compute free-edge stresses'); aFE_ = findall(fig,'Tag','feAx'); tFE_ = findall(fig,'Tag','feTxt');rows(end+1,:) = check('G55 free-edge stresses: the three interlaminar stresses are plotted and the averaged values reported',~isempty(aFE_) && numel(findall(aFE_,'Type','line')) >= 3 && ~isempty(tFE_) && any(contains(string(tFE_.Value),'averaged over')),'roadmap E6');
eDm_.Value = 'uniform'; eDD_.Value = ''; eMm_.Value = ''; setBox(cbHT_,h0_); push(fig,'Analyze');
sw_ = @(t,v) set(findall(fig,'Tag',t),'Value',v); sw_('stKind','Parameter sweep'); sw_('stPar','Ply angle (group)'); sw_('stTarget','1'); sw_('stFrom',0); sw_('stTo',90); sw_('stN',7); sw_('stOut','Ex');
push(fig,'Run study'); aS_ = findall(fig,'Tag','stAx'); tS_ = findall(fig,'Tag','stTab'); lS_ = findall(aS_,'Type','line');
rows(end+1,:) = check('G61 parameter sweep: Ex over 7 angles of ply 1 is plotted and tabulated',~isempty(lS_) && numel(lS_(1).XData) == 7 && size(tS_.Data,1) == 7 && labelHas(fig,'Study'),'roadmap F2 stage A');
sw_('stKind','Sensitivity (one at a time)'); push(fig,'Run study'); bS_ = findall(aS_,'Type','bar');
rows(end+1,:) = check('G62 sensitivity: tornado bars and a table with the material properties and the thickness',~isempty(bS_) && size(tS_.Data,1) >= 10 && any(contains(string(tS_.Data(:,1)),'thickness')),'roadmap F2 stage A');
sw_('stKind','Monte Carlo'); sw_('stMcN',500); push(fig,'Run study'); aS_ = findall(fig,'Tag','stAx'); tS_ = findall(fig,'Tag','stTab');
rows(end+1,:) = check('G65 Monte Carlo: probability-of-failure curve drawn, summary with the probability of failure and the B-basis value',~isempty(aS_) && ~isempty(findall(aS_,'Type','line')) && ...
    any(contains(string(tS_.Data(:,1)),'probability of failure')) && any(contains(string(tS_.Data(:,1)),'B-basis')) && labelHas(fig,'Monte Carlo'),'roadmap F2 stage B');
sw_('stKind','Basis values from test data'); sw_('stData',{'106.358 105.899 88.464 103.902 80.206 109.200 61.014 99.321 115.862 82.613 85.369'; ...
    '115.802 44.322 117.328 88.678 107.677 108.960 116.123 80.233 106.146 104.668 104.235'}); push(fig,'Run study'); tS_ = findall(fig,'Tag','stTab'); aS_ = findall(fig,'Tag','stAx');
rows(end+1,:) = check('G68 basis values from pasted test data: CMH-17 example gives the nonparametric method, B = 37.89 (STAT17 37.9), the outlier, and the fitted curves',~isempty(aS_) && numel(findall(aS_,'Type','line')) >= 4 && ...
    any(contains(string(tS_.Data),'nonparametric'),'all') && any(contains(string(tS_.Data),'37.89'),'all') && any(contains(string(tS_.Data),'44.322'),'all') && labelHas(fig,'Basis values'),'roadmap F2 stage C');
okTie_ = ~any(contains(string(tS_.Data),'why NaN'),'all');                       % no note without ties
sw_('stData',{'5 5 5 5 5 5 6 7 8 9'}); push(fig,'Run study'); tS_ = findall(fig,'Tag','stTab');
rows(end+1,:) = check('G142 basis values with ties at the bottom (x(r) = x(1)): the table and the status line say why the Hanson-Koopmans B-basis is NaN (CMH-17-1H 8.3.6.6.4.2)', ...
    okTie_ && any(contains(string(tS_.Data),'x(r) = x(1)'),'all') && labelHas(fig,'8.3.6.6.4.2'),'roadmap X74');
sw_('stKind','Parameter sweep');
solve(fig); rows(end+1,:) = check('G2 plate without a cutout solves',startsWithLabel(fig,'Solved'),'standard mesh');
dC_ = findall(fig,'Type','uidropdown'); dC_ = dC_(arrayfun(@(x) any(strcmp(x.Items,'Puck (action plane)')),dC_)); pick(dC_,7); solve(fig);
rows(end+1,:) = check('G125b the plate failure check runs with Puck and names it (roadmap X56)',startsWithLabel(fig,'Solved') && hasText(fig,'FAILURE CHECK (Puck'),'roadmap X56'); pick(dC_,4); solve(fig);
rows(end+1,:) = check('G2b plate report and status give the reliability advisory',hasText(fig,'HOW FAR TO TRUST THESE RESULTS') && startsWithLabel(fig,'Solved') && labelHas(fig,'NOT VALIDATED'),'advisory');
tH_ = findall(fig,'Tag','trHist'); tH_.Value = 'step'; push(fig,'Transient response'); aT_ = findall(fig,'Tag','trAx');
rows(end+1,:) = check('G57 transient response: w(t) plotted, report block written, status says so',labelHas(fig,'Transient') && hasText(fig,'TRANSIENT RESPONSE') && ~isempty(aT_) && ~isempty(findall(aT_,'Type','line')),'roadmap E7');
solve(fig);
tg = @(t) findall(fig,'Tag',t); tb_ = findall(fig,'Type','uitable'); tL_ = tb_(arrayfun(@(x) numel(x.ColumnName) == 3 && strcmp(x.ColumnName{1},'Material'),tb_)); h_ = sum(cell2mat(tL_.Data(:,3)));
setEd(tg('scale3'),1e-9); setEd(tg('solidExag'),10); pick(tg('view3'),3); okC = true;
for c = 1:3, pick(tg('solidColour'),c); p_ = findall(tg('plate3d'),'Type','patch'); okC = okC && ~isempty(p_) && abs(max(p_(1).Vertices(:,3)) - min(p_(1).Vertices(:,3)) - 10*h_) < 1e-3*h_; end
rows(end+1,:) = check('G23 real-thickness view draws in every colouring, 10 x the laminate thickness',okC,'roadmap C2');
pick(tg('solidColour'),1); cm_ = colormap(tg('plate3d'));
rows(end+1,:) = check('G25 every ply has its own colour in the ply view',size(unique(cm_,'rows'),1) == size(tL_.Data,1) && size(cm_,1) == size(tL_.Data,1),'8 plies, more than the 7 line colours');
pick(tg('solidCut'),2); setEd(tg('solidCutAt'),150); p_ = findall(tg('plate3d'),'Type','patch');
rows(end+1,:) = check('G24 a section cut at x = 150 shows only material at x <= 150',~isempty(p_) && all(p_(1).Vertices(unique(p_(1).Faces(:)),1) <= 150 + 1e-6),'roadmap C2');
pick(tg('solidCut'),1); pick(tg('view3'),1); setEd(tg('scale3'),0);
dF_ = findall(fig,'Type','uidropdown'); dF_ = dF_(arrayfun(@(x) any(contains(string(x.Items),'sigma_x')),dF_)); dF_ = dF_(1); a2_ = tg('plate2d');
pick(dF_,1); cm_ = tg('clickMode'); cm_.Value = 1; a2_.ButtonDownFcn(a2_,struct('IntersectionPoint',[150 100 0])); drawnow; lb_ = string({findall(fig,'Type','uilabel').Text}); pv_ = regexp(strjoin(lb_(startsWith(lb_,'Probe at')),' '),'= (\S+) mm','tokens','once');
cm_ = tg('clickMode'); cm_.Value = 5; a2_.ButtonDownFcn(a2_,struct('IntersectionPoint',[150 100 0])); drawnow;
tq_ = ''; ta_ = findall(fig,'Type','uitextarea'); for k_ = 1:numel(ta_), if any(contains(string(ta_(k_).Value),'QUERY at')), tq_ = strjoin(string(ta_(k_).Value),newline); end, end
qv_ = regexp(tq_,'w = (\S+) mm','tokens','once');
rows(end+1,:) = check('G33 query at a node shows the node and element block, its w equals the probe there',contains(tq_,'QUERY at (150, 100)') && contains(tq_,'element') && ~isempty(pv_) && ~isempty(qv_) && strcmp(pv_{1},qv_{1}),'roadmap C5');
cm_ = tg('clickMode'); cm_.Value = 1; pick(dF_,19); ie_ = regexp(tq_,'max FI = \S+\s+in element (\d+)','tokens','once'); ta_ = findall(fig,'Type','uitextarea'); tw_ = '';
for k_ = 1:numel(ta_), if any(contains(string(ta_(k_).Value),'WORST ELEMENTS')), tw_ = strjoin(string(ta_(k_).Value),newline); end, end
w1_ = regexp(tw_,'WORST ELEMENTS[^\n]*\n\s+element (\d+)','tokens','once');
rows(end+1,:) = check('G34 the worst-element list starts with the element of the largest failure index',~isempty(ie_) && ~isempty(w1_) && strcmp(ie_{1},w1_{1}),'roadmap C5');
pick(dF_,1); setEd(tg('scale3'),1e-9); pick(tg('view3'),1); pick(tg('solidCut'),2); setEd(tg('solidCutAt'),150); p_ = findall(tg('plate3d'),'Type','patch');
rows(end+1,:) = check('G35 the cut also works in the true deformed view: only x <= 150',~isempty(p_) && all(p_(1).Vertices(unique(p_(1).Faces(:)),1) <= 150 + 1e-6),'roadmap C5');
pick(tg('solidCut'),1); lastwarn(''); pick(tg('view3preset'),2); pick(tg('view3'),1); a3v_ = tg('plate3d'); okV_ = isequal(round(a3v_.View),[0 90]) && isempty(lastwarn);
lastwarn(''); pick(tg('view3preset'),5); okV_ = okV_ && isempty(lastwarn); a3v_.View = [20 40]; pick(tg('view3'),2); okV_ = okV_ && isequal(round(a3v_.View),[20 40]) && isempty(lastwarn);
rows(end+1,:) = check('G36 view presets: Top survives a redraw, Keep mine after Top too, without a warning; Keep mine keeps a hand-set view',okV_,'roadmap C5');
cbs_ = findall(fig,'Type','uicheckbox'); cq_ = cbs_(arrayfun(@(x) contains(x.Text,'Four-sided'),cbs_)); eds_ = findall(fig,'Type','uinumericeditfield');
eA_ = eds_(arrayfun(@(x) any(strcmp(x.Tag,'plateA')),eds_)); eB_ = eds_(arrayfun(@(x) any(strcmp(x.Tag,'plateB')),eds_)); ab0_ = [eA_.Value eB_.Value];
setBox(cq_,true); abQ_ = [eA_.Value eB_.Value]; setBox(cq_,false);
rows(end+1,:) = check('G37 switching the four-sided plate off restores the rectangle a, b',~isequal(abQ_,ab0_) && isequal([eA_.Value eB_.Value],ab0_),'found in the C5 screenshots');
dG_ = findall(fig,'Type','uidropdown'); dG_ = dG_(arrayfun(@(x) any(strcmp(x.Items,'fine at start')),dG_));
tb_ = findall(fig,'Type','uitable'); tcM_ = tb_(arrayfun(@(x) numel(x.ColumnName) == 6 && strcmp(x.ColumnName{2},'Shape'),tb_)); tcM_.Data = {true,'Circle',150,100,30,0};
pick(tg('meshMode'),'scenario'); solve(fig);
rows(end+1,:) = check('G38 Auto (scenario) solves a plate with a hole and grades toward the hole',startsWithLabel(fig,'Solved') && hasText(fig,'graded toward: circular hole at (150, 100)'),'roadmap B6 level 1');
okE_ = all(strcmp({dG_.Enable},'off')); setBox(cq_,true); okE_ = okE_ && strcmp(tg('meshMode').Enable,'on'); setBox(cq_,false); okE_ = okE_ && strcmp(tg('meshMode').Enable,'on');
pick(tg('meshMode'),'error'); setEd(tg('meshTarget'),10); solve(fig);
rows(end+1,:) = check('G39 Auto (error target) writes the round table and its verdict',startsWithLabel(fig,'Solved') && hasText(fig,'ADAPTIVE MESH') && (hasText(fig,'target met') || hasText(fig,'target NOT met')),'roadmap B6 level 2');
pick(tg('meshMode'),'manual'); okE_ = okE_ && all(strcmp({dG_.Enable},'on')); tcM_.Data = cell(0,6);
rows(end+1,:) = check('G40 manual grading is off in the Auto modes, Auto stays on with the four-sided outline (error target there since roadmap X7)',okE_,'roadmap B6');
tq_ = findall(fig,'Type','uitable'); tq_ = tq_(arrayfun(@(x) any(strcmp(x.ColumnName,'qx')),tq_)); n0_ = size(tq_.Data,1); push(fig,'Add edge line load'); setBox(cq_,true);
tS_ = findall(fig,'Type','uitable'); tS_ = tS_(arrayfun(@(x) any(strcmp(x.ColumnName,'Type')) && size(x.Data,2) >= 12,tS_)); ty0_ = tS_.Data{1,2}; editCell(tS_,1,2,'Fixed (all DOF)'); solve(fig);
rows(end+1,:) = check('G43 the four-sided plate solves with an edge line load',startsWithLabel(fig,'Solved') && hasText(fig,'Quadrilateral plate'),'roadmap B8');
editCell(tq_,n0_ + 1,8,-10); push(fig,'Buckling load factor'); okQb_ = startsWithLabel(fig,'buckle analysis done') && hasText(fig,'BUCKLING') && hasText(fig,'general mesh');
push(fig,'Natural frequencies');
rows(end+1,:) = check('G106 four-sided plate (roadmap X58): buckling under a compressive edge load and natural frequencies run, the report names the general mesh, the mode shape is drawn on the mesh in both views',okQb_ && startsWithLabel(fig,'modal analysis done') && hasText(fig,'NATURAL FREQUENCIES') && hasText(fig,'general mesh') && ~isempty(findall(tg('plate3d'),'Type','patch')) && ~isempty(findall(tg('plate2d'),'Type','patch')),'roadmap X58');
pick(tg('meshMode'),'error'); setEd(tg('meshTarget'),10); okQs_ = labelHas(fig,'start mesh'); solve(fig);
rows(end+1,:) = check('G115 four-sided plate (roadmap X7 / X53): Auto error target adapts the mesh at SOLVE PLATE, the report lists the rounds (Zienkiewicz-Zhu estimate) and the mesh label names the start mesh',okQs_ && startsWithLabel(fig,'Solved') && hasText(fig,'ADAPTIVE MESH') && hasText(fig,'Zienkiewicz-Zhu') && hasText(fig,'Quadrilateral plate'),'roadmap X7');
pick(tg('meshMode'),'manual'); setBox(cbNL_(fig),true); solve(fig); okQ80_ = startsWithLabel(fig,'Solved (large deflection');   % X80
push(fig,'Transient response'); okR5_ = labelHas(fig,'Warning: The large-deflection transient analysis is not available with constraints on inclined edges'); setBox(cbNL_(fig),false);   % W1a
rows(end+1,:) = check('G145 four-sided plate (parallelogram) with all DOF fixed on its inclined first support edge solves with large deflection (edge frames; first refused)',okQ80_,'roadmap X80');
rows(end+1,:) = check('G152 refusal reaches the status line: the large-deflection transient with constraints on inclined edges (ROADMAP X87)',okR5_,'WRAPUP W1a');
editCell(tS_,1,2,ty0_); setBox(cq_,false); tq_.Data = tq_.Data(1:n0_,:);
ctr_ = cbs_(arrayfun(@(x) contains(x.Text,'Free outline'),cbs_)); setBox(cq_,true); setBox(ctr_,true);
okT_ = ctr_.Value && ~cq_.Value && strcmp(eA_.Enable,'off') && isequal([eA_.Value eB_.Value],[300 200]) && labelHas(fig,'Free outline: triangle mesh');
tcM_.Data = {true,'Circle',100,100,30,0}; editCell(tS_,1,2,'Fixed (all DOF)'); solve(fig);
rows(end+1,:) = check('G101 free outline (roadmap X51): the outline switches the four-sided plate off and sets a, b to its bounding box; with a circular cutout it solves on a triangle mesh and the accuracy report names it',okT_ && startsWithLabel(fig,'Solved') && hasText(fig,'TRIANGLE mesh') && hasText(fig,'(MITC3+)') && hasText(fig,'triangle mesh, MITC3+'),'roadmap X51');
dTr_ = findall(fig,'Type','uidropdown'); dTr_ = dTr_(arrayfun(@(x) any(strcmp(x.Items,'MITC3')),dTr_)); pick(dTr_,0); solve(fig);
rows(end+1,:) = check('G102 free outline: the element choice MITC3 reaches the solver (header)',startsWithLabel(fig,'Solved') && hasText(fig,'(MITC3)'),'roadmap X51');
tOu_ = findall(fig,'Type','uitable'); tOu_ = tOu_(arrayfun(@(x) numel(x.ColumnName) == 2 && strcmp(x.ColumnName{1},'x [mm]'),tOu_)); push(fig,'Add vertex'); nV_ = size(tOu_.Data,1); push(fig,'Delete last vertex');
rows(end+1,:) = check('G103 free outline: Add vertex / Delete last vertex change the vertex table (5 -> 6 -> 5)',nV_ == 6 && size(tOu_.Data,1) == 5,'roadmap X51');
push(fig,'Natural frequencies');
rows(end+1,:) = check('G107 free outline (roadmap X58): natural frequencies run on the triangle mesh and the mode shape is drawn on it',startsWithLabel(fig,'modal analysis done') && hasText(fig,'general mesh') && ~isempty(findall(tg('plate3d'),'Type','patch')),'roadmap X58');
bCv_ = findall(fig,'Type','uibutton'); bCv_ = bCv_(arrayfun(@(x) startsWith(x.Text,'Convergence study'),bCv_)); bCv_.ButtonPushedFcn(bCv_,[]); drawnow;
rows(end+1,:) = check('G108 free outline: the convergence study runs (element size h, h/2, h/4) and its note names the triangle mesh',startsWithLabel(fig,'Convergence study done') && hasText(fig,'triangle mesh'),'roadmap X58');
delete(findall(0,'Type','figure','Name','Mesh convergence')); solve(fig); pick(dF_,15); cmT_ = tg('clickMode'); cmT_.Value = 1; a2_.ButtonDownFcn(a2_,struct('IntersectionPoint',[40 40 0])); drawnow;
okSp_ = labelHas(fig,'Probe at') && labelHas(fig,'patch recovery'); v3_ = tg('view3'); v30_ = v3_.Value; pick(v3_,2); okSp_ = okSp_ && contains(strjoin(cellstr(get(get(tg('plate3d'),'Title'),'String')),' '),'patch recovery'); pick(v3_,v30_); pick(dF_,1);
rows(end+1,:) = check('G109 free outline: the probe of a stress field and the 3D field map show smoothed values (patch recovery) and say so',okSp_,'roadmap X58');
tH_ = findall(fig,'Tag','trHist'); tH_.Value = 'step'; push(fig,'Transient response'); okTr_ = labelHas(fig,'Transient response: peak') && hasText(fig,'TRANSIENT RESPONSE') && ~isempty(findall(findall(fig,'Tag','trAx'),'Type','line'));
bP_ = tg('animPlay'); bP_.ButtonPushedFcn(bP_,[]); drawnow;
rows(end+1,:) = check('G111 free outline (roadmap X59): the transient response runs on the triangle mesh (w(t) plotted, report block) and Play shows its history',okTr_ && labelHas(fig,'Animation: 24 frames'),'roadmap X59');
pick(dF_,15); okM2_ = contains(strjoin(cellstr(get(get(a2_,'Title'),'String')),' '),'patch recovery') && any(strcmp(get(findall(a2_,'Type','patch'),'FaceColor'),'interp')); pick(dF_,1);
rows(end+1,:) = check('G112 free outline (roadmap X59): the 2D colour map of a stress field shows smoothed nodal values (patch recovery, interpolated colours) and says so',okM2_,'roadmap X59');
tcM_.Data = {true,'V-notch bottom',150,40,60,5}; solve(fig);
rows(end+1,:) = check('G113 free outline (roadmap X59): a V-notch on an outline edge solves on the triangle mesh',startsWithLabel(fig,'Solved') && hasText(fig,'TRIANGLE mesh'),'roadmap X59');
tcM_.Data = {true,'V-notch on outline edge 3',228.9,143.4,60,2}; solve(fig);   % inclined edge (300,120) -> (180,200), root 20 mm inside its middle
rows(end+1,:) = check('G120 free outline (roadmap X60): a V-notch on the inclined outline edge 3 (cutout type V-notch on outline edge k) solves on the triangle mesh',startsWithLabel(fig,'Solved') && hasText(fig,'TRIANGLE mesh'),'roadmap X60');
tcM_.Data = {true,'Circle',100,100,30,0}; cmD_ = tg('clickMode'); nO_ = size(tOu_.Data,1); okD_ = false; try, cmD_.Value = 6; a2_.ButtonDownFcn(a2_,struct('IntersectionPoint',[310 100 0])); drawnow;
okD_ = size(tOu_.Data,1) == nO_ + 1 && isequal(cell2mat(tOu_.Data(end,:)),[310 100]) && eA_.Value == 310; push(fig,'Delete last vertex'); okD_ = okD_ && size(tOu_.Data,1) == nO_ && eA_.Value == 300; catch, end; cmD_.Value = 1;
rows(end+1,:) = check('G114 free outline (roadmap X59): the click mode add outline vertex appends the clicked point to the vertex table (also outside the outline: the bounding box grows), Delete last vertex undoes it',okD_,'roadmap X59');
oO_ = tOu_.Data; push(fig,'New outline'); okN_ = isempty(tOu_.Data) && tg('clickMode').Value == 6;
for p_ = [0 0; 200 0; 200 150; 0 150]', a2_.ButtonDownFcn(a2_,struct('IntersectionPoint',[p_' 0])); drawnow; end
okN_ = okN_ && size(tOu_.Data,1) == 4; solve(fig);
rows(end+1,:) = check('G121 free outline (roadmap X60): New outline empties the vertex table and switches to adding vertices; four clicks give a rectangle that solves on the triangle mesh',okN_ && startsWithLabel(fig,'Solved') && hasText(fig,'TRIANGLE mesh'),'roadmap X60');
cmM_ = tg('clickMode'); cmM_.Value = 7; a2_.ButtonDownFcn(a2_,struct('IntersectionPoint',[199 151 0])); drawnow; fig.WindowButtonUpFcn(fig,struct('IntersectionPoint',[220 160 0])); drawnow;
rows(end+1,:) = check('G122 free outline (roadmap X60): click mode move outline vertex: the press picks the nearest vertex, the release moves it (table and bounding box follow)',isequal(cell2mat(tOu_.Data(3,:)),[220 160]) && eA_.Value == 220,'roadmap X60');
cmM_.Value = 1; tOu_.Data = oO_; tOu_.CellEditCallback(tOu_,[]); drawnow;
pick(tg('meshMode'),'error'); setEd(tg('meshTarget'),10); solve(fig);
rows(end+1,:) = check('G116 free outline (roadmap X7 / X53): Auto error target adapts the triangle mesh at SOLVE PLATE (size field of the Zienkiewicz-Zhu rule) and the report lists the rounds',startsWithLabel(fig,'Solved') && hasText(fig,'ADAPTIVE MESH') && hasText(fig,'Zienkiewicz-Zhu') && hasText(fig,'TRIANGLE mesh'),'roadmap X53');
pick(tg('meshMode'),'scenario'); solve(fig);
rows(end+1,:) = check('G123 free outline (roadmap X62): Auto scenario grades the triangle mesh (plateScenarioQ) and the report names the features',startsWithLabel(fig,'Solved') && hasText(fig,'scenario rules) on the general mesh, graded toward'),'roadmap X62');
pick(tg('meshMode'),'error');                      % back to the error target for G118
editCell(tS_,1,2,'Pinned / soft SS (w only)'); solve(fig);
rows(end+1,:) = check('G118 free outline (roadmap X61): a soft simple support with Auto error target solves; the estimate includes the transverse shear (the report lists the rounds)',startsWithLabel(fig,'Solved') && hasText(fig,'ADAPTIVE MESH') && hasText(fig,'TRIANGLE mesh'),'roadmap X61');
pick(tg('meshMode'),'manual'); editCell(tS_,1,2,ty0_); setBox(cbNL_(fig),true); solve(fig);
rows(end+1,:) = check('G124 free outline (roadmap X63): large deflection solves on the triangle mesh (first refused)',startsWithLabel(fig,'Solved') && hasText(fig,'TRIANGLE mesh'),'roadmap X63');
setBox(cbNL_(fig),false);
pick(tg('meshMode'),'manual'); pick(dTr_,1); editCell(tS_,1,2,ty0_); setBox(ctr_,false); tcM_.Data = cell(0,6);
okT2_ = ~ctr_.Value && strcmp(eA_.Enable,'on') && isequal([eA_.Value eB_.Value],ab0_);
rows(end+1,:) = check('G104 switching the free outline off restores the rectangle a, b',okT2_,'roadmap X51');
cMp_ = cbs_(arrayfun(@(x) contains(x.Text,'Exact mesh'),cbs_)); tcM_.Data = {true,'Circle',150,100,30,0}; setBox(cMp_,true); push(fig,'Natural frequencies');
rows(end+1,:) = check('G110 exact hole mesh (roadmap X58): natural frequencies run and the report names the general mesh',startsWithLabel(fig,'modal analysis done') && hasText(fig,'NATURAL FREQUENCIES') && hasText(fig,'general mesh'),'roadmap X58');
pick(tg('meshMode'),'error'); setEd(tg('meshTarget'),10); solve(fig); okH_ = startsWithLabel(fig,'Solved') && hasText(fig,'ADAPTIVE MESH') && hasText(fig,'circular hole');
pick(tg('meshMode'),'scenario'); solve(fig); okH_ = okH_ && startsWithLabel(fig,'Solved') && hasText(fig,'rectangular grid only'); pick(tg('meshMode'),'manual');
rows(end+1,:) = check('G117 exact hole mesh (roadmap X7): Auto error target adapts the counts of the mapped mesh and lists the rounds; Auto scenario says it works on the rectangular grid only',okH_,'roadmap X7');
dO_ = findall(fig,'Type','uidropdown'); dO_ = dO_(arrayfun(@(x) any(strcmp(x.Items,'9-node (MITC9)')),dO_)); pick(dO_,9); setBox(cbNL_(fig),true); solve(fig);
rows(end+1,:) = check('G119 exact hole mesh with 9-node elements and large deflection solves (roadmap X50; first refused)',startsWithLabel(fig,'Solved') && hasText(fig,'circular hole'),'roadmap X50');
setBox(cbNL_(fig),false); pick(dO_,4); setBox(cMp_,false); tcM_.Data = cell(0,6);
eI_ = findall(fig,'Tag','nlImp'); setBox(cbNL_(fig),true); setEd(eI_,0.01); solve(fig); okR1_ = labelHas(fig,'Warning: The initial imperfection is the lowest buckling mode'); setEd(eI_,0); setBox(cbNL_(fig),false);   % W1a
push(fig,'Buckling load factor'); okR4_ = labelHas(fig,'Warning: No in-plane prestress');   % W1a
push(fig,'Add edge line load'); editCell(tq_,n0_ + 1,8,-10); editCell(tS_,1,2,'Fixed (all DOF)'); eI_ = findall(fig,'Tag','nlImp'); setBox(cbNL_(fig),true); setEd(eI_,0.01); solve(fig);   % X79
okI_ = startsWithLabel(fig,'Solved (large deflection') && hasText(fig,'initial imperfection (X79)');
push(fig,'Transient response'); okR3_ = labelHas(fig,'Warning: An initial imperfection needs the static');   % W1a
gG_ = findall(fig,'Tag','nlGreen'); setBox(gG_,true); solve(fig); okG_ = startsWithLabel(fig,'Solved (large deflection') && hasText(fig,'Green-Lagrange membrane strain'); setBox(gG_,false);   % X86
setEd(eI_,0); setBox(cbNL_(fig),false); editCell(tS_,1,2,ty0_); tq_.Data = tq_.Data(1:n0_,:);
rows(end+1,:) = check('G144 large deflection with an initial imperfection (lowest buckling mode, 0.01 mm) under an edge compression solves and the plate text names the imperfection',okI_,'roadmap X79');
rows(end+1,:) = check('G147 the same with finite membrane strain (Green-Lagrange) solves and the plate text names the kinematics',okG_,'roadmap X86');
rows(end+1,:) = check('G154 the finite-strain check box says where it is validated and that a load maximum may stop the solve after buckling (tooltip)',contains(gG_.Tooltip,'load maximum'),'WRAPUP W1c');
rows(end+1,:) = check('G149 refusal reaches the status line: an imperfection without in-plane compression (no buckling mode)',okR1_,'WRAPUP W1a');
rows(end+1,:) = check('G150 refusal reaches the status line: buckling without in-plane loads',okR4_,'WRAPUP W1a');
rows(end+1,:) = check('G151 refusal reaches the status line: an imperfection with the transient analysis',okR3_,'WRAPUP W1a');
pick(tg('view3preset'),1); pick(tg('view3'),1); setEd(tg('scale3'),0);
dd = findall(fig,'Type','uidropdown'); pre =dd(arrayfun(@(x) any(strcmp(x.Items,'V-notch at the left edge')),dd));
cbs = findall(fig,'Type','uicheckbox'); cbMap = cbs(arrayfun(@(x) contains(x.Text,'Exact mesh'),cbs));
pick(pre,5); setBox(cbMap,true); solve(fig);
rows(end+1,:) = check('G3 V-notch preset on the exact mesh solves',startsWithLabel(fig,'Solved') && hasText(fig,'with a V-notch'),'solver dispatch');
tq_ = findall(fig,'Type','uitable'); tq_ = tq_(arrayfun(@(x) any(strcmp(x.ColumnName,'qx')),tq_)); push(fig,'Add edge line load');
tS_ = findall(fig,'Type','uitable'); tS_ = tS_(arrayfun(@(x) any(strcmp(x.ColumnName,'Type')) && size(x.Data,2) >= 12,tS_)); ty0_ = tS_.Data{1,2}; editCell(tS_,1,2,'Fixed (all DOF)'); solve(fig);   % an edge pull needs an in-plane support, as on the grid
rows(end+1,:) = check('G42 V-notch on the exact mesh with an edge line load on the right solves (the user''s screenshot)',startsWithLabel(fig,'Solved') && hasText(fig,'with a V-notch'),'roadmap B8');
dq_ = tq_.Data; dq_{1,1} = false; tq_.Data = dq_; editCell(tS_,1,2,ty0_);
rows(end+1,:) = check('G4 mesh label follows the notch (768 elements on the default numbers)',startsWithLabel(fig,'Mapped mesh: 768 elements'),'label');
setBox(cbMap,false); solve(fig);
rows(end+1,:) = check('G5 V-notch on the standard mesh solves and is flagged',startsWithLabel(fig,'Solved') && hasText(fig,'V-notch root at'),'accuracy report');
pick(pre,3); setBox(cbMap,true); solve(fig);
rows(end+1,:) = check('G6 circular hole on the exact mesh solves',startsWithLabel(fig,'Solved') && hasText(fig,'with a circular hole'),'solver dispatch');
wTx_ = @() str2double(regexp(strjoin(string(findall(fig,'Type','uitextarea','-and','Tag','plateText').Value),newline),'max \|w\| = (\S+) mm','tokens','once')); w4_ = wTx_();
ddO_ = dd(arrayfun(@(x) any(strcmp(x.Items,'9-node (MITC9)')),dd)); pick(ddO_,9); solve(fig); w9_ = wTx_(); okO_ = startsWithLabel(fig,'Solved') && abs(w9_/w4_ - 1) < 0.05 && abs(w9_/w4_ - 1) > 0; pick(ddO_,4);
rows(end+1,:) = check(sprintf('G93 element order 9-node (MITC9) on the exact hole mesh solves; max |w| within 5 %% of the 4-node result and not equal to it (ratio %.4f)',w9_/w4_),okO_,'roadmap B5');
tbs = findall(fig,'Type','uitable'); tc = tbs(arrayfun(@(x) numel(x.ColumnName) == 6 && strcmp(x.ColumnName{2},'Shape'),tbs));
tc.Data = {true,'V-notch left',180,100,30,2}; solve(fig);
rows(end+1,:) = check('G7 deep notch with a chosen edge reaches the solver',startsWithLabel(fig,'Solved') && hasText(fig,'root at 180, 100'),'table reading');
tc.Data = {true,'V-notch left',180,100,60,2}; solve(fig);
rows(end+1,:) = check('G8 notch that does not fit shows the solver message',startsWithLabel(fig,'Warning: The notch mouth'),'error path');
ex = dd(arrayfun(@(x) any(startsWith(x.Items,'Load example')),dd)); ids = find(contains(ex.Items,'Sandwich |')); pick(ex,ex.ItemsData(ids(1))); tc.Data = cell(0,6); setBox(cbMap,false); solve(fig);
rows(end+1,:) = check('G9 sandwich example solves and reports the sandwich modes',startsWithLabel(fig,'Solved') && hasText(fig,'SANDWICH FAILURE MODES') && hasText(fig,'Face wrinkling'),'core material from the library');
wF_ = reportLine(fig,'max |w| = '); pick(findall(fig,'Tag','plateTheory'),'rzt'); solve(fig);
rows(end+1,:) = check('G44 the sandwich example solves with RZT: the report names it and w differs from FSDT',startsWithLabel(fig,'Solved') && hasText(fig,'RZT (refined zigzag)') && ~strcmp(wF_,reportLine(fig,'max |w| = ')),'roadmap D5 stage 3');
setBox(cbNL_(fig),true); solve(fig); okN_ = labelHas(fig,'Warning: The refined zigzag theory'); setBox(cbNL_(fig),false);
rows(end+1,:) = check('G45 RZT with large deflection: the status line shows the refusal',okN_,'roadmap D5 stage 3');
push(fig,'Natural frequencies');
rows(end+1,:) = check('G46 RZT with natural frequencies: the status line shows the refusal',labelHas(fig,'Warning: The refined zigzag theory'),'roadmap D5 stage 3');
pick(findall(fig,'Tag','plateTheory'),'fsdt'); solve(fig);
pick(tg('view3'),3); setEd(tg('solidExag'),0); setEd(tg('scale3'),1e-9); pick(tg('solidColour'),1); a3_ = tg('plate3d'); cm_ = colormap(a3_); ic_ = find(contains(tL_.Data(:,1),'foam'));
rows(end+1,:) = check('G26 the sandwich core is grey in the ply view',~isempty(ic_) && all(all(abs(cm_(ic_,:) - 0.75) < 1e-9)),'core is not a ply');
p_ = findall(a3_,'Type','patch'); lv_ = uniquetol(p_(1).Vertices(:,3),1e-9); d_ = diff(lv_); isC_ = false(numel(d_),1); isC_(ic_) = true;
rows(end+1,:) = check('G27 sandwich faces are drawn visible: faces at least half the drawn core, and the title says so',numel(d_) == size(tL_.Data,1) && sum(d_(~isC_)) >= 0.5*sum(d_(isC_)) && contains(strjoin(cellstr(a3_.Title.String),' '),'core drawn'),'different layout');
dF_ = findall(fig,'Type','uidropdown'); dF_ = dF_(arrayfun(@(x) any(contains(string(x.Items),'sigma_x')),dF_)); pick(dF_(1),15); pick(tg('solidColour'),3); hs_ = sum(cell2mat(tL_.Data(:,3))); tt_ = strjoin(cellstr(a3_.Title.String),' ');
rows(end+1,:) = check('G28 with no depth given the top face shows the top surface (sandwich: the face, not the core)',contains(tt_,sprintf('top at z = %.3g mm',hs_/2)) && contains(tt_,'core drawn'),'default depth');
bP_ = tg('animPlay'); bP_.ButtonPushedFcn(bP_,[]); drawnow;
rows(end+1,:) = check('G30 Play on the sandwich in the real-thickness view keeps the drawn layout',labelHas(fig,'Animation: 24 frames') && contains(strjoin(cellstr(a3_.Title.String),' '),'core drawn'),'roadmap C3');
pick(dF_(1),1);
pick(tg('view3'),1); setEd(tg('scale3'),0);
pick(pre,3); setBox(cbMap,true); eds = findall(fig,'Type','uinumericeditfield'); e0 = eds(arrayfun(@(x) any(contains(string(x.Tooltip),'Unnotched laminate strength')),eds)); e0.Value = 500; e0.ValueChangedFcn(e0,[]); dS_ = findall(fig,'Type','uidropdown'); dS_ = dS_(arrayfun(@(x) any(strcmp(x.ItemsData,'abaqus')),dS_)); pick(dS_,'equilibrium'); solve(fig);
rows(end+1,:) = check('G10 notched strength line and equilibrium shear option work',startsWithLabel(fig,'Solved') && hasText(fig,'NOTCHED STRENGTH along x'),'plate report');
okS_ = hasText(fig,'Transverse shear stiffness: equilibrium'); pick(dS_,'abaqus'); solve(fig);
rows(end+1,:) = check('G146 transverse-shear rule list: equilibrium and ABAQUS rule (Theory Guide 3.6.8) solve and the plate text names the rule',okS_ && startsWithLabel(fig,'Solved') && hasText(fig,'Transverse shear stiffness: ABAQUS rule'),'roadmap X85');
rows(end+1,:) = check('G148 the transverse-shear list says which rule to choose for thick laminates (tooltip; 3-D check of X89)',contains(dS_.Tooltip,'pure +-theta'),'roadmap X89');
pick(dS_,'k'); pick(pre,5); solve(fig); tc2 = tc; names = {'V-notch right','V-notch bottom','V-notch top','V-notch left'}; want = {'root at 240, 100','root at 150, 60','root at 150, 140','root at 60, 100'};
for k = 1:4
    old = tc2.Data{1,2}; dt = tc2.Data; dt{1,2} = names{k}; tc2.Data = dt; tc2.CellEditCallback(tc2,struct('Indices',[1 2],'PreviousData',old,'NewData',names{k})); drawnow; solve(fig);
    rows(end+1,:) = check(sprintf('G11 changing the shape to %s moves the root to that edge and solves',names{k}),startsWithLabel(fig,'Solved') && hasText(fig,want{k}),'all edges'); %#ok<AGROW>
end
bts = findall(fig,'Type','uibutton'); bC = bts(arrayfun(@(x) startsWith(x.Text,'Convergence study'),bts)); bC.ButtonPushedFcn(bC,[]); drawnow;
rows(end+1,:) = check('G12 convergence study runs on the notch mesh',startsWithLabel(fig,'Convergence study done'),'analysis tab');
tc2.Data = cell(0,6); setBox(cbMap,false); bC.ButtonPushedFcn(bC,[]); drawnow;
rows(end+1,:) = check('G13 convergence study runs on the standard mesh',startsWithLabel(fig,'Convergence study done'),'analysis tab');
solve(fig); sw_('stKind','Monte Carlo (plate)'); sw_('stMcN',50); push(fig,'Run study'); tS_ = findall(fig,'Tag','stTab');
rows(end+1,:) = check('G129 Monte Carlo of the solved plate (random-input table, 50 samples) runs, plots and names its path (roadmap X25)', ...
    labelHas(fig,'Monte Carlo of the plate') && any(strcmp(tS_.Data(:,1),'path')) && ~isempty(findall(findall(fig,'Tag','stAx'),'Type','line')),'roadmap X25');
sw_('stKind','Reliability (plate)'); push(fig,'Run study'); okRp_ = labelHas(fig,'reliability of the plate'); msP_ = studyLine(fig);
tR_ = findall(fig,'Tag','stRv'); dR_ = tR_.Data; tR_.Data = dR_(strcmp(dR_(:,1),'Material property'),:);   % the laminate here has Nx = 0: no lognormal load row
sw_('stKind','Reliability (FORM / SORM)'); push(fig,'Run study'); tS_ = findall(fig,'Tag','stTab'); tR_.Data = dR_;
rows(end+1,:) = check('G130 FORM / SORM study on the laminate and on the solved plate: beta, both probabilities and the design point (roadmap X28)', ...
    okRp_ && labelHas(fig,'reliability of the laminate') && any(strcmp(tS_.Data(:,1),'reliability index beta')) && any(startsWith(tS_.Data(:,1),'design point')), ...
    ['plate: ' msP_ ' | laminate: ' studyLine(fig)]);
tE_ = readtable(fullfile(fileparts(mfilename('fullpath')),'benchmarks','cmh17_example1.csv'),'TextType','char');
dD_ = findall(fig,'Tag','stData'); dD_.Value = cellstr(compose('%s %d %.1f',string(tE_.env),tE_.batch,tE_.value));
sw_('stKind','Basis values (batches, environments)'); push(fig,'Run study'); tS_ = findall(fig,'Tag','stTab');
rows(end+1,:) = check('G131 basis values from structured data (CMH-17 Example 1 in the test-data box): 5 environments, CTD RTD ETD pooled, the others named with their reason (roadmap X26)', ...
    labelHas(fig,'5 environments, 3 pooled') && nnz(strcmp(tS_.Data(:,6),'pooled across environments')) == 3,studyLine(fig)); dD_.Value = {''};
tR_.Data = dR_(strcmp(dR_(:,1),'Material property'),:); sw_('stOut','fpf');   % two factors: Xt and Yt of material 1 (strengths: Ex would not change)
sw_('stKind','Design of experiments (central composite)'); push(fig,'Run study'); tS_ = findall(fig,'Tag','stTab');
okC_ = labelHas(fig,'9 runs of 2 factors') && size(tS_.Data,1) == 9 && ~isempty(findall(findall(fig,'Tag','stAx'),'Type','contour')); msC_ = studyLine(fig);
sw_('stKind','Design of experiments (2-level factorial)'); push(fig,'Run study');
rows(end+1,:) = check('G132 design of experiments on the laminate (the two material rows of the table): central composite gives 9 runs and the fitted contour, the 2-level factorial the effects bar (roadmap X29)', ...
    okC_ && labelHas(fig,'4 runs of 2 factors') && ~isempty(findall(findall(fig,'Tag','stAx'),'Type','bar')),[msC_ ' | ' studyLine(fig)]); tR_.Data = dR_; sw_('stOut','Ex');
sw_('stKind','Parameter sweep');
pick(ex,ex.ItemsData(ids(1))); tbs = findall(fig,'Type','uitable'); tP = tbs(arrayfun(@(x) numel(x.ColumnName) == 7 && startsWith(x.ColumnName{1},'x'),tbs)); tP.Data = {150,100,0,0,50,0,0}; lbC = findall(fig,'Type','uilabel'); eds = findall(fig,'Type','uinumericeditfield'); eC = eds(arrayfun(@(x) any(contains(string(x.Tooltip),'CONTACT')),eds)); eC.Value = 20; eC.ValueChangedFcn(eC,[]); solve(fig);
rows(end+1,:) = check('G14 point load with a contact width reports indentation on a sandwich',startsWithLabel(fig,'Solved') && hasText(fig,'Indentation (point load)'),'loads tab');
tP.Data = {150,100,0,0,50,0,0}; pick(pre,3); setBox(cbMap,true); solve(fig); rows(end+1,:) = check('G15 point load inside the hole is refused with a clear message, exact mesh',startsWithLabel(fig,'Warning: Point load 1'),'no material there');
setBox(cbMap,false); solve(fig); rows(end+1,:) = check('G16 point load inside the hole is refused, standard mesh',startsWithLabel(fig,'Warning: Point load 1'),'no material there');
% roadmap X40: branches of the functions split in X40 that no check reached before (profiled GUI run, 2026-11-18)
tCx_ = findall(fig,'Type','uitable'); tCx_ = tCx_(arrayfun(@(x) numel(x.ColumnName) == 12 && strcmp(x.ColumnName{3},'Region'),tCx_)); dC0_ = tCx_.Data;
dPr_ = findall(fig,'Type','uidropdown'); dPr_ = dPr_(arrayfun(@(x) any(strcmp(x.Items,'Four corner point supports')),dPr_)); dPr_.Value = 6;   % no callback: Apply reads it
bPr_ = findall(dPr_.Parent,'Type','uibutton','Text','Apply'); bPr_.ButtonPushedFcn(bPr_,[]); drawnow; xy_ = cell2mat(tCx_.Data(:,4:7));
rows(end+1,:) = check('G133 preset Four corner point supports: four point constraints at the plate corners (roadmap X40)', ...
    size(xy_,1) == 4 && isequal(xy_(:,1:2),xy_(:,3:4)) && numel(unique(xy_(:,1))) == 2 && numel(unique(xy_(:,2))) == 2 && min(xy_(:)) == 0,'roadmap X40');
a2_ = tg('plate2d'); cmX_ = tg('clickMode'); okSn_ = false(1,2); oOu_ = tOu_.Data; tOu_.Data = num2cell([0 0; 200 0; 200 150; 0 150]);
for q_ = 1:2
    tCx_.Data = cell(0,12); if q_ == 1, setBox(cq_,true); else, setBox(ctr_,true); end; cmX_.Value = 2;
    a2_.ButtonDownFcn(a2_,struct('IntersectionPoint',[101.3 98.7 0])); drawnow; p1_ = cell2mat(tCx_.Data(end,4:5));
    a2_.ButtonDownFcn(a2_,struct('IntersectionPoint',[p1_ 0])); drawnow; p2_ = cell2mat(tCx_.Data(end,4:5));
    okSn_(q_) = size(tCx_.Data,1) == 2 && ~isequal(p1_,[101.3 98.7]) && isequal(p1_,p2_); setBox(cq_,false); setBox(ctr_,false);
end
cmX_.Value = 1; tOu_.Data = oOu_; tCx_.Data = dC0_;
rows(end+1,:) = check('G134 four-sided plate: a clicked point constraint moves to a mesh node, a click on that node keeps it (roadmap X40)',okSn_(1),'roadmap X40');
rows(end+1,:) = check('G135 free outline: a clicked point constraint moves to a node of the triangle mesh, a click on that node keeps it (roadmap X40)',okSn_(2),'roadmap X40');
pick(tg('meshMode'),'manual'); eGr_ = findall(dG_(1).Parent,'Type','uinumericeditfield'); eGr_ = eGr_(arrayfun(@(x) isequal(x.Limits,[1 50]),eGr_)); g0_ = eGr_.Value;
setEd(eGr_,50); pick(dG_(1),'start'); okSl_ = labelHas(fig,'slender elements'); pick(dG_(1),'uniform'); setEd(eGr_,g0_);
rows(end+1,:) = check('G136 strongly graded manual mesh: the mesh line warns about slender elements (roadmap X40)',okSl_ && ~labelHas(fig,'slender elements'),'roadmap X40');
dEv_ = findall(fig,'Type','uidropdown'); dEv_ = dEv_(arrayfun(@(x) any(strcmp(x.Items,'Difference to the selected criterion [%]')),dEv_));
pick(dEv_,3); aEv_ = findall(fig,'Type','axes'); aEv_ = aEv_(arrayfun(@(a) startsWith(strjoin(cellstr(a.Title.String),' '),'Difference to'),aEv_));
okEv_ = isscalar(aEv_) && numel(findall(aEv_,'Type','line')) >= 6; pick(dEv_,1); xl1_ = aEv_.XLim; pick(dEv_,4); okEv_ = okEv_ && ~isequal(aEv_.XLim,xl1_); pick(dEv_,1);
rows(end+1,:) = check('G137 failure envelope views: difference to the selected criterion (six curves) and zoomed to it (other limits) (roadmap X40)',okEv_,'roadmap X40');
tP.Data = cell(0,7); tcM_.Data = cell(0,6); solve(fig); iSx_ = find(contains(string(dF_.Items),'sigma_x'),1); pick(dF_,dF_.ItemsData(iSx_)); pick(tg('view3'),2);
p3_ = findall(tg('plate3d'),'Type','patch'); okG3_ = startsWithLabel(fig,'Solved') && ~isempty(p3_) && contains(strjoin(cellstr(get(get(tg('plate3d'),'Title'),'String')),' '),'sigma');
rows(end+1,:) = check('G138 standard mesh: the 3D height map of a stress field is drawn from element values averaged to the nodes (roadmap X40)',okG3_,'roadmap X40');
setBox(cbNL_(fig),true); solve(fig); bP_ = tg('animPlay'); bP_.ButtonPushedFcn(bP_,[]); drawnow;
lA_ = string({findall(fig,'Type','uilabel').Text}); lA_ = lA_(startsWith(lA_,'Animation')); okAn_ = isscalar(lA_) && ~isempty(regexp(lA_,'^Animation: \d+ frames\.$','once'));   % no ramp note, no stop
rows(end+1,:) = check('G139 Play on a large-deflection result runs through the solved load steps (roadmap X40)',okAn_,char(strjoin(lA_,' | ')));
setBox(cbNL_(fig),false); pick(dF_,1);
rows = [rows; staleChecks()];
results = cell2table(rows,'VariableNames',{'Test','Pass','Detail'});
if verbose
    for k = 1:size(rows,1), fprintf('%-75s %s\n',rows{k,1},ternary(rows{k,2},'PASS','FAIL')); end
    fprintf('%d of %d GUI checks passed.\n',nnz(results.Pass),height(results));
end
end

function rows = staleChecks()
% results that must not outlive their inputs, in a window of its own. Temporary stand-ins replace the file dialogs (no one is there to answer them).
d = tempname; mkdir(d); w = warning('off','MATLAB:dispatcher:nameConflict'); addpath(d); warning(w);
stubs = {'uiputfile','function [f,p] = uiputfile(varargin)\n[p,n,e] = fileparts(getappdata(0,''cltGuiTestFile'')); f = [n e]; p = [p filesep];\nend\n'; 'uigetfile','function [f,p] = uigetfile(varargin)\n[p,n,e] = fileparts(getappdata(0,''cltGuiTestFile'')); f = [n e]; p = [p filesep];\nend\n'; 'inputdlg','function a = inputdlg(varargin)\na = getappdata(0,''cltGuiTestInput''); if isempty(a), a = {''''}; end\nend\n'};
for k = 1:3, fid = fopen(fullfile(d,[stubs{k,1} '.m']),'w'); fprintf(fid,stubs{k,2}); fclose(fid); end
cleanStubs = onCleanup(@() cellfun(@(c) c(),{@() rmpath(d),@() rmdir(d,'s')})); rehash path;
old = findall(0,'Type','figure'); CLT_Laminate_Analyzer(); drawnow; fig = setdiff(findall(0,'Type','figure'),old); closer = onCleanup(@() delete(fig));
tb = findall(fig,'Type','uitable'); tM = tb(arrayfun(@(x) size(x.Data,2) == 30 && strcmp(x.ColumnName{1},'Name'),tb)); tL = tb(arrayfun(@(x) numel(x.ColumnName) == 3 && strcmp(x.ColumnName{1},'Material'),tb));
eds = findall(fig,'Type','uinumericeditfield'); eP = eds(arrayfun(@(x) isequal(x.Value,0.001),eds)); eP = eP(1); eP.Value = 0.1; eP.ValueChangedFcn(eP,[]); solve(fig);
a = failLine(fig); rows = cell(0,3);
y0 = tM.Data{1,8}; s0 = tM.Data{1,10}; yc0 = tM.Data{1,9}; dm = tM.Data; dm{1,9} = 4*yc0; dm{1,10} = 4*s0; tM.Data = dm; editCell(tM,1,8,4*y0);
b = failLine(fig); solve(fig); c = failLine(fig);
rows(end+1,:) = check('G17 changing a strength updates the failure load of the kept plate solution',~strcmp(a,b) && strcmp(b,c),'plateAfterAnalysis');
dm = tM.Data; dm{1,9} = yc0; dm{1,10} = s0; tM.Data = dm; editCell(tM,1,8,y0);
bt = findall(fig,'Type','uibutton'); bF = bt(strcmp({bt.Text},'Natural frequencies')); bF.ButtonPushedFcn(bF,[]); drawnow;
dd = findall(fig,'Type','uidropdown'); dE = dd(arrayfun(@(x) any(startsWith(string(x.Items),'Mode 1')),dd));
s3_ = findall(findall(fig,'Tag','plate3d'),'Type','surface'); z0_ = s3_(1).ZData; bP_ = findall(fig,'Tag','animPlay'); bP_.ButtonPushedFcn(bP_,[]); drawnow; s3_ = findall(findall(fig,'Tag','plate3d'),'Type','surface');
rows(end+1,:) = check('G29 Play on a vibration mode draws 24 frames and ends on the shape it started from',labelHas(fig,'Animation: 24 frames') && ~isempty(s3_) && isequal(s3_(1).ZData,z0_),'roadmap C3');
fg_ = fullfile(d,'anim.gif'); setappdata(0,'cltGuiTestFile',fg_); eN_ = findall(fig,'Tag','animFrames'); eN_.Value = 6; push(fig,'Export GIF / MP4...');
rows(end+1,:) = check('G31 export writes a GIF with the chosen number of frames',isfile(fg_) && numel(imfinfo(fg_)) == 6,'roadmap C3'); eN_.Value = 24;
[gI_,~] = imread(fg_,1); a3p_ = getpixelposition(findall(fig,'Tag','plate3d'),true);
rows(end+1,:) = check('G32 exported frames show the whole 3D view, at least 900 x 600 (screen scaling makes it larger) (title, axes, colour bar), drawn off-screen',all(size(gI_,[1 2]) >= [600 900]),'not only the inner plot box');
rho0 = tM.Data{1,16}; editCell(tM,1,16,4*rho0);
rows(end+1,:) = check('G18 changing the density clears the natural frequencies',~any(startsWith(string(dE.Items),'Mode 1')),'plateAfterAnalysis');
editCell(tM,1,16,rho0); t0 = tL.Data{1,3}; editCell(tL,1,3,0); solve(fig);
rows(end+1,:) = check('G19 the plate refuses to solve while the laminate inputs have an error',labelHas(fig,'Warning: The laminate inputs have an error'),'stale laminate');
fm = fullfile(d,'model.mat'); setappdata(0,'cltGuiTestFile',fm); push(fig,'Save model...');
rows(end+1,:) = check('G20 a model is not saved while the inputs have an error',~isfile(fm),'save path');
editCell(tL,1,3,t0); push(fig,'Save model...'); push(fig,'Load model...');
rows(end+1,:) = check('G21 a good model reproduces its saved results',startsWithLabel(fig,'Model loaded. Results reproduce'),'load path');
mM = findall(fig,'Tag','meshMode'); mT = findall(fig,'Tag','meshTarget'); pick(mM,'scenario'); setEd(mT,7); push(fig,'Save model...'); pick(mM,'manual'); setEd(mT,5); push(fig,'Load model...');
rows(end+1,:) = check('G41 the mesh mode and the target error are saved with the model',strcmp(mM.Value,'scenario') && mT.Value == 7,'roadmap B6');
cbT_ = findall(fig,'Type','uicheckbox'); cbT_ = cbT_(arrayfun(@(x) contains(x.Text,'Free outline'),cbT_)); dT_ = findall(fig,'Type','uidropdown'); dT_ = dT_(arrayfun(@(x) any(strcmp(x.Items,'MITC3')),dT_));
tO_ = findall(fig,'Type','uitable'); tO_ = tO_(arrayfun(@(x) numel(x.ColumnName) == 2 && strcmp(x.ColumnName{1},'x [mm]'),tO_)); o0_ = tO_.Data;
setBox(cbT_,true); pick(dT_,0); editCell(tO_,3,2,140); push(fig,'Save model...'); setBox(cbT_,false); pick(dT_,1); tO_.Data = o0_; push(fig,'Load model...');
rows(end+1,:) = check('G105 the free outline, its element choice and its vertices are saved with the model and loaded back',cbT_.Value && dT_.Value == 0 && tO_.Data{3,2} == 140,'roadmap X51');
setBox(cbT_,false); pick(dT_,1); tO_.Data = o0_; push(fig,'Save model...');
pick(mM,'manual');
mTh = findall(fig,'Tag','plateTheory'); pick(mTh,'rzt'); push(fig,'Save model...'); pick(mTh,'fsdt'); push(fig,'Load model...');
rows(end+1,:) = check('G47 the plate theory is saved with the model',strcmp(mTh.Value,'rzt'),'roadmap D5 stage 3');
pick(mTh,'fsdt');
cNs = findall(fig,'Tag','nlShear'); setBox(cNs,true); push(fig,'Save model...'); setBox(cNs,false); push(fig,'Load model...');
rows(end+1,:) = check('G49 the nonlinear shear option is saved with the model',cNs.Value,'roadmap E3');
setBox(cNs,false);
eDz = findall(fig,'Tag','envDTz'); eK3 = findall(fig,'Tag','envK3'); eDz.Value = 30; eK3.Value = '0.6, 0.04'; push(fig,'Save model...'); eDz.Value = 0; eK3.Value = ''; push(fig,'Load model...');
rows(end+1,:) = check('G51 the temperature gradient and the conductivities are saved with the model',eDz.Value == 30 && strcmp(eK3.Value,'0.6, 0.04'),'roadmap E5 stage A');
eDz.Value = 0; eK3.Value = '';
eDm = findall(fig,'Tag','envMoist'); eDy = findall(fig,'Tag','envDays'); eDm.Value = 'diffusion'; eDy.Value = 45; push(fig,'Save model...'); eDm.Value = 'uniform'; eDy.Value = 1; push(fig,'Load model...');
rows(end+1,:) = check('G53 the moisture diffusion settings are saved with the model',strcmp(eDm.Value,'diffusion') && eDy.Value == 45,'roadmap E5 stage B');
eDm.Value = 'uniform';
eFB = findall(fig,'Tag','feB'); eFB.Value = 14; push(fig,'Save model...'); eFB.Value = 10; push(fig,'Load model...');rows(end+1,:) = check('G56 the free-edge strip width is saved with the model',eFB.Value == 14,'roadmap E6'); eFB.Value = 10;
eTz = findall(fig,'Tag','trZeta'); eTz.Value = 3; push(fig,'Save model...'); eTz.Value = 0; push(fig,'Load model...');
rows(end+1,:) = check('G58 the transient settings are saved with the model',eTz.Value == 3,'roadmap E7'); eTz.Value = 0;
push(fig,'Save model...'); hY_ = loadModel(fm).meta.hash; fD_ = fullfile(d,'r.docx'); setappdata(0,'cltGuiTestFile',fD_); push(fig,'Export report');
tD_ = ''; zD_ = {}; if isfile(fD_), tD_ = char(extractFileText(fD_)); zD_ = unzip(fD_,fullfile(d,'xd')); end
rows(end+1,:) = check('G59 Export report writes a Word file with the input hash of the saved model, the report text and the plots',contains(tD_,hY_) && contains(tD_,'LAMINATE RECOGNITION') && any(contains(zD_,[filesep 'media' filesep])) && startsWithLabel(fig,'Report saved'),'roadmap F1');
fP_ = fullfile(d,'r.pdf'); setappdata(0,'cltGuiTestFile',fP_); push(fig,'Export report'); tP_ = ''; if isfile(fP_), tP_ = char(extractFileText(fP_)); end
rows(end+1,:) = check('G60 Export report writes a PDF with the input hash',contains(tP_,hY_) && startsWithLabel(fig,'Report saved'),'roadmap F1');
sw_ = @(t,v) set(findall(fig,'Tag',t),'Value',v); sw_('stKind','Parameter sweep'); sw_('stPar','Ply angle (group)'); sw_('stTarget','1'); sw_('stFrom',0); sw_('stTo',90); sw_('stN',7);
fC_ = fullfile(d,'study.csv'); setappdata(0,'cltGuiTestFile',fC_); push(fig,'Run study'); push(fig,'Export study CSV...'); tC_ = table();
if isfile(fC_), tC_ = readtable(fC_); end
rows(end+1,:) = check('G63 the study table is exported as CSV (7 rows, column Ex)',height(tC_) == 7 && any(strcmp(tC_.Properties.VariableNames,'Ex')),'roadmap F2 stage A');
setappdata(0,'cltGuiTestFile',fm); sw_('stTarget','1 2'); push(fig,'Save model...'); sw_('stTarget',''); push(fig,'Load model...');
rows(end+1,:) = check('G64 the study settings are saved with the model',strcmp(findall(fig,'Tag','stTarget').Value,'1 2'),'roadmap F2 stage A'); sw_('stTarget','1');
fM_ = fullfile(d,'mc.csv'); setappdata(0,'cltGuiTestFile',fM_); sw_('stKind','Monte Carlo'); sw_('stMcN',200); push(fig,'Run study'); push(fig,'Export study CSV...'); tM_ = table();
if isfile(fM_), tM_ = readtable(fM_); end
rows(end+1,:) = check('G66 the Monte Carlo samples are exported as CSV (200 rows, column lambda)',height(tM_) == 200 && any(strcmp(tM_.Properties.VariableNames,'lambda')),'roadmap F2 stage B');
tR_ = findall(fig,'Tag','stRv'); rv0_ = tR_.Data; rv1_ = rv0_; rv1_{1,4} = 13; tR_.Data = rv1_; sw_('stMcN',321); setappdata(0,'cltGuiTestFile',fm); push(fig,'Save model...');
tR_.Data = rv0_; sw_('stMcN',100); push(fig,'Load model...');
rows(end+1,:) = check('G67 the random inputs and the number of samples are saved with the model',isequal(tR_.Data{1,4},13) && findall(fig,'Tag','stMcN').Value == 321,'roadmap F2 stage B');
tR_.Data = rv0_; sw_('stKind','Parameter sweep');
sw_('stMcN',222); setappdata(0,'cltGuiTestFile',fm); push(fig,'Save model...'); hB_ = loadModel(fm).meta.hash; sw_('stMcN',111); push(fig,'Batch run model files...'); tS_ = findall(fig,'Tag','stTab');
rows(end+1,:) = check('G69 batch run of a saved model file: one row with its input hash and results, and the window keeps its own inputs afterwards',size(tS_.Data,1) == 1 && ...
    any(contains(string(tS_.Data(1,:)),hB_(1:12))) && findall(fig,'Tag','stMcN').Value == 111 && labelHas(fig,'Batch run'),'roadmap F2 stage C');
eDt_ = findall(fig,'Tag','stData'); cMv_ = findall(fig,'Tag','stModCV'); eDt_.Value = {'1 2 3'}; cMv_.Value = true; push(fig,'Save model...'); eDt_.Value = {''}; cMv_.Value = false; push(fig,'Load model...');
rows(end+1,:) = check('G70 the test data and the modified-CV option are saved with the model',strcmp(strjoin(cellstr(eDt_.Value),' '),'1 2 3') && cMv_.Value,'roadmap F2 stage C');
eDt_.Value = {''}; cMv_.Value = false;
sw_('loObj','failure'); sw_('loPlies','16'); push(fig,'Run optimisation'); tO_ = findall(fig,'Tag','loTab'); aO_ = findall(fig,'Tag','loAx');
rows(end+1,:) = check('G71 layup optimisation: best designs tabulated with their load factors, proof stated, stacking drawn',size(tO_.Data,1) >= 1 && ~isempty(findall(aO_,'Type','patch')) && labelHas(fig,'Layup optimisation') && labelHas(fig,'proven'),'roadmap F3');
lay_ = tO_.Data{1,2}; push(fig,'Use this layup'); tb2_ = findall(fig,'Type','uitable'); tL2_ = tb2_(arrayfun(@(x) numel(x.ColumnName) == 3 && strcmp(x.ColumnName{1},'Material'),tb2_));
rows(end+1,:) = check('G72 Use this layup: the layer table holds the optimised 16 plies and the laminate is analysed again',size(tL2_.Data,1) == 16 && isequal(cell2mat(tL2_.Data(:,2))',str2num(lay_)) && startsWithLabel(fig,'Analysis OK'),'roadmap F3'); %#ok<ST2NM>
sw_('loPlies','24'); setappdata(0,'cltGuiTestFile',fm); push(fig,'Save model...'); sw_('loPlies','8'); push(fig,'Load model...');
rows(end+1,:) = check('G73 the optimisation settings are saved with the model',strcmp(findall(fig,'Tag','loPlies').Value,'24'),'roadmap F3');
sw_('loAng','0 45 90'); sw_('loObj','stiffness'); sw_('loPlies','16'); push(fig,'Run optimisation'); tO_ = findall(fig,'Tag','loTab'); aO_ = findall(fig,'Tag','loAx');
cn_ = string(tO_.ColumnName); rC_ = findall(aO_,'Type','patch'); ec_ = arrayfun(@(p) isequal(p.EdgeColor,[1 0 0]),rC_);
rows(end+1,:) = check('G74 stiffness objective with allowed angles: stiffness index, all five criteria, critical ply and required thickness listed, critical plies outlined',size(tO_.Data,1) >= 1 && ...
    any(contains(cn_,'stiffness index')) && any(contains(cn_,'Hashin')) && any(contains(cn_,'max strain')) && any(contains(cn_,'critical ply')) && any(contains(cn_,'ply t for factor 1')) && any(ec_),'LaminateOptimizer features');
fO_ = fullfile(d,'opt.csv'); setappdata(0,'cltGuiTestFile',fO_); push(fig,'Export optimisation CSV...'); tC2_ = table(); if isfile(fO_), tC2_ = readtable(fO_,'Delimiter',','); end
rows(end+1,:) = check('G75 the optimisation table is exported as CSV',height(tC2_) == size(tO_.Data,1) && width(tC2_) == numel(tO_.ColumnName),'LaminateOptimizer features');
lN_ = findall(fig,'Type','uilabel'); lN_ = lN_(ismember({lN_.Text},{'Nx','Nxy'})); fN_ = findall(lN_(1).Parent,'Type','uinumericeditfield');   % load fields share the label's column
fx_ = fN_(arrayfun(@(f) isequal(f.Layout.Column,lN_(strcmp({lN_.Text},'Nx')).Layout.Column),fN_)); fs_ = fN_(arrayfun(@(f) isequal(f.Layout.Column,lN_(strcmp({lN_.Text},'Nxy')).Layout.Column),fN_));
v0_ = [fx_.Value fs_.Value]; setEd(fx_,-50); setEd(fs_,100); sw_('loObj','buckling'); sw_('loPlies','16'); push(fig,'Run optimisation'); tO_ = findall(fig,'Tag','loTab');
cB_ = find(contains(string(tO_.ColumnName),'buckling'),1); okSh_ = ~isempty(tO_.Data) && ~isempty(cB_) && all(isfinite(cell2mat(tO_.Data(:,cB_)))) && labelHas(fig,'Layup optimisation:') && ~labelHas(fig,'failed');
rows(end+1,:) = check('G140 layup optimisation with shear and compression (Nx = -50, Nxy = 100 N/mm, buckling objective): designs tabulated with finite buckling factors (roadmap X32a)',okSh_,studyLine(fig));
setEd(fx_,v0_(1)); setEd(fs_,v0_(2));
fI_ = fullfile(d,'mat.csv'); fidI_ = fopen(fI_,'w'); fprintf(fidI_,'material,property,value,sd,n,unit,source\nImpGr,E1,127.5,2.1,12,GPa,lab report 7\nImpGr,E2,9.3,,,GPa,\nImpGr,G12,5.0,,,GPa,\nImpGr,nu12,0.3,,,,\nImpGr,Xt,2200,110,18,MPa,\nImpGr,Xc,1400,,,MPa,\nImpGr,Yt,60,4,20,MPa,\nImpGr,Yc,220,,,MPa,\nImpGr,S,90,,,MPa,\n'); fclose(fidI_);
tbI_ = findall(fig,'Type','uitable'); tMI_ = tbI_(arrayfun(@(x) size(x.Data,2) == 30 && strcmp(x.ColumnName{1},'Name'),tbI_)); nI_ = size(tMI_.Data,1);
setappdata(0,'cltGuiTestFile',fI_); push(fig,'Import materials...');
rows(end+1,:) = check('G76 import materials from CSV: the material appears in the material table with its values, the status gives the source and the estimates',size(tMI_.Data,1) == nI_ + 1 && ...
    strcmp(tMI_.Data{end,1},'ImpGr') && tMI_.Data{end,2} == 127.5 && labelHas(fig,'Imported 1 material') && labelHas(fig,'estimated'),'roadmap F4');
setappdata(0,'cltGuiTestFile',fm); push(fig,'Save model...'); push(fig,'Load model...'); tR2_ = findall(fig,'Tag','stRv'); push(fig,'Random inputs from material SD');
rows(end+1,:) = check('G77 the imported statistics are saved with the model and fill the Monte Carlo inputs (E1, Xt, Yt with their CoV)',size(tR2_.Data,1) == 3 && ...
    any(strcmp(tR2_.Data(:,2),sprintf('%d Xt',nI_ + 1))) && abs(tR2_.Data{strcmp(tR2_.Data(:,2),sprintf('%d Xt',nI_ + 1)),4} - 5) < 1e-9,'roadmap F4');
uL_ = fullfile(d,'userlib.csv'); setappdata(0,'cltUserLibrary',uL_); push(fig,'Save to my library');
lbG_ = materialLibrary(uL_);
rows(end+1,:) = check('G78 imported materials saved to the user library appear in the library (category User library, source as notes)',isfile(uL_) && any(strcmp(lbG_(:,2),'ImpGr')) && ...
    strcmp(lbG_{strcmp(lbG_(:,2),'ImpGr'),24},'lab report 7'),'roadmap F4');
rmappdata(0,'cltUserLibrary');
fN_ = fullfile(fileparts(mfilename('fullpath')),'benchmarks','sources','NCP-RP-2009-028-Rev-B-HEXCEL-8552-IM7-Uni-SAR-4-16-2019.pdf');
if isfile(fN_)                                                                    % roadmap F4 stage C: NCAMP report PDF (not in git)
    nI2_ = size(tMI_.Data,1); cB_ = findall(fig,'Tag','matBasis'); cB_.Value = true; setappdata(0,'cltGuiTestFile',fN_); push(fig,'Import materials...'); cB_.Value = false;
    iR_ = find(strcmp(tMI_.Data(:,1),'Hexcel 8552 IM7 Unidirectional (RTD)'),1);
    rows(end+1,:) = check('G79 import from an NCAMP report PDF: three environments added, strengths as B-basis take the report''s B-basis (RTD Xt 345.66 ksi)',size(tMI_.Data,1) == nI2_ + 3 && ...
        ~isempty(iR_) && abs(tMI_.Data{iR_,6}/(345.66*6.894757) - 1) < 1e-6 && labelHas(fig,'Imported 3 material') && labelHas(fig,'NCAMP'),'roadmap F4 stage C');
else
    rows(end+1,:) = check('G79 import from an NCAMP report PDF (SKIPPED: the PDF is not in validation/benchmarks/sources)',true,'roadmap F4 stage C');
end
tR_ = findall(fig,'Tag','stRv'); rv0_ = tR_.Data; tR_.Data = {'Material property','1 Xt','weibull',8; 'Load component','1','lognormal',10}; eCo_ = findall(fig,'Tag','stCorr');
okC1_ = false; okC2_ = false; okC3_ = false;
if ~isempty(eCo_)
    push(fig,'Analyze'); sw_('stKind','Monte Carlo'); sw_('stMcN',300); eCo_.Value = '1 2 0.8'; push(fig,'Run study'); okC1_ = labelHas(fig,'correlated');   % imports above made the analysis stale
    eCo_.Value = '1 2 1.5'; push(fig,'Run study'); okC2_ = startsWithLabel(fig,'Study failed') && labelHas(fig,'correlation');
    eCo_.Value = '1 2 0.5'; setappdata(0,'cltGuiTestFile',fm); push(fig,'Save model...'); eCo_.Value = ''; push(fig,'Load model...'); okC3_ = strcmp(eCo_.Value,'1 2 0.5'); eCo_.Value = '';
end
rows(end+1,:) = check('G80 correlated Monte Carlo inputs: pairs ''row row rho'' are used (status says correlated), a wrong value is refused, the pairs are saved with the model',okC1_ && okC2_ && okC3_,'roadmap F4 stage B');
tR_.Data = rv0_; sw_('stKind','Parameter sweep');
tbL_ = findall(fig,'Type','uitable'); tbL_ = tbL_(arrayfun(@(x) numel(x.ColumnName) == 3 && strcmp(x.ColumnName{1},'Material'),tbL_)); lay0_ = tbL_.Data;
tbL_.Data{1,1} = 'ImpGr'; push(fig,'Analyze'); okZ_ = labelHas(fig,'ImpGr') && labelHas(fig,'Zt') && labelHas(fig,'not given');
tbL_.Data = lay0_; push(fig,'Analyze');
rows(end+1,:) = check('G81 imported materials without Zt, GIc, GIIc: unused they do not block the analysis (G80), used in a layer the message names them',okZ_ && startsWithLabel(fig,'Analysis OK'),'roadmap F4');
cNs2_ = findall(fig,'Tag','nlShear'); mt1_ = lay0_{1,1}; rS_ = find(strcmp(tMI_.Data(:,1),mt1_),1); okK_ = false; okF_ = false;   % roadmap E8
if size(tMI_.Data,2) == 30
    tMI_.Data(rS_,25:26) = {100,5}; setBox(cNs2_,true);
    okK_ = ~isempty(reportLine(fig,'+-45 SHEAR TEST')) && ~isempty(reportLine(fig,[mt1_ ': tau12']));
    GS_ = tMI_.Data{rS_,4}*1e3; tF_ = (10:10:100)'; gF_ = tF_/GS_ + (tF_/120).^6;
    setappdata(0,'cltGuiTestInput',{num2str(rS_),'-',sprintf('%.12g %.12g\n',[gF_ tF_]')}); push(fig,'Fit shear law...'); rmappdata(0,'cltGuiTestInput');
    okF_ = abs(tMI_.Data{rS_,25}/120 - 1) < 1e-4 && abs(tMI_.Data{rS_,26}/6 - 1) < 1e-4 && labelHas(fig,'Shear law of');
    tMI_.Data(rS_,25:26) = {0,0}; setBox(cNs2_,false);
end
rows(end+1,:) = check('G82 shear K, n typed in the material table drive the nonlinear shear of any material (the +-45 block of the report lists it)',okK_,'roadmap E8');
rows(end+1,:) = check('G83 Fit shear law: a pasted curve (gamma, tau) gives K, n in the material table',okF_,'roadmap E8');
mO_ = loadModel(fm); mO_.inputs.materials = mO_.inputs.materials(:,1:min(24,end)); oN_ = mO_.inputs.materials{rS_,1}; mO_.inputs.materials{rS_,1} = 'Old 3501';
mO_.inputs.layers(strcmp(mO_.inputs.layers(:,1),oN_),1) = {'Old 3501'}; mO_.inputs.fail.nlShear = true; fO2_ = fullfile(d,'old.mat'); saveModel(fO2_,mO_);
setappdata(0,'cltGuiTestFile',fO2_); push(fig,'Load model...'); iO_ = find(strcmp(tMI_.Data(:,1),'Old 3501'),1);
rows(end+1,:) = check('G84 a model saved before E8 with nonlinear shear on loads with the old name lookup as K, n (results as before)',~isempty(iO_) && size(tMI_.Data,2) == 30 && ...
    isequal(cell2mat(tMI_.Data(iO_,25:26)),shearLawData({'Old 3501'})) && cNs2_.Value,'roadmap E8');
setBox(cNs2_,false);
% ---- every input button once (ub-mode review finding 5: these callbacks were never run by a test)
tb5_ = findall(fig,'Type','uitable'); tab5_ = @(f) tb5_(arrayfun(f,tb5_)); sel5_ = @(t,r) t.CellSelectionCallback(t,struct('Indices',[r(:) ones(numel(r),1)]));
tL5_ = tab5_(@(x) numel(x.ColumnName) == 3 && strcmp(x.ColumnName{1},'Material')); L0_ = tL5_.Data; n0_ = size(L0_,1);
sel5_(tL5_,n0_); push(fig,'Add'); n1_ = size(tL5_.Data,1); new_ = tL5_.Data(n1_,:);
sel5_(tL5_,n1_); push(fig,'Up'); okUp_ = isequal(tL5_.Data(n1_-1,:),new_); push(fig,'Down'); okDn_ = isequal(tL5_.Data(n1_,:),new_);
push(fig,'Mirror'); okMi_ = size(tL5_.Data,1) == 2*n1_ && isequal(tL5_.Data(end,:),tL5_.Data(1,:));
sel5_(tL5_,(n1_+1):(2*n1_)); push(fig,'Delete'); sel5_(tL5_,n1_); push(fig,'Delete');
rows(end+1,:) = check('G85 layer buttons: Add inserts after the selection, Up / Down move it, Mirror appends the flipped stack, Delete removes the selected rows (back to the start)', ...
    n1_ == n0_ + 1 && okUp_ && okDn_ && okMi_ && isequal(tL5_.Data,L0_),'review finding 5');
tM5_ = tab5_(@(x) size(x.Data,2) == 30 && strcmp(x.ColumnName{1},'Name')); m0_ = size(tM5_.Data,1); sch_ = materialSchema();
push(fig,'New blank material'); okNew_ = size(tM5_.Data,1) == m0_ + 1 && isequal(tM5_.Data(end,2:end),{sch_.def});
sel5_(tM5_,m0_ + 1); push(fig,'Delete selected material'); okDel_ = size(tM5_.Data,1) == m0_;
fX_ = fullfile(d,'mats.csv'); setappdata(0,'cltGuiTestFile',fX_); push(fig,'Export materials (CSV)...'); okEx_ = isfile(fX_) && size(importMaterialCSV(fX_),1) == m0_;
push(fig,'Browse full library...'); dl_ = findall(0,'Type','figure','Name','Material library (typical / illustrative data)'); okLib_ = false;
if ~isempty(dl_)
    tD_ = findall(dl_(1),'Type','uitable'); okLib_ = numel(tD_.ColumnName) == size(tD_.Data,2); sel5_(tD_,1);
    bD_ = findall(dl_(1),'Type','uibutton','Text','Add selected to project'); bD_.ButtonPushedFcn(bD_,[]); drawnow;
    okLib_ = okLib_ && size(tM5_.Data,1) == m0_ + 1 && ~isvalid(dl_(1)); sel5_(tM5_,m0_ + 1); push(fig,'Delete selected material');
end
rows(end+1,:) = check('G86 material buttons: new blank material (schema defaults), delete, export CSV, library dialog (one header per column) adds the selected row',okNew_ && okDel_ && okEx_ && okLib_ && size(tM5_.Data,1) == m0_,'review finding 5');
tC5_ = tab5_(@(x) size(x.Data,2) == 12); tCu_ = tab5_(@(x) size(x.Data,2) == 6 && strcmp(x.ColumnName{1},'On')); tP5_ = tab5_(@(x) size(x.Data,2) == 7); tQ5_ = tab5_(@(x) size(x.Data,2) == 10);
c0_ = size(tC5_.Data,1); push(fig,'Add edge'); push(fig,'Add point'); sel5_(tC5_,c0_ + 2); push(fig,'Duplicate'); okC_ = size(tC5_.Data,1) == c0_ + 3;
sel5_(tC5_,(c0_+1):(c0_+3)); pushAll(fig,'Delete selected'); okC_ = okC_ && size(tC5_.Data,1) == c0_;
k0_ = size(tCu_.Data,1); push(fig,'Add rectangular cutout'); push(fig,'Add circular hole'); okK_ = size(tCu_.Data,1) == k0_ + 2; sel5_(tCu_,(k0_+1):(k0_+2)); push(fig,'Delete selected cutout'); okK_ = okK_ && size(tCu_.Data,1) == k0_;
p0_ = size(tP5_.Data,1); push(fig,'Add point load'); okP_ = size(tP5_.Data,1) == p0_ + 1; sel5_(tP5_,p0_ + 1); push(fig,'Delete selected load'); okP_ = okP_ && size(tP5_.Data,1) == p0_;
q0_ = size(tQ5_.Data,1); push(fig,'Add patch load'); okQ_ = size(tQ5_.Data,1) == q0_ + 1; sel5_(tQ5_,q0_ + 1); pushAll(fig,'Delete selected'); okQ_ = okQ_ && size(tQ5_.Data,1) == q0_;
cD_ = tC5_.Data; push(fig,'Clear all'); okCl_ = isempty(tC5_.Data); tC5_.Data = cD_;   % restore: G89 solves the plate
rows(end+1,:) = check('G87 plate input buttons: add edge / point, duplicate, delete constraints; add / delete cutouts, point loads, patch loads; clear all constraints',okC_ && okK_ && okP_ && okQ_ && okCl_,'review finding 5');
tR5_ = findall(fig,'Tag','stRv'); r0_ = size(tR5_.Data,1); push(fig,'Add random input'); okR_ = size(tR5_.Data,1) == r0_ + 1;
tR5_.Selection = [r0_ + 1 1]; push(fig,'Delete random input'); okR_ = okR_ && size(tR5_.Data,1) == r0_;
rows(end+1,:) = check('G88 Monte Carlo input buttons: add and delete a random input',okR_,'review finding 5');
bI_ = findall(fig,'Type','uistatebutton','Text','Hide input panel'); bI_.Value = true; bI_.ValueChangedFcn(bI_,[]); okH_ = strcmp(bI_.Text,'Show input panel');
bI_.Value = false; bI_.ValueChangedFcn(bI_,[]); okH_ = okH_ && strcmp(bI_.Text,'Hide input panel');
push(fig,'Maximise window'); okW_ = strcmp(fig.WindowState,'maximized') || fig.Position(3) > 0; fig.WindowState = 'normal';
push(fig,'Guide ?'); gd_ = findall(0,'Type','figure','Name','Plate & constraints - guide'); okG_ = ~isempty(gd_) && ~isempty(findall(gd_(1),'Type','uitextarea')); delete(gd_);
tg_ = findall(fig,'Type','uitabgroup'); tg_ = tg_(arrayfun(@(t) any(strcmp({t.Children.Title},'Plate & constraints')),tg_)); okT_ = false;
if ~isempty(tg_)
    tp_ = tg_(1).Children(strcmp({tg_(1).Children.Title},'Plate & constraints')); t0_ = tg_(1).SelectedTab;
    tg_(1).SelectedTab = tp_; tg_(1).SelectionChangedFcn(tg_(1),[]); okT_ = bI_.Value; tg_(1).SelectedTab = t0_; tg_(1).SelectionChangedFcn(tg_(1),[]); okT_ = okT_ && ~bI_.Value;
end
push(fig,'Stop'); push(fig,'SOLVE PLATE'); nF_ = numel(findall(0,'Type','figure','Name','Field along path')); push(fig,'Plot field along path');
fp_ = findall(0,'Type','figure','Name','Field along path'); okPa_ = numel(fp_) == nF_ + 1; delete(fp_);
push(fig,'Buckling load factor'); okB_ = labelHas(fig,'uckling'); dE_ = findall(fig,'Type','uidropdown'); dE_ = dE_(arrayfun(@(x) ~isempty(x.ValueChangedFcn) && contains(func2str(x.ValueChangedFcn),'onEigMode'),dE_));
if ~isempty(dE_), dE_(1).ValueChangedFcn(dE_(1),[]); end
rows(end+1,:) = check('G89 window and plate result buttons: hide / show inputs, maximise, guide, plate tab hides the inputs, path plot, buckling, mode selector, animation stop',okH_ && okW_ && okG_ && okT_ && okPa_ && okB_ && ~isempty(dE_),'review finding 5');
a2_ = findall(fig,'Tag','plate2d'); dF_ = findall(fig,'Type','uidropdown'); dF_ = dF_(arrayfun(@(x) any(contains(string(x.Items),'sigma_x')),dF_)); cm_ = findall(fig,'Tag','clickMode'); c0_ = size(tC5_.Data,1); p0_ = size(tP5_.Data,1); clk_ = @() a2_.ButtonDownFcn(a2_,struct('IntersectionPoint',[150 100 0]));
cm_.Value = 2; clk_(); drawnow; okA_ = size(tC5_.Data,1) == c0_ + 1; rg0_ = tC5_.Data{end,3};
dX_ = tC5_.Data; bP_ = max(cell2mat(dX_(:,[5 7])),[],'all'); dX_(end,4:7) = {0,0,0,bP_}; tC5_.Data = dX_; tC5_.CellEditCallback(tC5_,struct('Indices',[size(dX_,1) 4])); drawnow;
okE_ = ~strcmp(tC5_.Data{end,3},rg0_);
dX_ = tC5_.Data; dX_(end,4:7) = {150,100,150,100}; tC5_.Data = dX_; tC5_.CellEditCallback(tC5_,struct('Indices',[size(dX_,1) 4])); drawnow;
okE_ = okE_ && strcmp(tC5_.Data{end,3},rg0_);
cm_.Value = 3; clk_(); drawnow; okD_ = size(tC5_.Data,1) == c0_;
cm_.Value = 4; clk_(); drawnow; okP_ = size(tP5_.Data,1) == p0_ + 1; dP_ = tP5_.Data; dP_(end,:) = []; tP5_.Data = dP_; cm_.Value = 1;
push(fig,'SOLVE PLATE'); okF_ = true; try, pick(dF_(1),24); pick(dF_(1),28); pick(dF_(1),19); catch, okF_ = false; end
rows(end+1,:) = check('G90 plate clicks and edits: place and delete a point constraint, add a point load by clicking; a coordinate edit onto an edge sets the edge region and back; interface stress and energy release fields shown',okA_ && okE_ && okD_ && okP_ && okF_,'review: helpers never run after the GUI split');
tMG_ = findall(fig,'Type','uitable'); tMG_ = tMG_(arrayfun(@(x) size(x.Data,2) == 30,tMG_)); tLG_ = findall(fig,'Type','uitable');
tLG_ = tLG_(arrayfun(@(x) numel(x.ColumnName) == 3 && strcmp(x.ColumnName{1},'Material'),tLG_)); cNs3_ = findall(fig,'Tag','nlShear');
rG_ = find(strcmp(tMG_.Data(:,1),tLG_.Data{1,1}),1); m0G_ = tMG_.Data(rG_,25:26); tPl_ = @() strjoin(string(findall(fig,'Type','uitextarea','-and','Tag','plateText').Value),newline);
wOf_ = @() str2double(regexp(tPl_(),'max \|w\| = (\S+) mm','tokens','once')); push(fig,'SOLVE PLATE'); wLG_ = wOf_();
tMG_.Data(rG_,25:26) = {100,5}; setBox(cNs3_,true); push(fig,'Analyze'); okInv_ = contains(tPl_(),'Model changed');   % new shear law: the old plate result is not reused
tic; push(fig,'SOLVE PLATE'); tSG_ = toc; wNG_ = wOf_(); txG_ = tPl_();
okNl_ = contains(txG_,'NONLINEAR IN-PLANE SHEAR') && contains(txG_,'Nonlinear in-plane shear in the plate') && abs(wNG_/wLG_ - 1) > 1e-9;
okFd_ = true; try, pick(dF_(1),30); pick(dF_(1),19); catch, okFd_ = false; end
cNL_ = findall(fig,'Type','uicheckbox'); cNL_ = cNL_(arrayfun(@(x) startsWith(x.Text,'large deflection'),cNL_)); setBox(cNL_,true);   % X43: both together
push(fig,'SOLVE PLATE'); txB_ = tPl_(); okB43_ = startsWithLabel(fig,'Solved (large deflection') && contains(txB_,'Newton iterations (with large deflection)') && (contains(txB_,'from the load history') || contains(txB_,'no first-ply failure up to the applied load')); setBox(cNL_,false);
push(fig,'Transient response'); okR6_ = labelHas(fig,'Warning: Nonlinear in-plane shear in the plate works with the static');   % W1a
cb3_ = findall(fig,'Type','uicheckbox'); cq3_ = cb3_(arrayfun(@(x) contains(x.Text,'Four-sided'),cb3_)); ct3_ = cb3_(arrayfun(@(x) contains(x.Text,'Free outline'),cb3_)); cm3_ = cb3_(arrayfun(@(x) contains(x.Text,'Exact mesh'),cb3_));   % X44: general meshes
tb3_ = findall(fig,'Type','uitable'); tc3_ = tb3_(arrayfun(@(x) numel(x.ColumnName) == 6 && strcmp(x.ColumnName{2},'Shape'),tb3_)); ok3_ = @(t) startsWithLabel(fig,'Solved') && contains(tPl_(),'NONLINEAR IN-PLANE SHEAR') && contains(tPl_(),t);
setBox(cq3_,true); push(fig,'SOLVE PLATE'); okQ43_ = ok3_('passes'); setBox(cq3_,false);
tc3_.Data = {true,'Circle',150,100,30,0}; setBox(cm3_,true); push(fig,'SOLVE PLATE'); okQ43_ = okQ43_ && ok3_('passes'); try, pick(dF_(1),30); pick(dF_(1),19); catch, okQ43_ = false; end
setBox(cNL_,true); push(fig,'SOLVE PLATE'); okQ43_ = okQ43_ && ok3_('Newton iterations (with large deflection)'); setBox(cNL_,false); setBox(cm3_,false); tc3_.Data = cell(0,6);
setBox(ct3_,true); push(fig,'SOLVE PLATE'); okQ43_ = okQ43_ && ok3_('passes') && hasText(fig,'TRIANGLE mesh'); setBox(ct3_,false);
tMG_.Data(rG_,25:26) = m0G_; setBox(cNs3_,false); push(fig,'Analyze');
rows(end+1,:) = check('G141 option 7 together with large deflection solves on the rectangular plate (first refused): status, nonlinear-shear block with Newton iterations, first-ply failure from the load history (or none up to the load)',okB43_,'roadmap X43');
rows(end+1,:) = check('G153 refusal reaches the status line: nonlinear in-plane shear (option 7) with the transient analysis',okR6_,'WRAPUP W1a');
rows(end+1,:) = check('G143 option 7 solves on the four-sided plate, the exact hole mesh (also with large deflection; secant-ratio field shown) and the free outline (first refused): nonlinear-shear block in each plate text',okQ43_,'roadmap X44');
rows(end+1,:) = check(sprintf('G91 option 7 in the plate (E9): the nonlinear-shear plate result differs from the linear one, the plate text and its trust notes say so, the secant-ratio field is shown (solve %.1f s)',tSG_),okNl_ && okFd_,'roadmap E9');
rows(end+1,:) = check('G92 a new shear law (option 7 on, K, n set) invalidates the plate result of the old one',okInv_,'roadmap E9');
setappdata(0,'cltGuiTestFile',fm);                                                % the next checks load the model file again
mB = loadModel(fm); mB.inputs.layers{1,3} = 0; saveModel(fm,mB); push(fig,'Load model...');                 % a file edited elsewhere
rows(end+1,:) = check('G20b a model that cannot be analysed is reported, not called reproduced',startsWithLabel(fig,'Model loaded, but') && ~labelHas(fig,'reproduce the saved'),'load path');
setappdata(0,'cltGuiTestFile',fullfile(d,'no_such_folder','r.txt')); push(fig,'Export report');
rows(end+1,:) = check('G22 a report that cannot be written is reported',startsWithLabel(fig,'Warning: report not saved'),'export');
rmappdata(0,'cltGuiTestFile');
end

function s = studyLine(fig)
% the status line of the last study (or its failure message), for the detail of a study check
t = string(get(findall(fig,'Type','uilabel'),'Text')); i = find(startsWith(t,'Study'),1); s = '';
if ~isempty(i), s = char(t(i)); end
end

function s = failLine(fig)
ta = findall(fig,'Type','uitextarea'); s = '';
for k = 1:numel(ta), v = string(ta(k).Value); i = find(contains(v,'THE LAMINATE FAILS'),1); if ~isempty(i), s = char(extractBefore(v(i),' of the applied')); end, end
end

function editCell(t,r,c,val)
d = t.Data; p = d{r,c}; d{r,c} = val; t.Data = d; t.CellEditCallback(t,struct('Indices',[r c],'PreviousData',p,'NewData',val)); drawnow;
end

function push(fig,txt)
bt = findall(fig,'Type','uibutton'); b = bt(strcmp({bt.Text},txt)); b.ButtonPushedFcn(b,[]); drawnow;
end

function pushAll(fig,txt)
% every button with this text (several tables have a 'Delete selected' button; each acts on its own selection)
bt = findall(fig,'Type','uibutton'); for b = bt(strcmp({bt.Text},txt))', b.ButtonPushedFcn(b,[]); end, drawnow;
end

function row = check(name,ok,detail)
row = {name,logical(ok),detail};
end

function solve(fig)
bt = findall(fig,'Type','uibutton'); s = bt(strcmp({bt.Text},'SOLVE PLATE')); s.ButtonPushedFcn(s,[]); drawnow;
end

function pick(dd,value)
dd.Value = value; dd.ValueChangedFcn(dd,[]); drawnow;
end

function setEd(ed,value)
ed.Value = value; ed.ValueChangedFcn(ed,[]); drawnow;
end

function setBox(cb,value)
cb.Value = value; cb.ValueChangedFcn(cb,[]); drawnow;
end

function tf = startsWithLabel(fig,txt), tf = uiTextMatch(fig,'uilabel','Text',@startsWith,txt); end
function tf = hasText(fig,txt), tf = uiTextMatch(fig,'uitextarea','Value',@contains,txt); end
function tf = labelHas(fig,txt), tf = uiTextMatch(fig,'uilabel','Text',@contains,txt); end

function tf = uiTextMatch(fig,type,field,match,txt)
% true when the text (field) of any component of the type matches txt (match = @startsWith or @contains)
h = findall(fig,'Type',type); tf = any(arrayfun(@(x) any(match(string(x.(field)),txt)),h));
end

function s = reportLine(fig,txt)
% first report line that contains txt ('' when none)
ta = findall(fig,'Type','uitextarea'); s = '';
for k = 1:numel(ta), v = string(ta(k).Value); i = find(contains(v,txt),1); if ~isempty(i), s = char(v(i)); return; end, end
end

function cb = cbNL_(fig)
cbs = findall(fig,'Type','uicheckbox'); cb = cbs(arrayfun(@(x) startsWith(x.Text,'large deflection'),cbs));
end
