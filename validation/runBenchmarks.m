function results = runBenchmarks(verbose)
% RUNBENCHMARKS  plate solver against published values (roadmap A2); cases and sources in validation/benchmarks/benchmarks.csv.
%   results = runBenchmarks(verbose)  simply supported cross-ply plates under sinusoidal pressure (Pagano 1970: E_L = 25, E_T = 1, G_LT = 0.5, G_TT = 0.2, nu = 0.25).
%   Cases: cp3 [0/90/0] a = b, cp3r [0/90/0] b = 3a, cp4 [0/90/90/0] a = b, sw Pagano's sandwich. Normalised as Pagano eq. 39: w = 100 E_T w0/(q h S^4), stress/(q S^2), sxx at the top face, syy at the top of the
%   upper 90 degree layer. Frequency (cp4 with E_L = 40, G_LT = 0.6, G_TT = 0.5): omega a^2/h sqrt(rho/E_T). 'elasticity' rows measure the model-form error of first-order shear theory,
%   hence the wide tolerances for thick plates. Every published value is also recomputed here (paganoExact, Navier FSDT): columns Indep, ErrRef, limit 0.3 percent (rounding of the printed tables).
% Module: validation (public)
if nargin < 1, verbose = true; end
T = readtable(fullfile(fileparts(mfilename('fullpath')),'benchmarks','benchmarks.csv'),'TextType','char','Delimiter',',','ReadVariableNames',true); H = defaultEnv(); n = height(T);
Got = zeros(n,1); Indep = zeros(n,1); Grzt = NaN(n,1); Grzt(strcmp(T.theory,'elasticity') & ~strcmp(T.quantity,'freq')) = 0; E2 = 10e3; h = 1;   % MPa, mm
for k = 1:n
    S = T.a_h(k); q = T.quantity{k}; a = S*h; [th,ba] = caseOf(T.laminate{k}); frq = strcmp(q,'freq');
    if frq, mp = [40 0.6 0.5]; else, mp = [25 0.5 0.2]; end
    [P,R,L] = crossPly(mp,th,a,ba*a,h,H);
    if frq
        P.analysis = 'modal'; P.nmodes = 1; P.stab = false; rho = 1e-9; P.I = [rho*h 0 rho*h^3/12];
        Res = plateSolve(P); Got(k) = 2*pi*Res.modal.f(1)*a^2/h*sqrt(rho/E2);
    else
        q0 = 1e-3; dx = a/P.nx; dy = ba*a/P.ny; [Xn,Yn] = ndgrid(dx*(1:P.nx-1),dy*(1:P.ny-1));
        P.pts = [Xn(:) Yn(:) zeros(numel(Xn),2) q0*sin(pi*Xn(:)/a).*sin(pi*Yn(:)/(ba*a))*dx*dy zeros(numel(Xn),2)];
        if endsWith(T.laminate{k},'U'), P.pts = zeros(0,7); P.press = [q0 0 0 a ba*a]; end   % uniform pressure through the normal load path
        Res = plateSolve(P); Rec = plateRecover(Res,R,L,defaultFail(),zeros(6,1));
        c = find(abs(Rec.xc - a/2) < dx & abs(Rec.yc - ba*a/2) < dy);    % four elements around the centre
        np = numel(th); r90 = 2*ceil((np + 1)/2);                        % top of the upper 90 degree layer
        switch q
            case 'w', Got(k) = 100*E2*h^3/(q0*a^4)*abs(Res.w(P.nx/2 + 1,P.ny/2 + 1));   % at the centre: the published value; a uniform load on a long plate peaks elsewhere
            case 'sxx', Got(k) = abs(mean(Rec.sgx(c,2*np)))*h^2/(q0*a^2);
            case 'syy', Got(k) = abs(mean(Rec.sgy(c,r90)))*h^2/(q0*a^2);
        end
    end
    if strcmp(T.theory{k},'elasticity'), Indep(k) = exactValue(q,th,S,ba,mp,endsWith(T.laminate{k},'U')); else, Indep(k) = navierFSDT(q,th,S,ba,mp); end
    if ~frq && strcmp(T.theory{k},'elasticity')                       % closed-form refined zigzag theory on the same laminate (roadmap D5)
        np = numel(th); ku = ceil((np + 1)/2); md = 1; if endsWith(T.laminate{k},'U'), md = 1:2:79; end
        for m = md(md <= max(1,5*S/pi))
            for nn = md(md <= max(1,5*ba*S/pi))
                s = rztNavier(R,L,a,ba*a,1,m,nn); amp = 1; if numel(md) > 1, amp = 16/(pi^2*m*nn)*sin(m*pi/2)*sin(nn*pi/2); end
                switch q
                    case 'w', v = 100*E2*h^3/a^4*s.w;
                    case 'sxx', sg = s.sig(h/2,np); v = sg(1)*h^2/a^2;
                    case 'syy', sg = s.sig(R.z(ku + 1),ku); v = sg(2)*h^2/a^2;
                end
                Grzt(k) = Grzt(k) + amp*v;
            end
        end
        Grzt(k) = abs(Grzt(k));
    end
