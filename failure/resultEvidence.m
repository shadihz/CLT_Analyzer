function ev = resultEvidence(R,L,ctx)
% RESULTEVIDENCE  how far each kind of result is backed by data, so that the reports can say when not to trust it.
%   ev = resultEvidence(R,L,ctx)  R, L from cltAnalyze / makeLaminate; ctx (all fields optional): plate true, a, b [mm], large true, notch [d s0 d0 a0 off] [mm, MPa, mm, mm, mm; off optional: distance of the hole centre from the centre line of the plate], contact [mm], biaxial true, rzt true (plate solved with the refined zigzag theory).
%   ev.level  cell array: 'TESTED' compared here with published tests, 'CHECKED' against theory only, 'NOT VALIDATED' no data behind it: do not rely on it, or outside the tested range.
%   ev.text   one line per item;  ev.nBad  number of NOT VALIDATED items;  ev.lines  report block.  Each rule states the range of the data in validation/benchmarks and runValidation.
% Module: failure (public)  |  used by: buildReport, <GUI>, validation
if nargin < 3, ctx = struct(); end
isRz = isfield(ctx,'rzt') && ctx.rzt;                     % plate solved with the refined zigzag theory (roadmap D5)
it = cell(0,2); h = R.h; Me = R.Me; ic = find(Me.Ez(L.mat) > 0); isPl = isfield(ctx,'plate') && ctx.plate;
it(end+1,:) = {'CHECKED','Laminate stiffness (CLT): closed forms; no test comparison needed for elastic constants of given plies.'};
isUD = Me.E1(L.mat) > 1.5*Me.E2(L.mat)./R.H.factor(L.mat);   % per ply, nominal E2: hot plies must not count as unidirectional; stiff-matrix glass has E1/E2 under 3
notUD = any(~isUD(Me.Ez(L.mat) == 0));                        % cores are not plies
if notUD, it(end+1,:) = {'NOT VALIDATED','Ply criteria on metal, fabric or mat plies (E1 <= 1.5 E2): every test was on unidirectional plies. A metal needs its own yield criterion.'};
else, it(end+1,:) = {'TESTED','Ply criteria on single plies: 69 World-Wide Failure Exercise tests, Tsai-Wu mean error 4 to 18 percent, but up to 34 percent too high on single points; other criteria are worse (max stress up to 61 percent).'}; end
it(end+1,:) = {'NOT VALIDATED','First-ply failure of a LAMINATE is not its strength: on WWFE tubes the median was 7 to 20 times below final failure with residual stress, except thick +-55 tubes under external pressure. Do not read it as a laminate failure load.'};
if any(Me.Ez(L.mat) > 0), it(end+1,:) = {'NOT VALIDATED','Progressive damage is not available for sandwich: the ply discount was tested on laminates only.'};
elseif isPl || all(R.loads == 0)                                                  % these reports compute no ultimate load
elseif notUD, it(end+1,:) = {'NOT VALIDATED','Laminate ultimate load (ply discount) with metal, fabric or mat plies: every test was on unidirectional plies, and the crack and fibre states mean nothing in a metal. Do not use it as a limit.'};
elseif any(R.loads(4:6) ~= 0), it(end+1,:) = {'NOT VALIDATED','Laminate ultimate load (ply discount) with bending: every test is a tube under membrane load, and a ply is discounted through its whole thickness. Do not use it as a limit.'};
elseif any(R.loads(1:2) < 0), it(end+1,:) = {'NOT VALIDATED','Laminate ultimate load (ply discount) with compression: on WWFE tubes up to 2.2 times too high, and tube or ply buckling is outside it. Do not use it as a limit.'};
else, it(end+1,:) = {'TESTED','Laminate ultimate load (ply discount), tension: World-Wide Failure Exercise tubes, 3 laminates. Quasi-isotropic carbon about 20 percent mean error; (90/+-30) glass about 30 percent; +-55 glass about 65 percent, up to 10 times too LOW away from the fibre angle, because a cracked matrix carries nothing here.'}; end
if R.H.on, it(end+1,:) = {'NOT VALIDATED','Hygrothermal stress and property degradation: no test comparison found. In the +-55 tube check, adding residual stress moved first-ply failure further from the test.'}; end
if isPl
    S = min(ctx.a,ctx.b)/h;
    if isempty(ic)
        if S < 10 && isRz, it(end+1,:) = {'CHECKED',sprintf('Plate is thick (shorter side / h = %.1f), refined zigzag theory: 2 to 3 percent off the 3-D solution at side / h = 4 to 10 in the benchmarks (closed form; first-order shear theory 11 to 16).',S)};
        elseif S < 10, it(end+1,:) = {'NOT VALIDATED',sprintf('Plate is thick (shorter side / h = %.1f): first-order shear theory was 11 to 16 percent off the 3-D solution at side / h = 4 to 10 in the benchmarks.',S)};
        else, it(end+1,:) = {'CHECKED',sprintf('Plate deflection and in-plane stress: 3-D solutions (Pagano, Zenkour), error under 1 percent above side / h = 50, about 5 percent at 20 (here %.0f).',S)}; end
    end
    if isfield(ctx,'large') && ctx.large, it(end+1,:) = {'CHECKED','Large deflection: exact strip solution only; no plate tests.'}; end
