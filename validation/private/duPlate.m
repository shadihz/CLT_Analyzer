function P = duPlate(ang,ab,al,q,ro)
% group DU (roadmap X84): skew plate of H.-T. Hu, C.-H. Yang, F.-M. Lin 2006 (Compos. Part B 37, Fig. 1): horizontal sides a = ab*b,
% inclined sides b = 100 mm at al deg to x, 40 plies of 0.125 mm at the angles ang (one half, mirrored here), E11 128, E22 11, nu12 0.25,
% G12 = G13 4.48, G23 1.53 GPa, shear factor 0.83; w held on all four edges (soft supports), u = v = 0 at corner 1, v = 0 at corner 2;
% edge load q [N/mm of inclined edge] in x on the two inclined edges (compression); 10 x 10 nine-node elements; ro = [K n] or []
M = libraryMaterial('T300/5208 carbon/epoxy'); M.name = {'Hu 2006 graphite/epoxy'};
M.E1 = 128; M.E2 = 11; M.G12 = 4.48; M.G13 = 4.48; M.G23 = 1.53; M.nu12 = 0.25;
L = makeLaminate(M,M.name{1},[ang fliplr(ang)],0.125); R = cltAnalyze(M,L,zeros(6,1),0,defaultEnv());
b = 100; a = ab*b; d = b*[cosd(al) sind(al)]; C = [0 0; a 0; [a 0] + d; d];
P = biPlate(R,L,a + d(1),d(2),10,10,ro); P.As = shearStiffness(R,L,0.83); P.corners = C; P.map = [10 10]; P.order = 9;
e = [1 2; 2 3; 3 4; 4 1]; w = logical([0 0 1 0 0]);
P.cons = struct('x1',num2cell([C(e(:,1),1); 0; a])','y1',num2cell([C(e(:,1),2); 0; 0])','x2',num2cell([C(e(:,2),1); 0; a])', ...
    'y2',num2cell([C(e(:,2),2); 0; 0])','dof',{w,w,w,w,logical([1 1 0 0 0]),logical([0 1 0 0 0])},'row',{1,2,3,4,5,6});
P.lines = [1 0 0 q 0 0; 2 0 0 -q 0 0];
end
