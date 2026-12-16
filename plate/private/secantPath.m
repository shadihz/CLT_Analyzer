function [st,sec] = secantPath(Psec,E,solveFn)
% Module: plate (private)  |  used by: plateSecant, quadSecant
% load steps of nonlinear in-plane shear (roadmap E9, any mesh since X44): Psec = P.sec (R, L, ro, steps, default 10), E elements,
% solveFn(ABDe,lam) = one linear pass of the mesh at load factor lam (loads and prescribed displacement, X99; returns a state
% with the centre strains e6). Load steps
% lambda = k/steps, each a secant fixed point started from the previous one (deformation theory: the result at a load does not
% depend on the path for proportional loading, as cltSecant). st: the state at the full load (secantStep); sec: ratio (E x n secant /
% initial ply shear modulus), e6, iter (passes per step), converged, warn, hist (lambda, e6hist, ratio per step, for the failure load)
c = secantLaw(Psec); c.solve = solveFn;
ns = 10; if isfield(Psec,'steps') && ~isempty(Psec.steps), ns = Psec.steps; end
lam = (1:ns)/ns; ratio = ones(E,numel(Psec.L.t)); e6h = cell(1,ns); rh = e6h; it = zeros(1,ns); ok = true;
for s = 1:ns
    [st,ratio] = secantStep(c,lam(s),ratio);
    e6h{s} = st.e6; rh{s} = ratio; it(s) = st.iter; ok = ok && st.ok;
end
sec = struct('ratio',ratio,'e6',st.e6,'iter',it,'converged',ok,'warn',{{}},'hist',struct('lambda',lam,'e6hist',{e6h},'ratio',{rh}));
if ~ok, sec.warn = {'Nonlinear shear: the secant iteration did not settle in 200 passes at some load step (near the shear strength?): results are approximate.'}; end
end
