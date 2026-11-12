function e6 = plateNLStrainQ(Ue,mesh)
% Module: plate (private)  |  used by: plateNLSolve, plateSolveQ
% generalised strains [eps0 kappa] at the element centres of a quadrilateral mesh INCLUDING the von Karman membrane term
% 1/2 [w,x^2; w,y^2; 2 w,x w,y]; Ue = element DOF vectors (E x 20), mesh.pre from plateQuadPre.
E = mesh.E; pre = mesh.pre; e6 = reshape(pagemtimes(pre.cB,reshape(Ue.',size(Ue,2),1,E)),6,E).';
tx = sum(Ue.*pre.cG(:,:,1),2); ty = sum(Ue.*pre.cG(:,:,2),2); e6(:,1:3) = e6(:,1:3) + 0.5*[tx.^2, ty.^2, 2*tx.*ty];
end
