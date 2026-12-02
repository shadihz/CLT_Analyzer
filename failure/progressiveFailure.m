function P = progressiveFailure(M,L,loads,H,F,crit,opt)
% PROGRESSIVEFAILURE  progressive damage of a laminate by ply discount: first-ply failure, knee, ultimate load (roadmap E2).
%   P = progressiveFailure(M,L,loads,H,F,crit,opt)  loads [Nx;Ny;Nxy;Mx;My;Mxy] are scaled together, the hygrothermal load stays fixed. crit = 1..5 as failCalc.
%   A ply that reaches the criterion cracks (E2, G12 x opt.dm, then only its fibre strength is checked) or, if the fibre term governs, breaks (E1, E2, G12 x opt.df).
%   Plies reaching the limit together fail together; after each failure the load is held and the survivors are checked again, so a cascade is one load level.
%   Ultimate: every ply is broken, or no fibre path is left: the load path is a mechanism held only by discounted plies, seen when softening them by 10 makes the path more than 3 times softer.
%   Defaults dm = df = 0.01. Cracks do not close under compression. opt.ro = [K n] per material row (shearLaw, roadmap E3): intact plies
%   follow the nonlinear shear law, each event load is then found with the secant stiffness at that load (fixed point); without it, linear.
%   opt.insitu = true: the plies use the in-situ Yt and S of inSituStrength (opt.beta: its shear nonlinearity); default off.
%   P.fpf, P.knee, P.ult load factors on loads (knee: first drop of the stiffness along the path by more than 5 percent, NaN if none);
%   P.events rows [factor ply state stiffness_ratio] with state 1 cracked, 2 broken.
% Module: failure (public)  |  used by: buildReport, validation
%   Steps (failure/private): pfOptions, pfPlyRows, then per load level pfRatio, pfMechanism, pfSecant, pfDiscount.
if nargin < 7, opt = struct(); end
H.insitu = false;                                                     % per-ply rows: in-situ only through opt.insitu (H.insitu would split the blocks)
[opt,roP] = pfOptions(opt,crit,L);
Mp = pfInSitu(M,L,pfPlyRows(M,L),opt);                                % opt.insitu: in-situ Yt and S (inSituStrength)
n = numel(L.t); Lp = L; Lp.mat = (1:n)'; H = plyEnv(H,L); state = zeros(n,1); big = 1e12;
loads = loads(:); lam = 0; ev = zeros(0,4); P.knee = NaN; P.ult = NaN; C0 = [];
Mi = Mp; nlS = any(all(isfinite(roP),2));
for it = 1:2*n + 1
    R = cltAnalyze(Mi,Lp,loads,0,H);
    [C,C0,ev,P.knee] = pfRatio(loads,R,C0,ev,P.knee,lam);
    if pfMechanism(Mi,Lp,loads,H,state,C), P.ult = lam; break; end
    [~,SR] = failCalc(R.sigMm,R.sigMh,R.epsMm,R.epsMh,R.mrow,R.Me,F,crit);
    sr = min(reshape(SR,2,n),[],1)'; sr(state == 2) = inf;
    [sr,s,R] = pfSecant(sr,min(sr),R,struct('Mi',Mi,'Lp',Lp,'loads',loads,'H',H,'F',F,'crit',crit,'roP',roP,'state',state,'lam',lam,'nlS',nlS,'big',big));
    if ~isfinite(s) || s > big/1e3, P.ult = lam; break; end                      % no live ply is loaded any further
    lam = max(lam,s); hit = find(sr <= s*(1 + 1e-6) + 1e-12);
    [Mi,state,ev] = pfDiscount(Mi,Mp,R,SR,state,ev,lam,hit,opt,big);
end
if isnan(P.ult), P.ult = lam; end
P.fpf = NaN; if ~isempty(ev), P.fpf = ev(1,1); end
P.events = ev;
end