end
Err = abs(Got - T.reference)./T.reference; ErrRef = abs(Indep - T.reference)./T.reference; Pass = Err <= T.tolerance & ErrRef <= 0.003;
ErrRZT = abs(Grzt - T.reference)./T.reference;                       % NaN where no RZT value (FSDT and frequency rows); not part of Pass
results = addvars(T,Got,Err,Indep,ErrRef,Pass,ErrRZT,'After','reference');
if verbose
    for k = 1:n, fprintf('%-4s %-5s %-5s a/h=%-4g %-10s ref %8.4f recomputed %8.4f (%4.2f %%) FE %8.4f err %5.2f %% (tol %4.1f %%) %s\n',T.id{k},T.laminate{k},T.quantity{k},T.a_h(k),T.theory{k},T.reference(k),Indep(k),100*ErrRef(k),Got(k),100*Err(k),100*T.tolerance(k),ternary(Pass(k),'PASS','FAIL')); end
    fprintf('%d of %d benchmarks passed.\n',nnz(Pass),n);
end
end

function [th,ba] = caseOf(name)
switch name
    case 'cp3', th = [0 90 0]; ba = 1;
    case 'cp3r', th = [0 90 0]; ba = 3;
    case 'cp4', th = [0 90 90 0]; ba = 1;
    case 'sw', th = [0 NaN 0]; ba = 1;      % NaN = Pagano's core, faces h/10 each, core 0.8 h
    case 'cp3rU', th = [0 90 0]; ba = 3;    % U = uniform load
    case 'swU', th = [0 NaN 0]; ba = 1;
end
end

function v = exactValue(q,th,S,ba,mp,uniform)
nu = 0.25; El = mp(1); C = inv([1/El -nu/El -nu/El; -nu/El 1 -nu; -nu/El -nu 1]); np = numel(th); lay = struct('t',{},'C',{},'G44',{},'G55',{},'G66',{});
isSw = any(isnan(th)); Cc = inv([25 -6.25 -0.5; -6.25 25 -0.5; -0.5 -0.5 2]);       % core: Exx = Eyy = 0.04, Ezz = 0.5, nu = 0.25 (Pagano eq. 40)
for k = 1:np
    if isSw, tk = 0.1 + 0.7*(k == 2); else, tk = 1/np; end
    if isnan(th(k)), lay(k) = struct('t',tk,'C',Cc,'G44',0.06,'G55',0.06,'G66',0.016);
    elseif th(k) == 0, lay(k) = struct('t',tk,'C',C,'G44',mp(3),'G55',mp(2),'G66',mp(2));
    else, lay(k) = struct('t',tk,'C',C([2 1 3],[2 1 3]),'G44',mp(2),'G55',mp(3),'G66',mp(2)); end
end
sol = paganoExact(lay,S,ba); ku = ceil((np + 1)/2); zu = -1/2 + ku/np;
if uniform                                    % double Fourier series of the uniform load, odd modes, value at the plate centre
    v = 0;
    for m = 1:2:min(79,5*S/pi)                    % higher modes vanish and overflow the transfer matrix
        for n = 1:2:min(79,5*ba*S/pi)
            sm = paganoExact(lay,S,ba,m,n); amp = 16/(pi^2*m*n)*sin(m*pi/2)*sin(n*pi/2);
            if strcmp(q,'w'), v = v + amp*100*sm.w(0)/S^4; else, s = sm.sig(np,1/2); v = v + amp*s(1)/S^2; end
        end
    end
    v = abs(v); return
