function O = stackSearch(M,mat,plate,loads,F,opt)
% STACKSEARCH  stacking sequence search with bending moments and unsymmetric stacks (roadmap X34, plan docs/plans/X34.md).
%   O = stackSearch(M,mat,plate,loads,F,opt)  material row mat; plate.a x plate.b [mm] simply supported ([] without buckling);
%   loads 6 x K load cases with moments; F failure settings (F.crit 1-5). opt: plies (16); single (false: symmetric laminate of the
%   2-ply stacks opt.stacks; true: any stack of single plies of opt.angles, B included); balanced (single plies: as many -theta as
%   +theta); objective 'failure' (worst first-ply ratio, ply position dependent) | 'buckling' (galerkinBuckling with D* = D - B A^-1 B,
%   D16 = D26 left out) | 'both' (the smaller), divided by opt.sf; t; mn; top; exactMax (1e5); ga (pop, gens, stall, restarts, seed).
%   Up to exactMax designs every one is evaluated (proven optimum); above it a genetic algorithm runs opt.ga.restarts times from
%   different seeds, at least ga.restarts and then until ga.agree runs end at the same best or ga.maxRestarts are spent (not a
%   proof: O.agree counts the runs at the best, O.runs holds every run's best). O: designs (full stacks, bottom ply first),
%   obj, R, lam, method ('exhaustive' | 'genetic'), proven, agree, runs (best of each restart), evaluated.
% Module: study (public)  |  used by: <GUI>, validation
%   Steps (study/private): stackOptions, stackPrep, stackEval (stackBuck), stackGenes (stackMirror), stackFit, gaRun (gaPick, gaLocal, gaNeighbours).
opt = stackOptions(opt,plate,loads);
[p,A,Gn,toPly] = stackGenes(M,mat,opt); fit = @(G) stackFit(p,toPly(G),loads,F,plate,opt);
O = struct('designs',[],'obj',[],'R',[],'lam',[],'method','exhaustive','proven',true,'agree',NaN,'runs',[],'evaluated',0);
if A^Gn <= opt.exactMax
    c = (0:A^Gn - 1)'; G = zeros(numel(c),Gn);
    for j = Gn:-1:1, G(:,j) = mod(c,A) + 1; c = floor(c/A); end
    f = fit(G); O.evaluated = numel(f);
else
    G = zeros(0,Gn); f = zeros(0,1); r = 0; ag = 0;
    while r < opt.ga.maxRestarts && (r < opt.ga.restarts || ag < opt.ga.agree)        % restarts until enough of them agree
        r = r + 1; [G(r,:),f(r,1),n] = gaRun(fit,Gn,A,opt.ga,opt.ga.seed + r - 1); O.evaluated = O.evaluated + n;
        ag = sum(f >= max(f) - 1e-12*abs(max(f)));
    end
    O.method = 'genetic'; O.proven = false; O.runs = f; O.agree = ag;
end
[~,o] = sort(f,'descend'); o = o(1:min(opt.top,end)); o = o(isfinite(f(o)));
P = toPly(G(o,:)); [O.R,O.lam] = stackEval(p,P,loads,F,plate,opt.mn); O.obj = f(o); O.designs = p.ang(P);
end
