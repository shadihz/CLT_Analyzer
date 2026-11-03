function S = fickSolve(t,D,Mm,rho,Mi,faces,times,nz)
% FICKSOLVE  transient moisture diffusion through the thickness of a laminate (Fick, one dimensional; roadmap E5 stage B).
%   S = fickSolve(t,D,Mm,rho,Mi,faces,times,nz)
%   t, D, Mm, rho  per ply (n x 1): thickness [mm], through-thickness diffusivity [mm^2/s], saturation moisture at this exposure
%                  [% mass], density (any one unit); Mi initial moisture [%], uniform; faces 'both' | 'top' | 'bottom' (wet faces,
%                  the others impermeable); times [s] increasing; nz elements through the thickness (default 200, at least 8 per ply).
%   Unknown: relative saturation u = M/Mm, continuous through the interfaces; mass flux rho Mm D du/dz; u = 1 on a wet face.
%   Linear finite elements; theta time stepping on geometric steps (backward Euler for the first 3, then Crank-Nicolson).
%   S.z  node depths from -h/2 (an interface appears twice, once per ply), S.ply  ply of each node, S.M  moisture [%] per node
%   and requested time, S.t  the times, S.Mbar  laminate moisture by weight [%], S.Msat  saturated laminate [%],
%   S.tAll, S.MbarAll  every time step (uptake curve), S.faces.
% Checked against the exact solutions of Shen and Springer 1976, Eqs. 17 and 19 (rows AV1-AV3).
% Module: core (public)  |  used by: <GUI>, <validation>
if nargin < 8, nz = 200; end
t = t(:); D = D(:); Mm = Mm(:); rho = rho(:); n = numel(t); h = sum(t);
if any(~(D > 0)) || any(~(Mm > 0)), error('fickSolve:data','Every ply needs a diffusivity D > 0 and a saturation moisture Mm > 0.'); end
ne = max(8,ceil(nz*t/h)); zi = [0; cumsum(t)] - h/2;
zn = zi(1); ep = zeros(0,1);                                             % global nodes, ply of each element
for k = 1:n, zk = linspace(zi(k),zi(k+1),ne(k) + 1)'; zn = [zn; zk(2:end)]; ep = [ep; k*ones(ne(k),1)]; end %#ok<AGROW>
nn = numel(zn); le = diff(zn); c = rho(ep).*Mm(ep); kk = c.*D(ep);
i1 = (1:nn-1)'; Mg = sparse([i1;i1;i1+1;i1+1],[i1;i1+1;i1;i1+1],[2*c.*le;c.*le;c.*le;2*c.*le]/6,nn,nn);
Kg = sparse([i1;i1;i1+1;i1+1],[i1;i1+1;i1;i1+1],[kk./le;-kk./le;-kk./le;kk./le],nn,nn);
w = false(nn,1); if any(strcmp(faces,{'both','bottom'})), w(1) = true; end; if any(strcmp(faces,{'both','top'})), w(end) = true; end
if ~any(w), error('fickSolve:faces','faces must be both, top or bottom.'); end
u0 = accumarray([i1;i1+1],[Mi./Mm(ep);Mi./Mm(ep)],[nn 1])./accumarray([i1;i1+1],1,[nn 1]);   % interface node: mean of both plies
u = u0; u(w) = 1; tq = times(:)'; tN = max(tq);
ts = unique([0 tN*logspace(-7,0,400) tq]); U = zeros(nn,numel(tq)); Mb = zeros(1,numel(ts)); fr = ~w;
mbar = @(u) sum(c.*le.*(u(i1) + u(i1+1))/2)/sum(rho.*t);
Mb(1) = mbar(u0);
for s = 2:numel(ts)
    dt = ts(s) - ts(s-1); th = 0.5; if s <= 4, th = 1; end
    A = Mg + th*dt*Kg; b = (Mg - (1 - th)*dt*Kg)*u; un = u; un(w) = 1;
    un(fr) = A(fr,fr)\(b(fr) - A(fr,w)*un(w)); u = un; Mb(s) = mbar(u);
    q = find(tq == ts(s)); if ~isempty(q), U(:,q) = repmat(u,1,numel(q)); end
end
S.z = zeros(0,1); S.ply = S.z; S.M = zeros(0,numel(tq)); off = 0;
for k = 1:n, idx = off + (1:ne(k) + 1)'; S.z = [S.z; zn(idx)]; S.ply = [S.ply; k*ones(numel(idx),1)]; S.M = [S.M; U(idx,:)*Mm(k)]; off = off + ne(k); end
S.t = tq; S.Mbar = interp1(ts,Mb,tq); S.tAll = ts; S.MbarAll = Mb; S.Msat = sum(rho.*t.*Mm)/sum(rho.*t); S.faces = faces;
end