end
if ~isempty(ic)
    m = L.mat(ic(1)); c = sum(L.t(ic)); fc = [1:ic(1)-1 ic(end)+1:numel(L.t)]; tf = sum(L.t(fc))/2; isFoam = Me.cell(m) == 0 && Me.Ez(m) <= 2*Me.E1(m);
    if any(diff(ic(:)) > 1), it(end+1,:) = {'NOT VALIDATED','Several cores: no data for this layout; the check treats each core separately.'}; end
    if ~isFoam, it(end+1,:) = {'NOT VALIDATED',sprintf('Core %s is not a solid foam: the sandwich failure modes were tested on PVC foam and cork only, not on honeycomb or balsa.',Me.name{m})};
    else, it(end+1,:) = {'TESTED','Sandwich core shear and face failure: 28 beams (Steeves and Fleck, glass faces on PVC foam), wrinkling 9 panels (Fagerberg, carbon faces on PVC foam). Other materials are extrapolation.'}; end
    if isPl
        S = min(ctx.a,ctx.b)/h;
        if S >= 4 && isRz, it(end+1,:) = {'CHECKED',sprintf('Sandwich deflection and stresses, refined zigzag theory: 3-D solution, deflection 0.7 percent at side / h = 4, face stress 0.4 percent and core shear 1 percent at 10 (here %.1f).',S)};
        elseif S >= 4, it(end+1,:) = {'CHECKED',sprintf('Sandwich deflection: 3-D solution, under 1 percent at side / h = 10 or more, 3.4 percent at 4 (here %.1f).',S)};
        else, it(end+1,:) = {'NOT VALIDATED',sprintf('Very thick sandwich (side / h = %.1f): below the range of the checks.',S)}; end
        if tf/c > 0.15 && min(ctx.a,ctx.b)/c <= 5, it(end+1,:) = {'NOT VALIDATED','Stubby sandwich with thick faces: the formulas failed on the closest test (beam H1, predicted 0.46 of the measured load).'}; end
    end
    if isfield(ctx,'biaxial') && ctx.biaxial, it(end+1,:) = {'NOT VALIDATED','Wrinkling under biaxial or shear load: tests only up to Ny/Nx = 0.3 on one face (values read from a figure); the no-knock-down mode was about 30 percent too high there, Hoff stayed safe.'}; end
    if isfield(ctx,'contact') && ctx.contact > 0, it(end+1,:) = {'NOT VALIDATED','Indentation on a plate: a beam formula used outside its setting; tested on roller-loaded beams only.'}; end
end
if isfield(ctx,'notch') && ~isempty(ctx.notch)
    n = ctx.notch; ang = L.th; blk = 0; cur = L.t(1);
    for k = 2:numel(L.t)
        if ang(k) == ang(k-1), cur = cur + L.t(k); else, blk = max(blk,cur); cur = L.t(k); end
    end
    blk = max(blk,cur);
    if ~any(isUD), blk = 0; end                                                   % fabric plies are not blocks of unidirectional plies
    if blk > 0.4, it(end+1,:) = {'NOT VALIDATED',sprintf('Notched strength: ply blocks of %.2f mm. Such laminates can delaminate and then strength rises with hole size (Wisnom and Hallett), the opposite of this criterion.',blk)};
    elseif notUD, it(end+1,:) = {'NOT VALIDATED','Notched strength with metal, fabric or mat plies: the 16 open-hole tests were on unidirectional laminates.'};
    elseif numel(n) >= 5 && n(5) > 0.1*n(1), it(end+1,:) = {'NOT VALIDATED','Notched strength: the hole is not on the centre line of the plate. The formula assumes a central hole, so it overstates the strength near an edge.'};
    elseif n(1) < 2.5 || n(1) > 26, it(end+1,:) = {'NOT VALIDATED',sprintf('Notched strength: hole %.3g mm is outside the tested 2.5 to 26 mm.',n(1))};
    elseif ~any(abs(ang) < 1e-9), it(end+1,:) = {'NOT VALIDATED','Notched strength: no 0 degree plies. The tested laminates all had them; angle-ply laminates fail differently.'};
    elseif isequal(n(3:4),[1 4]), it(end+1,:) = {'NOT VALIDATED','Notched strength: d0, a0 are the default values, not fitted to this laminate. Expect errors of 10 percent on average and up to 45 percent in the tests.'};
    else, it(end+1,:) = {'TESTED','Notched strength: 16 open-hole tests, mean error 8 to 11 percent; d0, a0 from a test on this laminate are assumed.'}; end
end
ev.level = it(:,1); ev.text = it(:,2); ev.nBad = nnz(strcmp(ev.level,'NOT VALIDATED'));
ev.lines = {'HOW FAR TO TRUST THESE RESULTS  (TESTED = compared with published tests; CHECKED = theory only; NOT VALIDATED = no data behind it, do not rely on it)'};
for k = 1:size(it,1), ev.lines{end+1} = sprintf('  %-14s %s',it{k,1},it{k,2}); end
end
