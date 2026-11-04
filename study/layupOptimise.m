function O = layupOptimise(M,mat,plate,loads,H,F,opt)
% LAYUPOPTIMISE  stacking sequence optimisation of a symmetric balanced laminate, exact (roadmap F3).
%   O = layupOptimise(M,mat,plate,loads,H,F,opt)  material row mat, plate.a x plate.b [mm] simply supported, loads 6 x K (one column per
%   load set, in-plane Nx Ny Nxy only; buckling uses Nx, Ny), environment H, failure settings F (criterion F.crit).
%   Design: half laminate (outer ply first) of 2-ply stacks opt.stacks (rows, default [0 0; 45 -45; 90 90]), mirrored about the midplane.
%   Buckling: closed form for the simply supported orthotropic plate, min over m, n <= opt.mn and the load sets (D16, D26 neglected,
%   as Le Riche and Haftka 1993); failure: first-ply load factor of F divided by opt.sf, which for in-plane loads depends only on the counts.
%   opt.objective 'buckling' | 'failure' (ties ranked by buckling) | 'both' (max of the smaller) | 'minplies' (fewest plies with both >= 1,
%   opt.plies = [min max]); opt.plies total plies (multiple of 4). Rules: contig (max contiguous plies of one angle, 0 = off, default 4),
%   min10 (each angle of the stack set >= 10 % of the plies), outer45 (+-45 stack outside), no090 (no 0 deg ply touching a 90 deg ply),
%   maxShare (max fraction of one angle, 0 = off). opt.top designs kept, opt.maxNodes search limit, opt.t ply thickness [mm].
%   Search: counts of each stack, best bound first; inside, depth first from the outside in, bounded per (m, n) by the rearrangement
%   bound (best remaining stacks on the outermost positions), so the result is the proven optimum unless the node limit stops it.
%   opt.designs (cell of half ply-angle sequences): evaluate those layups instead of searching (lam, lamB, lamF, ok per design).
%   O: designs (rows of half ply angles), lam (objective value), lamB, lamF, proven, provenBelow (minplies: every thinner laminate proven
%   infeasible), bound (upper bound of the best value; = lam(1) when proven), nodes, plies, history [nodes best].
% Module: study (public)  |  used by: <GUI>, validation
bad = @(m) error('layupOptimise:input',m);
d = struct('objective','both','plies',16,'stacks',[0 0; 45 -45; 90 90],'angles',[],'t',0.125,'contig',4,'min10',false,'outer45',false,'no090',false, ...
    'maxShare',0,'sf',1,'mn',10,'top',5,'maxNodes',5e6,'designs',[]);
for f = fieldnames(d)', if ~isfield(opt,f{1}), opt.(f{1}) = d.(f{1}); end, end
if size(loads,1) ~= 6, bad('Loads must have 6 rows (Nx Ny Nxy Mx My Mxy).'); end
if any(any(loads(4:6,:) ~= 0)), bad('Moments are not supported: the optimisation uses in-plane loads Nx, Ny, Nxy.'); end
if ~any(strcmp(opt.objective,{'buckling','failure','both','minplies','stiffness'})), bad(sprintf('Unknown objective ''%s''.',opt.objective)); end
if ~isempty(opt.angles)                            % allowed angles -> balanced stacks: 0_2, 90_2, +-theta
    ua = unique(abs(opt.angles(:)))'; opt.stacks = [ua' ua'.*(1 - 2*~ismember(ua,[0 90]))'];
end
st = opt.stacks; if size(st,2) ~= 2 || any(st(:,1) ~= -st(:,2) & ~(st(:,1) == st(:,2) & ismember(st(:,1),[0 90]))), bad('Each stack must be balanced: [0 0], [90 90] or [theta -theta].'); end
t = opt.t; a = plate.a; b = plate.b; nC = size(st,1); angs = unique(st(:))';
[mm,nn] = ndgrid(1:opt.mn,1:opt.mn); CM = zeros(0,3);                          % mode coefficients: lambda_mn = cm . [D11 D12+2D66 D22]
for s = 1:size(loads,2)
    den = (mm(:)/a).^2*(-loads(1,s)) + (nn(:)/b).^2*(-loads(2,s)); k = den > 0;
    CM = [CM; pi^2*[(mm(k)/a).^4, 2*(mm(k)/a).^2.*(nn(k)/b).^2, (nn(k)/b).^4]./den(k)]; %#ok<AGROW>
