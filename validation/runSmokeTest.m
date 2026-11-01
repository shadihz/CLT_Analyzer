function out = runSmokeTest(mode)
% RUNSMOKETEST  headless smoke test of every example + golden-result regression (no GUI).
%   runSmokeTest             run everything; compare with validation/golden/golden_smoke.csv when it exists
%   runSmokeTest('record')   run everything and (over)write the golden file. Do this ONLY on a build whose
%                            runValidation passes completely, and again after an INTENDED physics change.
%   out = runSmokeTest;      also returns the table (Name, Pass, Detail); without an output argument nothing extra is echoed.
% Part 1: every entry of exampleLibrary goes through cltAnalyze, failAll (6 criteria), classifyLaminate, buildReport and
%         failEnvelope; results must be finite and the report non-empty.
% Part 2: three representative examples go through the plate solver (static + recovery, modal, buckling) on a coarse mesh.
% Part 3: key numbers of both parts are compared with the golden file (relative tolerance 1e-6): a silent change of any
%         result is reported. The golden values are a regression reference, NOT proof of correctness (runValidation is).
% Module: validation (public)
if nargin < 1, mode = 'check'; end
root = fileparts(fileparts(mfilename('fullpath'))); addpath(genpath(root));
gfile = fullfile(root,'validation','golden','golden_smoke.csv'); tol = 1e-6;
ex = exampleLibrary(); nEx = numel(ex); mn = metricNames();
rows = cell(0,3); gk = strings(0,1); gt = strings(0,1); gv = zeros(0,1);

%% part 1: all examples
for k = 1:nEx
    e = ex{k}; v = []; prob = '';
    try
        [v,prob] = exampleMetrics(e);
    catch ME
        prob = ['ERROR: ' ME.message];
    end
    rows(end+1,:) = {sprintf('Example %02d: %s',k,e.title), isempty(prob), ternary(isempty(prob),'ok',prob)}; %#ok<AGROW>
    for j = 1:numel(v)
        gk(end+1,1) = sprintf('E%02d|%s',k,mn{j}); gt(end+1,1) = string(e.title); gv(end+1,1) = v(j); %#ok<AGROW>
    end
end

%% part 2: plate solver on three representative examples
titles = cellfun(@(c) c.title,ex,'UniformOutput',false);
sel = {'Quasi-isotropic [0/45/-45/90]s - tension','Wing skin','GLARE-3'}; pn = {'wmax','sgxmax','f1','lambda1'};
for s = 1:numel(sel)
    k = find(contains(titles,sel{s}),1); v = []; prob = '';
    if isempty(k)
        prob = 'example not found in exampleLibrary';
    else
        try
            [v,prob] = plateMetrics(ex{k});
        catch ME
            prob = ['ERROR: ' ME.message];
        end
    end
    rows(end+1,:) = {sprintf('Plate  %02d: %s',s,sel{s}), isempty(prob), ternary(isempty(prob),'ok',prob)}; %#ok<AGROW>
    for j = 1:numel(v)
        gk(end+1,1) = sprintf('P%02d|%s',k,pn{j}); gt(end+1,1) = string(titles{k}); gv(end+1,1) = v(j); %#ok<AGROW>
    end
end

%% part 3: golden results
if strcmpi(mode,'record')
    if ~isfolder(fileparts(gfile)), mkdir(fileparts(gfile)); end
    writetable(table(gk,gt,gv,'VariableNames',{'Key','Title','Value'}),gfile);
    rows(end+1,:) = {'Golden regression', true, sprintf('RECORDED %d values in %s',numel(gv),gfile)};
elseif isfile(gfile)
    G = readtable(gfile,'TextType','string'); bad = {}; dev = 0;
    for i = 1:numel(gv)
        j = find(G.Key == gk(i),1);
        if isempty(j), bad{end+1} = sprintf('%s: not in golden file',gk(i)); continue; end %#ok<AGROW>
        if G.Title(j) ~= gt(i), bad{end+1} = sprintf('%s: example list changed',gk(i)); continue; end %#ok<AGROW>
        d = abs(gv(i) - G.Value(j))/max(abs(G.Value(j)),1e-12); dev = max(dev,d);
        if d > tol, bad{end+1} = sprintf('%s: golden %.8g, now %.8g',gk(i),G.Value(j),gv(i)); end %#ok<AGROW>
    end
    nMiss = nnz(~ismember(G.Key,gk));
    if nMiss > 0, bad{end+1} = sprintf('%d golden values were not produced now (example failed?)',nMiss); end
    if isempty(bad)
        rows(end+1,:) = {'Golden regression', true, sprintf('%d values equal to the golden file (max deviation %.1e)',numel(gv),dev)};
    else
        rows(end+1,:) = {'Golden regression', false, sprintf('%d difference(s); first: %s',numel(bad),strjoin(bad(1:min(5,end)),' | '))};
    end
else
    rows(end+1,:) = {'Golden regression', true, 'SKIPPED: no golden file yet - run runSmokeTest(''record'') once'};
end

