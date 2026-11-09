function [txz,tyz] = interlamShear(e6m,zetam,G,R,Zf)
% Module: plate (private)  |  used by: plateRecover
% interlaminar shear at the n-1 interfaces by equilibrium integration tau_xz = -int(d sigma_x/dx + d tau_xy/dy) dz from the masked
% centroid strains e6m (and zigzag gradients zetam); G = mesh data (quad, Gqx, Gqy, mesh, nx, ny, E)
quad = G.quad; mesh = G.mesh; nx = G.nx; ny = G.ny; E = G.E; n = numel(R.z) - 1; rz = ~isempty(zetam);
Gc = cell(1,6); dxF = Gc; dyF = Gc;
for q = 1:6
    if quad
        dxF{q} = G.Gqx*e6m(:,q); dyF{q} = G.Gqy*e6m(:,q);
    else
        Gc{q} = reshape(e6m(:,q),nx,ny); dxF{q} = ddx(Gc{q},mesh.xcv); dyF{q} = ddy(Gc{q},mesh.ycv);
    end
end
axe = [dxF{1}(:) dxF{2}(:) dxF{3}(:)]; bxe = [dxF{4}(:) dxF{5}(:) dxF{6}(:)];
aye = [dyF{1}(:) dyF{2}(:) dyF{3}(:)]; bye = [dyF{4}(:) dyF{5}(:) dyF{6}(:)];
accx = zeros(E,1); accy = zeros(E,1); txz = zeros(E,n-1); tyz = txz;
if rz
    zxe = zeros(E,4); zye = zxe;
    for q = 1:4, Gz = reshape(zetam(:,q),nx,ny); zxe(:,q) = reshape(ddx(Gz,mesh.xcv),[],1); zye(:,q) = reshape(ddy(Gz,mesh.ycv),[],1); end
end
for k = 1:n-1
    dz = R.z(k+1) - R.z(k); dz2 = (R.z(k+1)^2 - R.z(k)^2)/2;
    fx = (axe*dz + bxe*dz2)*R.Qb(:,:,k)'; fy = (aye*dz + bye*dz2)*R.Qb(:,:,k)';
    if ~isempty(G.sx), dq = G.sx.ratio(:,k) - 1; fx = fx + dq.*((axe*dz + bxe*dz2)*G.sx.Dq(:,:,k)); fy = fy + dq.*((aye*dz + bye*dz2)*G.sx.Dq(:,:,k)); end   % secant Qbar per element (its gradient neglected: indicative)
    if rz                                                       % + integral of Phi over the ply (phi is linear in a ply)
        ix = dz*(Zf(k,1) + Zf(k+1,1))/2; iy = dz*(Zf(k,2) + Zf(k+1,2))/2; Pint = [ix 0 0; 0 iy 0; 0 0 ix; 0 0 iy];
        fx = fx + zxe*Pint*R.Qb(:,:,k)'; fy = fy + zye*Pint*R.Qb(:,:,k)';
    end
    accx = accx - (fx(:,1) + fy(:,3)); accy = accy - (fx(:,3) + fy(:,2));
    txz(:,k) = accx; tyz(:,k) = accy;
end
end