end
if any(loads(3,:) ~= 0) && ~isempty(CM) && ~strcmp(opt.objective,'failure') && isempty(opt.designs)
    bad('Shear Nxy with compression: the buckling formula covers Nx and Ny only; use the failure objective.');
end
lamBof = @(Dv) min([Inf; CM*Dv(:)]); siV = 0; lf = 0;
if ~isempty(opt.designs)                           % evaluate given layups
    ds = opt.designs; nd = numel(ds); O = struct('designs',{ds},'lam',zeros(nd,1),'lamB',zeros(nd,1),'lamF',zeros(nd,1),'si',zeros(nd,1),'ok',false(nd,1));
    for k = 1:nd
        h = ds{k}(:)'; full = [h fliplr(h)]; L = makeLaminate(M,mat*ones(1,numel(full)),full,t); R = cltAnalyze(M,L,zeros(6,1),0,H);
        O.lamB(k) = lamBof([R.D(1,1) R.D(1,2) + 2*R.D(3,3) R.D(2,2)]); O.lamF(k) = lamFof(full,t); O.si(k) = siOf(full);
        siV = O.si(k); O.lam(k) = score(O.lamB(k),O.lamF(k)); O.ok(k) = rulesOk(h);
    end
    O = details(O,cellfun(@(h) [h(:)' fliplr(h(:)')],ds,'UniformOutput',false)); O.stacks = st;
    return
end
Q = zeros(nC,3);                                   % per unit bending weight: [Q11 Q12+2Q66 Q22] of each stack (environment included)
for c = 1:nC, Rc = cltAnalyze(M,makeLaminate(M,[mat mat],st(c,:),t),zeros(6,1),0,H); Q(c,:) = 12/(2*t)^3*[Rc.D(1,1) Rc.D(1,2) + 2*Rc.D(3,3) Rc.D(2,2)]; end
C = CM*Q';                                         % modes x stacks: contribution per unit weight
if strcmp(opt.objective,'minplies')
    if any(mod(opt.plies,4)), bad('Plies must be multiples of 4 (symmetric laminate of 2-ply stacks).'); end
    Nl = opt.plies(1):4:opt.plies(end);
else
    Nl = opt.plies(1); if mod(Nl,4) || Nl < 4, bad('The number of plies must be a multiple of 4 (symmetric laminate of 2-ply stacks).'); end