tbl = cell2table(rows,'VariableNames',{'Name','Pass','Detail'}); if nargout > 0, out = tbl; end
fprintf('\n%-95s %s\n','Smoke test','Result');
for k = 1:size(rows,1)
    fprintf('%-95s %s   %s\n',rows{k,1},ternary(rows{k,2},'PASS','FAIL'),ternary(rows{k,2} && strcmp(rows{k,3},'ok'),'',rows{k,3}));
end
fprintf('\n%d of %d smoke checks passed.\n',nnz([rows{:,2}]),size(rows,1));
end

function mn = metricNames()
mn = [{'Ex','Ey','Gxy','nuxy','h','eps0x','eps0y','gam0xy','kapx','kapy','kapxy'}, ...
    arrayfun(@(c) sprintf('minSR_c%d',c),1:6,'UniformOutput',false), ...
    arrayfun(@(c) sprintf('maxFI_c%d',c),1:6,'UniformOutput',false), ...
    arrayfun(@(c) sprintf('maxMech%d',c),1:7,'UniformOutput',false)];
end

function [M,L,H,R] = buildCase(e)
% same data path as the GUI (loadExample + analyze), without the GUI
n = numel(e.ang); nms = e.mats; if ischar(nms), nms = repmat({nms},1,n); end
tt = e.t; if isscalar(tt), tt = repmat(tt,1,n); end
M = libraryMaterial(unique(nms,'stable')); L = makeLaminate(M,nms,e.ang,tt);
H = defaultEnv(); H.on = logical(e.env(1)); H.T = e.env(2); H.Tsf = e.env(3); H.Mc = e.env(4); H.degrade = logical(e.env(5));
R = cltAnalyze(M,L,e.loads(:),0,H);
end

function [v,prob] = exampleMetrics(e)
prob = ''; [M,L,H,R] = buildCase(e); F = defaultFail(4);
R.cls = classifyLaminate(R,L); R.fail = failAll(R,F); Fa = R.fail;   % as in the GUI analyze()
txt = buildReport(R,L,M,e.loads(:));
if isempty(txt), prob = [prob 'empty report; ']; end
[~,~,~,rad] = failEnvelope(M,L,H,F,4);
if any(isnan(rad(:))), prob = [prob 'NaN in failure envelope; ']; end
v = [R.Ex R.Ey R.Gxy R.nuxy R.h R.eps0(:)' R.kap(:)' min(min(Fa.SR,1e6),[],1) max(Fa.FI,[],1) max(Fa.mechPly,[],1)];
if ~all(isfinite(v)), prob = [prob 'non-finite result; ']; end
if ~all(isfinite(R.sigM(:))), prob = [prob 'non-finite ply stresses; ']; end
end

function [v,prob] = plateMetrics(e)
prob = ''; [M,L,~,R] = buildCase(e); a = 100; b = 100; n = 8;
P = ssPlateInput(R,L,a,b,n,n); P.press = [0.01 0 0 a b];
Res = plateSolve(P);
Rec = plateRecover(Res,R,L,defaultFail(4),zeros(6,1));
eq = abs(Res.sumLoad(3) + Res.sumReact(3))/abs(Res.sumLoad(3));
if ~(eq < 1e-6), prob = [prob sprintf('vertical equilibrium error %.1e; ',eq)]; end
Pm = ssPlateInput(R,L,a,b,n,n); Pm.analysis = 'modal'; Pm.nmodes = 3; Pm.stab = false; Pm.I = plateInertia(R,L,M);
Rm = plateSolve(Pm);
Pb = ssPlateInput(R,L,a,b,n,n); Pb.analysis = 'buckle'; Pb.nmodes = 2; Pb.lines = [1 0 0 1 0 0; 2 0 0 -1 0 0];
Rb = plateSolve(Pb);
v = [max(abs(Res.w(:))) max(abs(Rec.sgx(:))) Rm.modal.f(1) Rb.buck.lambda(1)];
if ~all(isfinite(v)), prob = [prob 'non-finite plate result; ']; end
if ~(v(3) > 0), prob = [prob 'first frequency not positive; ']; end
if ~(v(4) > 0), prob = [prob 'buckling load factor not positive; ']; end
end

function P = ssPlateInput(R,L,a,b,nx,ny)
% plate input of plateSolve: simply supported (hard) on all four edges, no loads (same as runValidation)
P.a = a; P.b = b; P.nx = nx; P.ny = ny; P.ABD = R.ABD; P.As = shearStiffness(R,L,5/6);
xy = [0 0 0 b; a 0 a b; 0 0 a 0; 0 b a b]; orient = 'vvhh';
P.cons = struct('x1',{},'y1',{},'x2',{},'y2',{},'dof',{},'row',{});
for k = 1:4
    P.cons(end+1) = struct('x1',xy(k,1),'y1',xy(k,2),'x2',xy(k,3),'y2',xy(k,4), ...
        'dof',typeFlags('Simply supported (hard)',orient(k)),'row',k);
end
P.press = zeros(0,5); P.pts = zeros(0,7); P.ipatch = zeros(0,6); P.lines = zeros(0,6);
P.NM = zeros(6,1); P.stab = true; P.analysis = 'static'; P.nmodes = 3; P.I = [0 0 0];
end
