function e6 = plateNLStrain(Ue,mesh)
% Module: plate (private)  |  used by: plateSolve
% generalised strains [eps0 kappa] at the element centroids INCLUDING the von Karman membrane term
% 1/2 [w,x^2; w,y^2; 2 w,x w,y]; Ue = element DOF vectors (E x 20), mesh = plateMesh output.
e6 = zeros(mesh.E,6);
for q = 1:size(mesh.sizes,1)
    idx = (mesh.sizeId == q); hx = mesh.sizes(q,1)/2; hy = mesh.sizes(q,2)/2; d = Ue(idx,:);
    B = plateB(0,0,hx,hy); [~,Nx,Ny] = shp(0,0,hx,hy); G1 = zeros(1,20); G2 = zeros(1,20);
    for i = 1:4, G1(5*(i-1)+3) = Nx(i); G2(5*(i-1)+3) = Ny(i); end
    tx = d*G1'; ty = d*G2';
    e6(idx,:) = [d*B(1:3,:)' + 0.5*[tx.^2, ty.^2, 2*tx.*ty], d*B(4:6,:)'];
end
end
