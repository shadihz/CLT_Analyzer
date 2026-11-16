function R = cltAnalyze(M,L,loads,phi,H)
% Module: core (public)  |  used by: <GUI>, failEnvelope
% Classical laminate theory incl. hygrothermal loads.
% A [N/mm], B [N], D [N.mm]; phi = extra rotation added to every ply angle.
if nargin < 5 || isempty(H)
    H = struct('on',false,'T',23,'Tsf',23,'Mc',0,'Tref',23,'degrade',false);
end
[Me,H] = applyEnv(M,H);
used = unique(L.mat); H.aboveTg = any(H.Thot >= H.Tgw(used));
n = numel(L.t); th = L.th(:) + phi; t = L.t(:);
h = sum(t); z = -h/2 + [0; cumsum(t)];
Q = zeros(3,3,n); Qb = Q; Tm = Q; Te = Q; eT = zeros(3,n); eC = zeros(3,n);
A = zeros(3); B = zeros(3); D = zeros(3);
NT = zeros(3,1); MT = NT; NC = NT; MC = NT;
for k = 1:n
    i = L.mat(k);
    E1 = Me.E1(i)*1e3; E2 = Me.E2(i)*1e3; G12 = Me.G12(i)*1e3; n12 = Me.nu12(i);
    n21 = n12*E2/E1; den = 1 - n12*n21;
    q = [E1/den, n12*E2/den, 0; n12*E2/den, E2/den, 0; 0, 0, G12];
    c = cosd(th(k)); s = sind(th(k));
    Tk  = [c^2, s^2, 2*c*s; s^2, c^2, -2*c*s; -c*s, c*s, c^2-s^2];  % sig_12 = Tk*sig_xy
    Tek = [c^2, s^2, c*s; s^2, c^2, -c*s; -2*c*s, 2*c*s, c^2-s^2];  % eps_12 = Tek*eps_xy (eng. shear)
    qb = (Tk\q)*Tek; qb = (qb+qb')/2;
    Q(:,:,k) = q; Qb(:,:,k) = qb; Tm(:,:,k) = Tk; Te(:,:,k) = Tek;
    eTk = Tek\[Me.a1(i); Me.a2(i); 0];          % free thermal strain per K in x-y
    eCk = Tek\[Me.b1(i); Me.b2(i); 0];          % free moisture strain per unit mass fraction
    eT(:,k) = eTk; eC(:,k) = eCk;
    dz1 = z(k+1)-z(k); dz2 = (z(k+1)^2-z(k)^2)/2; dz3 = (z(k+1)^3-z(k)^3)/3;
    A = A + qb*dz1; B = B + qb*dz2; D = D + qb*dz3;
    NT = NT + qb*eTk*dz1; MT = MT + qb*eTk*dz2;
    NC = NC + qb*eCk*dz1; MC = MC + qb*eCk*dz2;
end
ABD = [A B; B D];
if rcond(ABD) < 1e-14, error('ABD matrix is singular / ill-conditioned.'); end
abd = ABD\eye(6);
a = abd(1:3,1:3); d = abd(4:6,4:6);          % in-plane (M=0) and flexural (N=0) compliances
R.Ex = 1/(h*a(1,1)); R.Ey = 1/(h*a(2,2)); R.Gxy = 1/(h*a(3,3));
R.nuxy = -a(1,2)/a(1,1); R.nuyx = -a(1,2)/a(2,2);
R.Exf = 12/(h^3*d(1,1)); R.Eyf = 12/(h^3*d(2,2)); R.Gxyf = 12/(h^3*d(3,3));
R.nuxyf = -d(1,2)/d(1,1);
R.h = h; R.z = z; R.th = th; R.Q = Q; R.Qb = Qb;
R.A = A; R.B = B; R.D = D; R.ABD = ABD; R.abd = abd;
R.H = H; R.Me = Me; R.loads = loads(:);
% laminate expansion coefficients (free mid-plane strain and curvature per unit dT / dC)
s1 = ABD\[NT; MT]; R.alphaLam = s1(1:3); R.kapT = s1(4:6);
s2 = ABD\[NC; MC]; R.betaLam  = s2(1:3); R.kapC = s2(4:6);
% response to mechanical + hygrothermal loads
NH = NT*H.dT + NC*H.dC; MH = MT*H.dT + MC*H.dC;
H.Tz = H.T + zeros(n+1,1); dTi = H.dT*ones(n+1,1);         % interface temperatures and free temperature changes, bottom to top
if H.dTz ~= 0                                               % through-thickness gradient (roadmap E5): steady conduction through the plies in series
    rr = t; if isfield(H,'k3') && ~isempty(H.k3), if numel(H.k3) ~= numel(M.E1), error('cltAnalyze:k3','Give one conductivity k3 per material (%d), not %d.',numel(M.E1),numel(H.k3)); end, rr = t./H.k3(L.mat(:)); rr = rr(:); end
    H.Tz = H.T + H.dTz*[0; cumsum(rr)]/sum(rr); dTi = H.Tz - H.Tsf;
    NH = NC*H.dC; MH = MC*H.dC;
    for k = 1:n
        for gp = [-1 1]/sqrt(3)                             % 2-point Gauss rule: exact, the temperature is linear in a ply
            zg = (z(k) + z(k+1))/2 + gp*t(k)/2; fT = Qb(:,:,k)*eT(:,k)*(dTi(k) + (dTi(k+1) - dTi(k))*(zg - z(k))/t(k))*t(k)/2;
            NH = NH + fT; MH = MH + zg*fT;
        end
    end
end
dCs = H.dC*ones(2,n); dCm = H.dC*ones(n,1);                % moisture per ply surface and ply mean (mass fraction)
if H.on && isfield(H,'Mprof') && ~isempty(H.Mprof)         % moisture profile from diffusion (roadmap E5, fickSolve): piecewise linear in z
    zP = H.Mprof.z(:); cP = H.Mprof.M(:,end)/100; NH = NH - NC*H.dC; MH = MH - MC*H.dC;
    for k = 1:n
        if isfield(H.Mprof,'ply'), in = H.Mprof.ply(:) == k; else, in = zP >= z(k) - 1e-12 & zP <= z(k+1) + 1e-12; end
        zk = zP(in); ck = cP(in); [zk,o] = sort(zk); ck = ck(o); ce = interp1(zk,ck,[z(k); z(k+1)],'linear','extrap');
        zs = [z(k); zk(zk > z(k) & zk < z(k+1)); z(k+1)]; cs = [ce(1); ck(zk > z(k) & zk < z(k+1)); ce(2)];
        a = zs(1:end-1); b = zs(2:end); ca = cs(1:end-1); cb = cs(2:end);
        I0 = sum((b - a).*(ca + cb)/2); I1 = sum((b - a)/6.*(a.*(2*ca + cb) + b.*(ca + 2*cb)));   % exact for a linear profile per segment
        q = Qb(:,:,k)*eC(:,k); NH = NH + q*I0; MH = MH + q*I1; dCs(:,k) = ce; dCm(k) = I0/t(k);
    end
end
R.H = H;
sM = ABD\loads(:); sH = ABD\[NH; MH];
R.eps0m = sM(1:3); R.kapm = sM(4:6); R.eps0h = sH(1:3); R.kaph = sH(4:6);
R.eps0 = R.eps0m + R.eps0h; R.kap = R.kapm + R.kaph;
% ply-surface results (row 2k-1 = bottom, 2k = top of ply k)
n2 = 2*n;
R.layer = zeros(n2,1); R.surf = cell(n2,1); R.zpts = zeros(n2,1); R.mrow = zeros(n2,1);
R.epsG = zeros(n2,3); R.sigG = R.epsG; R.epsM = R.epsG; R.sigM = R.epsG;
R.sigMm = R.epsG; R.sigMh = R.epsG; R.epsMm = R.epsG; R.epsMh = R.epsG;
sn = {'bottom','top'};
for k = 1:n
    R.eHTply(:,k) = eT(:,k)*(dTi(k) + dTi(k+1))/2 + eC(:,k)*dCm(k);    % free hygrothermal strain of ply k at mid-ply (x-y)
    for j = 1:2
        r = 2*(k-1)+j; zz = z(k+j-1);
        eHT = eT(:,k)*dTi(k+j-1) + eC(:,k)*dCs(j,k); R.eHTsurf(:,r) = eHT;  % at this surface (differs from mid-ply with a gradient)
        emech = R.eps0m + zz*R.kapm;             % strain caused by mechanical loads
        ehyg  = R.eps0h + zz*R.kaph - eHT;       % stress-producing strain from hygrothermal loads
        smech = Qb(:,:,k)*emech; shyg = Qb(:,:,k)*ehyg;
        R.layer(r) = k; R.surf{r} = sn{j}; R.zpts(r) = zz; R.mrow(r) = L.mat(k);
        R.epsG(r,:) = (emech + ehyg + eHT)';     % total strain
        R.sigG(r,:) = (smech + shyg)';
        R.sigM(r,:) = (Tm(:,:,k)*(smech + shyg))';
        R.epsM(r,:) = (Te(:,:,k)*(emech + ehyg + eHT))';
        R.sigMm(r,:) = (Tm(:,:,k)*smech)'; R.sigMh(r,:) = (Tm(:,:,k)*shyg)';
        R.epsMm(r,:) = (Te(:,:,k)*emech)'; R.epsMh(r,:) = (Te(:,:,k)*ehyg)';
    end
end
[R.Me,R.mrow,R.insitu] = inSituEnv(R.Me,L,R.mrow,H);         % in-situ Yt, S per ply with H.insitu (roadmap X56); [] otherwise
end
