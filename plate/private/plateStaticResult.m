function Res = plateStaticResult(P,g,s)
% Module: plate (private)  |  used by: plateSolve
% result of a static (or transient) solve; s holds U, F, rea, fixed, free, nmpc, warn, springF, isR, nlOn, nlSec, trOn, nlinfo, tr.
% The result keeps the FSDT layout; RZT zigzag amplitudes go to psx, psy
nx = g.nx; ny = g.ny; nd = g.nd; orphM = g.orphM; U = s.U; F = s.F; rea = s.rea; fixed = s.fixed;
if s.isR, psi = U(nd+1:end); U = U(1:nd); F = F(1:nd); end
Res.a = g.a; Res.b = g.b; Res.nx = nx; Res.ny = ny; Res.nd = nd; Res.X = g.X; Res.Y = g.Y; Res.mesh = g.mesh;
Res.u = reshape(U(1:5:end),nx+1,ny+1); Res.v = reshape(U(2:5:end),nx+1,ny+1);
Res.w = reshape(U(3:5:end),nx+1,ny+1); Res.bx = reshape(U(4:5:end),nx+1,ny+1);
Res.by = reshape(U(5:5:end),nx+1,ny+1);
Res.u(orphM) = NaN; Res.v(orphM) = NaN; Res.w(orphM) = NaN; Res.bx(orphM) = NaN; Res.by(orphM) = NaN;
Res.active = g.active; Res.orphan = orphM;
Res.U = U; Res.F = F; Res.edof = g.edof; Res.nodes = g.nodes; Res.react = rea; Res.consRow = [P.cons.row];
Res.sumLoad = [sum(F(1:5:end)) sum(F(2:5:end)) sum(F(3:5:end))];
if s.nlOn, Res.nl = s.nlinfo; Res.e6c = plateNLStrain(edofU(U,g.edof),g.mesh); end
if isfield(g.mesh,'w0'), Res.w0 = reshape(g.mesh.w0,nx+1,ny+1); end   % initial imperfection (X79)
if s.nlSec, Res.secant = nlSecant(P,s.nlinfo); end   % large deflection with nonlinear in-plane shear (X43): ratios of every Newton step
Res.sumReact = [sum(rea(:,1)) sum(rea(:,2)) sum(rea(:,3))];
Res.springF = s.springF; Res.nfixed = nnz(fixed) - 5*nnz(g.orph); Res.nmpc = s.nmpc; Res.warn = unique(s.warn);
if s.nlOn, Res.warn = nlStrainWarn(Res.warn,Res.e6c,isfield(g.mesh,'green')); end   % membrane strain above the small-strain range (X83)
if s.isR, Res.psx = reshape(psi(1:2:end),nx+1,ny+1); Res.psy = reshape(psi(2:2:end),nx+1,ny+1); Res.rzt = P.rzt; Res.nd = nd + 2*g.nn; end
if s.trOn                                          % transient: keep the saved states (full DOF vectors) for playback
    tr = s.tr; Uh = zeros(numel(fixed),size(tr.Us,2)); if isfield(tr,'U0'), Uh = tr.U0*tr.f(round(tr.ts/tr.dt) + 1); tr = rmfield(tr,'U0'); end; Uh(s.free,:) = tr.Us; tr.Uhist = num2cell(Uh(1:nd,:),1); Res.trans = rmfield(tr,'Us');
end
end
