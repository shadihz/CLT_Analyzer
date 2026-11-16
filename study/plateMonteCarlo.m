function R = plateMonteCarlo(P,M,L,H,F,rv,N,opt)
% PLATEMONTECARLO  Monte Carlo of the plate (roadmap X25): random material properties, ply thicknesses and angles, and one random
% scale of all mechanical loads, through the plate solver.
%   R = plateMonteCarlo(P,M,L,H,F,rv,N,opt)  P: plate input (any mesh of opt.solve), M, L, H, F as for monteCarlo, rv as for
%   monteCarlo, with kind 'load' = one scale factor (mean 1) on pressure, in-plane patches, edge lines and point loads (P.NM is not
%   scaled).
%   opt: out (cell of 'w' max |w|, 'fpf' first-ply load factor, 'fi' largest failure index at the full load, 'buckle' first buckling
%   factor, 'freq' first natural frequency [Hz]; default {'w','fpf'}), solve (default @plateSolve; the GUI passes its own so every
%   mesh works), kappa (transverse shear factor, default 5/6), corr, seed, progress (as monteCarlo), path ('auto' | 'sample').
%   Fast path (path 'auto'): only strengths and the load scale random, linear static, no hygrothermal load, no in-situ rows, criterion
%   not 6: one solve; w and the buckling factor scale with the load, the failure indices come from one stacked evaluation of the ply
%   stresses of every element. Otherwise every sample is analysed (cltAnalyze, solve, plateRecover, plateFailureLoad).
%   R: X, names, par, w, fpf, fi, buck, freq (N x 1, NaN where not asked), stats.<w|fpf|fi|buck|freq> (mcStats; pof = P(value <= 1)
%   is meaningful for fpf and buck only), path ('fast' | 'per sample'), N (samples done).
% Module: study (public)  |  used by: <GUI>, validation
%   Steps (study/private): pmcOptions, pmcInputs, pmcFastOk, pmcFast or pmcOne per sample (pmcScale), mcStats.
if nargin < 8, opt = struct(); end
o = pmcOptions(opt,P,M,N);
[X,names,par,isStr,isLd] = pmcInputs(rv,M,L,N,o);
R0 = cltAnalyze(M,L,zeros(6,1),0,H);
if pmcFastOk(P,M,H,F,R0,isStr | isLd,o)
    Y = pmcFast(P,M,L,H,R0,F,rv,X,isStr,isLd,o); path = 'fast';
else
    Y = NaN(N,5); path = 'per sample';
    for i = 1:N
        Y(i,:) = pmcOne(P,M,L,H,F,rv,X(i,:),o);
        if ~isempty(o.prog) && mod(i,50) == 0 && o.prog(i/N), Y = Y(1:i,:); X = X(1:i,:); break; end
    end
end
R = struct('X',X,'names',{names},'par',par,'w',Y(:,1),'fpf',Y(:,2),'fi',Y(:,3),'buck',Y(:,4),'freq',Y(:,5),'stats',struct(), ...
    'path',path,'N',size(X,1));
key = {'w','fpf','fi','buckle','freq'}; fld = {'w','fpf','fi','buck','freq'};
for k = find(ismember(key,o.out)), R.stats.(fld{k}) = mcStats(Y(:,k),[],X,names,par); end
end
