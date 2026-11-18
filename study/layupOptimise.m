function O = layupOptimise(M,mat,plate,loads,H,F,opt)
% LAYUPOPTIMISE  stacking sequence optimisation of a symmetric balanced laminate, exact (roadmap F3).
%   O = layupOptimise(M,mat,plate,loads,H,F,opt)  material row mat, plate.a x plate.b [mm] simply supported, loads 6 x K (one column per
%   load set, in-plane Nx Ny Nxy only; buckling: Nx, Ny per mode in closed form, a set with Nxy by the Galerkin method, galerkinBuckling,
%   roadmap X32a), environment H, failure settings F (criterion F.crit).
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
%   Steps (study/private): loOptions, loModes, loEvaluate (given designs), loStackQ, loPlyCounts, loCountBounds, then the nested
%   depth-first search (loStackRules, loRearr, loScore), loPack (loDetails, loThickness).
[opt,st] = loOptions(opt,loads);
t = opt.t; a = plate.a; b = plate.b; nC = size(st,1); angs = unique(st(:))';
[CM,setOf] = loModes(loads,a,b,opt); nCM = size(CM,1); shr = loads(3,:) ~= 0;      % shr: load sets with shear (Galerkin factor)
siV = 0; lf = 0;
ev = struct('M',M,'mat',mat,'loads',loads,'H',H,'F',F,'opt',opt,'t',t,'angs',angs,'a',a,'b',b);   % fixed data of the evaluation helpers
lamBof = @(Dv) loBuckle(Dv,ev,CM,setOf);
if ~isempty(opt.designs), O = loEvaluate(ev,st,lamBof); return; end                   % evaluate given layups
Q = loStackQ(ev,st)'; C = [CM*Q; Q];               % modes x stacks: contribution per unit weight; last 3 rows [D11 D12+2D66 D22]
Nl = loPlyCounts(opt);
O = struct('designs',zeros(0,0),'lam',[],'lamB',[],'lamF',[],'si',[],'proven',false,'provenBelow',true,'bound',NaN,'nodes',0,'plies',NaN,'history',zeros(0,2),'stacks',st);
nodes = 0; stopped = false; Ns = 0; w = []; K = opt.top; thr0 = -Inf; bS = []; bB = []; bD = []; bF = []; bI = []; nb = 0; seq = [];
for N = Nl
    Ns = N/4; zt = N*t/2 - (0:Ns)*2*t; w = 2*(zt(1:end-1).^3 - zt(2:end).^3)/3;          % bending weight of each stack position (pair), outer first
    if strcmp(opt.objective,'minplies'), thr0 = 1; end                                   % only feasible designs count
    bS = -Inf(K,1); bB = -Inf(K,1); bD = zeros(K,Ns); bF = NaN(K,1); bI = NaN(K,1); nb = 0;
    cnt = compositions(Ns,nC); [ub,lfC,siC,keep] = loCountBounds(cnt,ev,st,C,w,@(u) lamOf(u,true));          % failure, stiffness and buckling bound per count
    bound = searchCounts(cnt,ub,lfC,siC,keep);
    O.nodes = nodes; nf = nnz(bS > -Inf & bS >= thr0);
    if strcmp(opt.objective,'minplies') && ~stopped && nf == 0, continue; end           % proven infeasible at N plies: try a thicker laminate
    O = loPack(O,N,struct('S',bS,'B',bB,'D',bD,'F',bF,'I',bI,'thr',thr0),st,stopped,bound,ev);
    break
end
if strcmp(opt.objective,'minplies'), O.provenBelow = ~stopped && ~isnan(O.plies); end

    function bound = searchCounts(cnt,ub,lfC,siC,keep)                  % counts best bound first; depth first inside each
        idx = find(keep); [~,o] = sortrows(ub(idx,:),[-1 -2]); idx = idx(o); bound = -Inf;
        for r = idx'
            if ub(r,1) == -Inf || ~better(ub(r,:),kth()) || ub(r,1) < thr0, continue; end   % no (feasible) design of these counts can enter the list
            seq = zeros(1,Ns); lf = lfC(r); siV = siC(r);
            dfs(1,zeros(size(C,1),1),cnt(r,:),NaN,0);
            if stopped, bound = ub(r,1); break; end
        end
    end
    function dfs(k,S,rem,lastA,run)
        nodes = nodes + 1; if nodes > opt.maxNodes, stopped = true; return; end
        if k > Ns, leaf(S,run); return; end
        for c = find(rem > 0)
            [okc,la,ru] = loStackRules(st(c,:),k,lastA,run,opt);          % add the two plies, checking the rules incrementally
            if ~okc, continue; end
            S2 = S + w(k)*C(:,c); rem2 = rem; rem2(c) = rem2(c) - 1;
            ubB = lamOf(S2 + loRearr(C,rem2,w(k+1:end)),true); us = score(ubB,lf);
            if us == -Inf || ~better([us ubB],kth()) || us < thr0, continue; end
            seq(k) = c; dfs(k + 1,S2,rem2,la,ru);
            if stopped, return; end
        end
    end
    function leaf(S,run)                                                % leaf: the midplane doubles the last run
        if opt.contig > 0 && 2*run > opt.contig, return; end
        lb = lamOf(S,false); insert(score(lb,lf),lb);
    end
    function lb = lamOf(u,isBound)                                      % buckling factor from accumulated rows u of C: the modes of the sets
        r = ~shr(setOf); if isBound, r(:) = true; end                   % without shear (a bound: every mode is an upper bound), and the
        lb = min([Inf; u(r)]);                                          % Galerkin factor of the sets with shear at u's D rows (loBuckle;
        if any(shr), lb = min(lb,loBuckle(u(nCM+1:end),ev,CM,setOf,true,isBound)); end   % it grows with each D: a bound at the largest D)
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
    function v = score(lb,lfv), v = loScore(opt.objective,lb,lfv,siV); end
end
