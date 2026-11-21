function [P,R,L] = dsHu(ang,n,ro)
% group DS (roadmap X79): the square plate of H.-T. Hu 1995 (Finite Elem. Anal. Des. 19, Fig. 1): L = 101.6 mm, eight plies of 1.02 mm
% at the angles ang, E11 138, E22 14.5, G12 = G13 5.86, G23 3.52 GPa, nu12 0.21, transverse shear factor 0.83; simply supported (w held
% on the four edges), in-plane free (u, v held at the corner (0,0), v at (L,0)); n x n grid; ro = [K n] of the shear law or [] (linear)
M = libraryMaterial('T300/5208 carbon/epoxy'); M.name = {'Hu 1995 graphite/epoxy'};
M.E1 = 138; M.E2 = 14.5; M.G12 = 5.86; M.G13 = 5.86; M.G23 = 3.52; M.nu12 = 0.21;
L = makeLaminate(M,M.name{1},ang,1.02); R = cltAnalyze(M,L,zeros(6,1),0,defaultEnv()); a = 101.6;
P = biPlate(R,L,a,a,n,n,ro); P.As = shearStiffness(R,L,0.83);
P.cons = struct('x1',{0,a,0,0,0,a},'y1',{0,0,0,a,0,0},'x2',{0,a,a,a,0,a},'y2',{a,a,0,a,0,0}, ...
    'dof',{logical([0 0 1 0 0]),logical([0 0 1 0 0]),logical([0 0 1 0 0]),logical([0 0 1 0 0]),logical([1 1 0 0 0]),logical([0 1 0 0 0])},'row',{1,2,3,4,5,6});
end
