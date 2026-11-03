function P = progressiveFailure(M,L,loads,H,F,crit,opt)
% PROGRESSIVEFAILURE  progressive damage of a laminate by ply discount: first-ply failure, knee, ultimate load (roadmap E2).
%   P = progressiveFailure(M,L,loads,H,F,crit,opt)  loads [Nx;Ny;Nxy;Mx;My;Mxy] are scaled together, the hygrothermal load stays fixed. crit = 1..5 as failCalc.
%   A ply that reaches the criterion cracks (E2, G12 x opt.dm, then only its fibre strength is checked) or, if the fibre term governs, breaks (E1, E2, G12 x opt.df).
%   Plies reaching the limit together fail together; after each failure the load is held and the survivors are checked again, so a cascade is one load level.
%   Ultimate: every ply is broken, or no fibre path is left: the load path is a mechanism held only by discounted plies, seen when softening them by 10 makes the path more than 3 times softer.
%   Defaults dm = df = 0.01. Cracks do not close under compression. opt.ro = [K n] per material row (shearLaw, roadmap E3): intact plies
%   follow the nonlinear shear law, each event load is then found with the secant stiffness at that load (fixed point); without it, linear.
%   P.fpf, P.knee, P.ult load factors on loads (knee: first drop of the stiffness along the path by more than 5 percent, NaN if none);
%   P.events rows [factor ply state stiffness_ratio] with state 1 cracked, 2 broken.
% Module: failure (public)  |  used by: buildReport, validation
if nargin < 7, opt = struct(); end
if ~isfield(opt,'dm'), opt.dm = 0.01; end
if ~isfield(opt,'df'), opt.df = 0.01; end
if crit < 1 || crit > 5, error('progressiveFailure:crit','Use a ply criterion 1 to 5: the mechanism-based one does not say which ply property to discount.'); end
Mp = M; fn = fieldnames(M); nm = numel(M.E1);                                    % one material row per ply, so that each ply can be discounted on its own
for f = 1:numel(fn)
    v = M.(fn{f});
    if numel(v) == nm, v = v(L.mat(:)); Mp.(fn{f}) = v(:); end
end
n = numel(L.t); Lp = L; Lp.mat = (1:n)'; state = zeros(n,1); big = 1e12;
loads = loads(:); lam = 0; ev = zeros(0,4); P.knee = NaN; P.ult = NaN; C0 = [];
Mi = Mp; roP = NaN(n,2); if isfield(opt,'ro') && ~isempty(opt.ro), roP = opt.ro(L.mat(:),:); end
nlS = any(all(isfinite(roP),2));
for it = 1:2*n + 1
    R = cltAnalyze(Mi,Lp,loads,0,H);
    C = loads'*R.abd*loads; if isempty(C0), C0 = C; end
    ratio = C0/C; ev(isnan(ev(:,4)),4) = ratio;
    if isnan(P.knee) && ratio < 0.95, P.knee = lam; end
    Ms = Mi; c_ = state > 0; b_ = state == 2; Ms.E2(c_) = Mi.E2(c_)/10; Ms.G12(c_) = Mi.G12(c_)/10; Ms.E1(b_) = Mi.E1(b_)/10;
    Rs = cltAnalyze(Ms,Lp,loads,0,H);
    if all(state == 2) || (loads'*Rs.abd*loads)/C > 3, P.ult = lam; break; end
    [~,SR] = failCalc(R.sigMm,R.sigMh,R.epsMm,R.epsMh,R.mrow,R.Me,F,crit);
    sr = min(reshape(SR,2,n),[],1)'; sr(state == 2) = inf;
    s = min(sr);
    if nlS && isfinite(s) && s <= big/1e3                                        % nonlinear shear: secant stiffness at the trial load
        rq = roP; rq(state > 0,:) = NaN; lt = max(lam,s);                        % a cracked or broken ply keeps its discounted linear shear
        for q = 1:50
            Rt = cltSecant(Mi,Lp,lt*loads,H,rq);
            [~,SRt] = failCalc(Rt.sigMm,Rt.sigMh,Rt.epsMm,Rt.epsMh,Rt.mrow,Rt.Me,F,crit);
            srt = min(reshape(SRt,2,n),[],1)'; srt(state == 2) = inf; ln = lt*min(srt);
            if abs(ln - lt) <= 1e-6*lt, break; end
            lt = ln;
        end
        sr = lt*srt; s = min(sr); R = Rt; R.sigMm = Rt.sigMm/lt;                % per unit load at the secant state, for the mechanism test below
    end
    if ~isfinite(s) || s > big/1e3, P.ult = lam; break; end                      % no live ply is loaded any further
    lam = max(lam,s); hit = find(sr <= s*(1 + 1e-6) + 1e-12);
    for k = hit'
        r = 2*k - 1:2*k; [~,j] = min(SR(r)); sg = lam*R.sigMm(r(j),:) + R.sigMh(r(j),:);
        new = 2;
        if sg(1) >= 0, X = R.Me.Xt(k); else, X = R.Me.Xc(k); end                 % the largest stress / strength ratio names the mechanism
        if sg(2) >= 0, Y = R.Me.Yt(k); else, Y = R.Me.Yc(k); end
        if state(k) == 0 && abs(sg(1))/X < max(abs(sg(2))/Y,abs(sg(3))/R.Me.S(k)), new = 1; end
        state(k) = new; ev(end+1,:) = [lam k new NaN]; %#ok<AGROW>
        Mi.Yt(k) = big; Mi.Yc(k) = big; Mi.S(k) = big; Mi.E2(k) = Mp.E2(k)*opt.dm; Mi.G12(k) = Mp.G12(k)*opt.dm;
        if new == 2, Mi.E1(k) = Mp.E1(k)*opt.df; Mi.E2(k) = Mp.E2(k)*opt.df; Mi.G12(k) = Mp.G12(k)*opt.df; Mi.Xt(k) = big; Mi.Xc(k) = big; end
    end
end
if isnan(P.ult), P.ult = lam; end
P.fpf = NaN; if ~isempty(ev), P.fpf = ev(1,1); end
P.events = ev;
end
