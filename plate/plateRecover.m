function Rec = plateRecover(Res,R,L,F,NM)
% Module: plate (public)  |  used by: <GUI>
% Element-centroid resultants, ply stresses, interlaminar stresses and failure indices.
% Ply stress = Qbar*(eps_total - eps_hygrothermal_free); FI/SR for the criterion F.crit
% (SR scales ALL loads incl. hygrothermal ones together).
% Interlaminar shear: equilibrium integration  tau_xz = -int(d sigma_x/dx + d tau_xy/dy) dz ;
% peel stress from the third equilibrium equation (indicative, bottom face traction-free).
% Steps (plate/private): recoverMesh, recoverStrain, recoverPlies, interlamShear, interlamPeel, delamIndex, recoverMech.
[G.quad,G.mesh,G.E,G.nx,G.ny,G.Gqx,G.Gqy] = recoverMesh(Res); E = G.E; G.sx = secantRecover(Res,R,L);   % nonlinear shear (E9): secant ABD and Qbar per element, [] when linear
n = numel(L.t);
[e6,res6,zeta,Zf] = recoverStrain(Res,R,NM,G.mesh,G.quad,G.sx);
act = true(E,1); if isfield(Res,'active'), act = Res.active(:); end
e6m = e6; e6m(~act,:) = NaN;            % masked copies for the gradients next to cutouts
zetam = zeta; if ~isempty(zeta), zetam(~act,:) = NaN; end
Rec.Nx = res6(:,1); Rec.Ny = res6(:,2); Rec.Nxy = res6(:,3);
Rec.Mx = res6(:,4); Rec.My = res6(:,5); Rec.Mxy = res6(:,6);
Rec.xc = G.mesh.xcE; Rec.yc = G.mesh.ycE;
[Rec,FI,SR,MG] = recoverPlies(Rec,Res,R,L,F,NM,e6,zeta,Zf,G.sx);
Rec.FIply = zeros(E,n);
for k = 1:n, Rec.FIply(:,k) = max(FI(:,2*k-1:2*k),[],2); end
[Rec.FImax,Rec.crit] = max(Rec.FIply,[],2);
[~,rowmax] = max(FI,[],2);
Rec.SRmin = min(SR,[],2);
Rec.FI = FI; Rec.SR = SR;
% ---- interlaminar stresses and delamination index at the n-1 interfaces
Rec.txz = zeros(E,max(n-1,0)); Rec.tyz = Rec.txz; Rec.sz = Rec.txz; Rec.FIdel = Rec.txz; Rec.GI = Rec.txz; Rec.GII = Rec.txz;
Rec.delMax = zeros(E,1); Rec.delIf = ones(E,1);
if n > 1
    [Rec.txz,Rec.tyz] = interlamShear(e6m,zetam,G,R,Zf);
    Rec.sz = interlamPeel(Rec.txz,Rec.tyz,G,R.z);
    Rec = delamIndex(Rec,R,L,F);
end
Rec = recoverMech(Rec,F,MG,rowmax,n);
% ---- removed elements (cutouts): no values
if any(~act)
    fl = {'Nx','Ny','Nxy','Mx','My','Mxy','sg1','sg2','st12','ep1','ep2','gp12','sgx','sgy','stxy','FI','SR','FIply','FImax','SRmin', ...
          'txz','tyz','sz','FIdel','GI','GII','delMax'};
    for q = 1:numel(fl), Rec.(fl{q})(~act,:) = NaN; end
    Rec.crit(~act) = 1; Rec.delIf(~act) = 1; Rec.mechGov(~act) = 0;
end
end