end
O = struct('designs',zeros(0,0),'lam',[],'lamB',[],'lamF',[],'si',[],'proven',false,'provenBelow',true,'bound',NaN,'nodes',0,'plies',NaN,'history',zeros(0,2),'stacks',st);
nodes = 0; stopped = false; Ns = 0; w = []; K = opt.top; thr0 = -Inf; bS = []; bB = []; bD = []; bF = []; bI = []; nb = 0; seq = [];
for N = Nl
    Ns = N/4; zt = N*t/2 - (0:Ns)*2*t; w = 2*(zt(1:end-1).^3 - zt(2:end).^3)/3;          % bending weight of each stack position (pair), outer first
    if strcmp(opt.objective,'minplies'), thr0 = 1; end                                   % only feasible designs count
    bS = -Inf(K,1); bB = -Inf(K,1); bD = zeros(K,Ns); bF = NaN(K,1); bI = NaN(K,1); nb = 0;
    cnt = compositions(Ns,nC); ub = zeros(size(cnt,1),2); lfC = zeros(size(cnt,1),1); siC = lfC; keep = true(size(cnt,1),1);
    for r = 1:size(cnt,1)                                                               % failure, stiffness and buckling bound per count
        hh = cell2mat(arrayfun(@(c) repmat(st(c,:),1,cnt(r,c)),1:nC,'UniformOutput',false)); full = [hh fliplr(hh)];
        fr = arrayfun(@(g) nnz(full == g),angs)/numel(full);
        if (opt.min10 && any(fr < 0.1 - 1e-12)) || (opt.maxShare > 0 && any(fr > opt.maxShare + 1e-12)), keep(r) = false; continue; end
        lfC(r) = lamFof(full,t); siC(r) = siOf(full); siV = siC(r); ubB = min([Inf; rearrMode(cnt(r,:),w)]); ub(r,:) = [score(ubB,lfC(r)) ubB];
    end
    idx = find(keep); [~,o] = sortrows(ub(idx,:),[-1 -2]); idx = idx(o); bound = -Inf;
    for r = idx'
        if ub(r,1) == -Inf || ~better(ub(r,:),kth()) || ub(r,1) < thr0, continue; end   % no (feasible) design of these counts can enter the list
        seq = zeros(1,Ns); lf = lfC(r); siV = siC(r);
        dfs(1,zeros(size(C,1),1),cnt(r,:),NaN,0);
        if stopped, bound = ub(r,1); break; end
    end
    O.nodes = nodes; ok = bS > -Inf & bS >= thr0; nf = nnz(ok);
    if strcmp(opt.objective,'minplies') && ~stopped && nf == 0, continue; end           % proven infeasible at N plies: try a thicker laminate
    O.plies = N; O.designs = zeros(nf,2*Ns); O.lam = bS(ok); O.lamB = bB(ok); O.lamF = bF(ok); O.si = bI(ok);
    for k = 1:nf, O.designs(k,:) = reshape(st(bD(k,:),:)',1,[]); end
    O.proven = ~stopped; O.bound = max([bound; O.lam; -Inf]);
    O = details(O,arrayfun(@(k) [O.designs(k,:) fliplr(O.designs(k,:))],(1:nf)','UniformOutput',false));
    break
end
if strcmp(opt.objective,'minplies'), O.provenBelow = ~stopped && ~isnan(O.plies); end

    function dfs(k,S,rem,lastA,run)
        nodes = nodes + 1; if nodes > opt.maxNodes, stopped = true; return; end
        if k > Ns                                                       % leaf: the midplane doubles the last run
            if opt.contig > 0 && 2*run > opt.contig, return; end
            lb = min([Inf; S]); insert(score(lb,lf),lb); return
        end
        for c = find(rem > 0)
            if opt.outer45 && k == 1 && ~(abs(st(c,1)) == 45 && st(c,2) == -st(c,1)), continue; end
            la = lastA; ru = run; okc = true;
            for p = 1:2                                                 % add the two plies, checking the rules incrementally
                g = st(c,p);
                if opt.no090 && ((la == 0 && g == 90) || (la == 90 && g == 0)), okc = false; break; end
                if g == la, ru = ru + 1; else, ru = 1; end
                if opt.contig > 0 && ru > opt.contig, okc = false; break; end
                la = g;
            end
            if ~okc, continue; end
            S2 = S + w(k)*C(:,c); rem2 = rem; rem2(c) = rem2(c) - 1;
            ubB = min([Inf; S2 + rearrMode(rem2,w(k+1:end))]); us = score(ubB,lf);
            if us == -Inf || ~better([us ubB],kth()) || us < thr0, continue; end
            seq(k) = c; dfs(k + 1,S2,rem2,la,ru);
            if stopped, return; end
        end
    end
    function u = rearrMode(rem,ww)                                      % per mode: best remaining stacks on the outermost positions
        u = zeros(size(C,1),1); if isempty(ww), return; end
        Cs = C(:,repelem(1:nC,rem)); u = sort(Cs,2,'descend')*ww(:);
    end
    function y = kth()
        if nb < K, y = [-Inf -Inf]; else, y = [bS(K) bB(K)]; end
    end
    function tf = better(x,y), tf = x(1) > y(1) || (x(1) == y(1) && x(2) > y(2)); end
    function insert(v,lb)
        if v == -Inf || v < thr0 || ~better([v lb],kth()), return; end
        p = find(arrayfun(@(q) better([v lb],[bS(q) bB(q)]),1:K),1);
        bS(p+1:K) = bS(p:K-1); bB(p+1:K) = bB(p:K-1); bD(p+1:K,:) = bD(p:K-1,:); bF(p+1:K) = bF(p:K-1); bI(p+1:K) = bI(p:K-1);
        bS(p) = v; bB(p) = lb; bD(p,:) = seq; bF(p) = lf; bI(p) = siV; nb = min(nb + 1,K);
        if p == 1, O.history(end+1,:) = [nodes v]; end
    end
    function lfo = lamFof(th,tt)                   % first-ply load factor of the full laminate th (ply thickness tt), min over the load sets
        Lf = makeLaminate(M,mat*ones(1,numel(th)),th,tt); lfo = Inf;
        for s2 = 1:size(loads,2)
            Rf = cltAnalyze(M,Lf,loads(:,s2),0,H); [~,SRf] = failCalc(Rf.sigMm,Rf.sigMh,Rf.epsMm,Rf.epsMh,Rf.mrow,Rf.Me,F,F.crit); lfo = min(lfo,min(SRf)/opt.sf);
        end
    end
    function si = siOf(th)                         % stiffness index: strain energy of the smeared quasi-isotropic laminate of the same thickness / this one
        hT = numel(th)*t; Rl = cltAnalyze(M,makeLaminate(M,mat*ones(1,numel(th)),th,t),zeros(6,1),0,H);
        Rq = cltAnalyze(M,makeLaminate(M,mat*ones(1,4),[0 45 -45 90],hT/4),zeros(6,1),0,H); si = Inf;
        for s2 = 1:size(loads,2)
            Nv = loads(1:3,s2); if ~any(Nv), continue; end
            si = min(si,(Nv'*(Rq.A\Nv))/(Nv'*(Rl.A\Nv)));                              % U = N' inv(A) N / 2 (symmetric laminate, in-plane loads)
        end
    end
    function v = score(lb,lfv)
        switch opt.objective
            case 'buckling', v = lb;
            case 'failure', v = lfv;
            case 'stiffness', v = siV; if lb < 1 || lfv < 1, v = -Inf; end             % stiffest design that neither fails nor buckles
            otherwise, v = min(lb,lfv);
        end
    end
    function Ou = details(Ou,fulls)               % per design: all five criteria (factor, critical ply from the bottom, mode), required ply thickness
        nd2 = numel(fulls); Ou.fpfAll = Inf(nd2,5); Ou.critPly = NaN(nd2,5); Ou.modes = repmat({''},nd2,5); Ou.treq = NaN(nd2,1);
        for q = 1:nd2
            th = fulls{q}; Lq = makeLaminate(M,mat*ones(1,numel(th)),th,t);
            for s2 = 1:size(loads,2)
                Rq = cltAnalyze(M,Lq,loads(:,s2),0,H);
                for c2 = 1:5
                    [~,SRq,mdq] = failCalc(Rq.sigMm,Rq.sigMh,Rq.epsMm,Rq.epsMh,Rq.mrow,Rq.Me,F,c2); [v2,i2] = min(SRq);
                    if v2/opt.sf < Ou.fpfAll(q,c2), Ou.fpfAll(q,c2) = v2/opt.sf; Ou.critPly(q,c2) = ceil(i2/2); Ou.modes{q,c2} = mdq{i2}; end
                end
            end
            sb = 0; sf2 = 0;                                                           % thickness scale for factor 1
            if ~strcmp(opt.objective,'failure') && isfinite(Ou.lamB(q)), sb = Ou.lamB(q)^(-1/3); end          % D ~ t^3
            if ~strcmp(opt.objective,'buckling') && isfinite(Ou.lamF(q))
                if ~H.on, sf2 = 1/Ou.lamF(q);                                          % in-plane stresses ~ 1/t: exact
                else                                                                   % residual stresses do not scale: bisection
                    lo = log(1e-3); hi = log(1e3);
                    for it = 1:50, md = (lo + hi)/2; if lamFof(th,t*exp(md)) >= 1, hi = md; else, lo = md; end, end
                    sf2 = exp(hi);
                end
            end
            Ou.treq(q) = t*max(sb,sf2);
        end
    end
    function ok = rulesOk(h)                       % full-sequence check of the rules (independent of the search's incremental checks)
        fu = [h fliplr(h)]; ok = true; np = numel(fu);
        if opt.contig > 0
            rr = 1; for q = 2:np, if fu(q) == fu(q-1), rr = rr + 1; else, rr = 1; end, ok = ok && rr <= opt.contig; end
        end
        if opt.outer45, ok = ok && numel(h) >= 2 && abs(h(1)) == 45 && h(2) == -h(1); end
        if opt.no090, ok = ok && ~any((fu(1:end-1) == 0 & fu(2:end) == 90) | (fu(1:end-1) == 90 & fu(2:end) == 0)); end
        fr2 = arrayfun(@(g) nnz(fu == g),angs)/np;
        if opt.min10, ok = ok && all(fr2 >= 0.1 - 1e-12); end
        if opt.maxShare > 0, ok = ok && all(fr2 <= opt.maxShare + 1e-12); end
    end
end
