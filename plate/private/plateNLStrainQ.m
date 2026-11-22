function e6 = plateNLStrainQ(Ue,mesh)
% Module: plate (private)  |  used by: plateNLSolve, plateSolveQ
% generalised strains [eps0 kappa] at the element centres of a quadrilateral mesh INCLUDING the von Karman membrane term
% 1/2 [w,x^2; w,y^2; 2 w,x w,y] (with an initial imperfection mesh.D0: 1/2 (theta + theta0)^2 - 1/2 theta0^2, X79); Ue = element DOF
% vectors (E x 20), mesh.pre from plateQuadPre.
E = mesh.E; pre = mesh.pre; e6 = reshape(pagemtimes(pre.cB,reshape(Ue.',size(Ue,2),1,E)),6,E).';
[~,~,vk] = vkTotal(sum(Ue.*pre.cG(:,:,1),2),sum(Ue.*pre.cG(:,:,2),2),imperfDof(mesh,Ue),pre.cG(:,:,1),pre.cG(:,:,2));
e6(:,1:3) = e6(:,1:3) + vk + glTerms(Ue,pre.cG(:,:,1),pre.cG(:,:,2),isfield(mesh,'green'));   % finite membrane strain (X86)
end
