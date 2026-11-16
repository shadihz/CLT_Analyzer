function P = puckDamage(M,L,loads,H,opt)
% PUCKDAMAGE  progressive damage of a laminate with Puck's action-plane model and gradual degradation (roadmap X1 stage A).
%   P = puckDamage(M,L,loads,H,opt)   loads [Nx;Ny;Nxy;Mx;My;Mxy] are scaled together, the hygrothermal load H stays fixed (its
%   residual stresses follow the degraded stiffness). opt.p = [p+ p-] is required, one pair or one row per material row of M (puckIFF;
%   glass / epoxy 0.30, 0.25, carbon / epoxy
%   0.35, 0.30). The load grows in steps; at each step every ply beyond its inter-fibre fracture limit is softened until it is back
%   on the limit: mode A (cracks open) E2, nu12 and G12 by the same factor, modes B and C (cracks closed under transverse
%   compression) G12 only (Puck and Schuermann 1998, Section 7.2). Final failure (Puck and Schuermann 2002): the first fibre failure
%   (largest fibre stress / Xt or Xc), a ply shear strain of opt.gmax (default 0.2), or the wedge effect of a mode C fracture (risk of
%   delamination and local buckling; they state that it is a warning, not the real failure load). P.wedge = the load factor of its
%   first appearance; opt.wedgeStop = false lets the run continue to the other two limits (fits the tube tests worse: AK26, AK27).
%   opt.nstep (50) steps up to the smaller of the elastic fibre-failure load and 5 times the first inter-fibre failure load;
%   opt.maxStep (400); opt.etaMin (1e-3) lowest stiffness factor; opt.insitu = true uses the in-situ Yt and S of inSituStrength
%   (opt.beta: its shear nonlinearity).
%   P.fpf first inter-fibre failure, P.ult final failure, P.wedge (load factors on loads), P.cause, per step: P.fE (steps x plies, effort
%   after the degradation), P.eta (steps x plies x 2: factor on E2 and nu12, factor on G12), P.curve [factor ex ey gxy], P.mode (per
%   ply at the last step: 1 = A, 2 = B, 3 = C).
%   Not included: the weakening of the fracture resistance by the fibre stress, the fibre-stress magnification of Puck's fibre
%   criterion, nonlinear shear before cracking. Compared with tests in runValidation AK23-AK27.
% Module: failure (public)  |  used by: validation
if ~isfield(opt,'p') || size(opt.p,2) ~= 2, error('puckDamage:p','Give opt.p = [p+ p-], the inclination parameters of the ply (see puckIFF), or one row per material.'); end
o = struct('gmax',0.2,'etaMin',1e-3,'nstep',50,'maxStep',400,'wedgeStop',true); f = fieldnames(opt);
for k = 1:numel(f), o.(f{k}) = opt.(f{k}); end
if size(o.p,1) > 1, o.p = repelem(o.p(L.mat(:),:),2,1); end                % one row per material -> one per ply surface
n = numel(L.t); Mp = pfInSitu(M,L,pfPlyRows(M,L),opt); Lp = L; Lp.mat = (1:n)'; loads = loads(:); eta = ones(n,2);
H.insitu = false;                                                     % per-ply rows: in-situ only through opt.insitu (H.insitu would split the blocks)
big = 1e9; [~,s0] = pkState(Mp,Lp,loads,H,big,eta,setfield(o,'etaMin',2)); %#ok<SFLD> elastic state far above the residual stresses: nothing is softened
dl = big*min(1/s0.ff,5/s0.f0)/o.nstep; q0 = [0 0 0]; lin = @(a,b) min(max((1 - a)/(b - a),0),1);
P = struct('fpf',NaN,'ult',o.maxStep*dl,'wedge',NaN,'cause','no failure found','fE',zeros(0,n),'eta',zeros(0,n,2),'curve',zeros(0,4));
for s = 1:o.maxStep
    [eta,st] = pkState(Mp,Lp,loads,H,s*dl,eta,o); q = [st.f0 st.ff st.gam];
    if isnan(P.fpf) && q(1) >= 1, P.fpf = dl*(s - 1 + lin(q0(1),q(1))); end
    if isnan(P.wedge) && st.wedge, P.wedge = s*dl; end
    P.fE(s,:) = st.fE; P.eta(s,:,:) = reshape(eta,1,n,2); P.curve(s,:) = [s*dl st.eps0']; P.mode = st.mode;
    [hit,fr,P.cause] = pkLimit(q0,q,st,o);
    if hit, P.ult = dl*(s - 1 + fr); return; end
    q0 = q;
end
end
