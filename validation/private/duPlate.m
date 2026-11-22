function P = duPlate(ang,ab,al,q,ro,sh,hard)
% group DU (roadmap X84), DX (X85): skew plate of H.-T. Hu, C.-H. Yang, F.-M. Lin 2006 (Compos. Part B 37, Fig. 1) and Hu-Tzeng 2000:
% horizontal sides a = ab*b, inclined sides b = 100 mm at al deg to x, plies of 0.125 mm at the angles ang (one half, mirrored here),
% E11 128, E22 11, nu12 0.25, G12 = G13 4.48, G23 1.53 GPa; transverse shear by the rule sh (shearStiffness; default 'abaqus', which Hu's
% values follow, X85; 0.83 sum(G dz) is Hu 2006 eq. 4); w held on all four edges (soft supports; hard = true also holds the tangential
% rotation, skew 90 only), u = v = 0 at corner 1, v = 0 at corner 2; edge load q [N/mm of inclined edge] in x on the two inclined
% edges (compression); 10 x 10 nine-node elements; ro = [K n] or []
if nargin < 6, sh = 'abaqus'; end
if nargin < 7, hard = false; end
M = libraryMaterial('T300/5208 carbon/epoxy'); M.name = {'Hu 2006 graphite/epoxy'};
M.E1 = 128; M.E2 = 11; M.G12 = 4.48; M.G13 = 4.48; M.G23 = 1.53; M.nu12 = 0.25;
L = makeLaminate(M,M.name{1},[ang fliplr(ang)],0.125); R = cltAnalyze(M,L,zeros(6,1),0,defaultEnv());
b = 100; a = ab*b; d = b*[cosd(al) sind(al)]; C = [0 0; a 0; [a 0] + d; d];
P = biPlate(R,L,a + d(1),d(2),10,10,ro); P.As = shearStiffness(R,L,sh); P.corners = C; P.map = [10 10]; P.order = 9;
e = [1 2; 2 3; 3 4; 4 1]; w = logical([0 0 1 0 0]); f = {w,w,w,w};
if hard, h = typeFlags('Simply supported (hard)','h'); v = typeFlags('Simply supported (hard)','v'); f = {h,v,h,v}; end
P.cons = struct('x1',num2cell([C(e(:,1),1); 0; a])','y1',num2cell([C(e(:,1),2); 0; 0])','x2',num2cell([C(e(:,2),1); 0; a])', ...
    'y2',num2cell([C(e(:,2),2); 0; 0])','dof',[f {logical([1 1 0 0 0]),logical([0 1 0 0 0])}],'row',{1,2,3,4,5,6});
P.lines = [1 0 0 q 0 0; 2 0 0 -q 0 0];
end
