function sz = interlamPeel(txz,tyz,G,z)
% Module: plate (private)  |  used by: plateRecover
% peel stress at the interfaces from the third equilibrium equation (indicative, bottom face traction-free), trapezoidal in z
sz = zeros(size(txz)); szp = zeros(G.E,1); divp = zeros(G.E,1);
for k = 1:size(txz,2)
    if G.quad
        dv = G.Gqx*txz(:,k) + G.Gqy*tyz(:,k);
    else
        dv = ddx(reshape(txz(:,k),G.nx,G.ny),G.mesh.xcv) + ddy(reshape(tyz(:,k),G.nx,G.ny),G.mesh.ycv);
    end
    sz(:,k) = szp - 0.5*(divp + dv(:))*(z(k+1) - z(k));
    szp = sz(:,k); divp = dv(:);
end
end