end
switch q
    case 'w', v = 100*sol.w(0)/S^4;
    case 'sxx', s = sol.sig(np,1/2); v = abs(s(1))/S^2;
    case 'syy', s = sol.sig(ku,zu); sm = sol.sig(np + 1 - ku,-zu); v = max(abs(s(2)),abs(sm(2)))/S^2;   % Pagano tabulates the larger of the two sides
end
end

function v = navierFSDT(q,th,S,ba,mp)
% closed-form (Navier) first-order shear solution: unknowns W, phi_x, phi_y of the single sinusoidal mode, shear factor 5/6
a = S; p = pi/a; r = pi/(ba*a); Er = mp(1); g12 = mp(2); g23 = mp(3); nu = 0.25;
den = 1 - nu^2/Er; Q = [Er/den nu/den 0; nu/den 1/den 0; 0 0 g12]; Qr = [Q(2,2) Q(1,2) 0; Q(1,2) Q(1,1) 0; 0 0 g12]; np = numel(th); z = linspace(-1/2,1/2,np + 1);
D = zeros(3); A44 = 0; A55 = 0;
for k = 1:np
    if th(k) == 0, Qk = Q; g55 = g12; g44 = g23; else, Qk = Qr; g55 = g23; g44 = g12; end
    D = D + Qk*(z(k+1)^3 - z(k)^3)/3; A55 = A55 + 5/6*g55/np; A44 = A44 + 5/6*g44/np;
end
K = [A55*p^2 + A44*r^2, A55*p, A44*r; A55*p, D(1,1)*p^2 + D(3,3)*r^2 + A55, (D(1,2) + D(3,3))*p*r; A44*r, (D(1,2) + D(3,3))*p*r, D(3,3)*p^2 + D(2,2)*r^2 + A44];
if strcmp(q,'freq'), v = sqrt(min(eig(K,diag([1 1/12 1/12]))))*a^2; return; end   % rho = E_T = 1
U = K\[1;0;0]; kx = p*U(2); ky = r*U(3); ku = ceil((np + 1)/2);                   % curvature amplitudes
switch q
    case 'w', v = 100/a^4*U(1);
    case 'sxx', v = abs(Q(1,:)*[kx;ky;0])/2/a^2;
    case 'syy', v = abs(Qr(2,:)*[kx;ky;0])*z(ku + 1)/a^2;
end
end

function [P,R,L] = crossPly(mp,th,a,b,h,H)
E2 = 10; M = isotropicMaterial('bench',E2*mp(1),0.25,1000); M.E2 = E2; M.G12 = mp(2)*E2; M.G13 = mp(2)*E2; M.G23 = mp(3)*E2; np = numel(th);
if any(isnan(th))
    Mc = isotropicMaterial('core',0.04*E2,0.25,100); Mc.G12 = 0.016*E2; Mc.G13 = 0.06*E2; Mc.G23 = 0.06*E2; Mc.Ez = 0.5*E2; mf = fieldnames(M);
    for q = 1:numel(mf), if strcmp(mf{q},'name'), M.name = [M.name; Mc.name]; else, M.(mf{q}) = [M.(mf{q}); Mc.(mf{q})]; end, end
    L = makeLaminate(M,{'bench','core','bench'},[0 0 0],[0.1 0.8 0.1]*h);
else
    L = makeLaminate(M,repmat({'bench'},1,np),th,h/np);
end
R = cltAnalyze(M,L,zeros(6,1),0,H);
P.a = a; P.b = b; P.nx = 40; P.ny = 40; P.ABD = R.ABD; P.As = shearStiffness(R,L,5/6);
xy = [0 0 0 b; a 0 a b; 0 0 a 0; 0 b a b]; P.cons = struct('x1',{},'y1',{},'x2',{},'y2',{},'dof',{},'row',{});
for k = 1:4, P.cons(end+1) = struct('x1',xy(k,1),'y1',xy(k,2),'x2',xy(k,3),'y2',xy(k,4),'dof',typeFlags('Simply supported (hard)',ternary(k <= 2,'v','h')),'row',k); end
P.press = zeros(0,5); P.pts = zeros(0,7); P.ipatch = zeros(0,6); P.lines = zeros(0,6); P.NM = zeros(6,1); P.stab = true; P.analysis = 'static'; P.nmodes = 3; P.I = [0 0 0];
end
