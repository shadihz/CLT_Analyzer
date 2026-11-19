function [lam,M,L,P] = dlLam(x,th,n,uniform,crit,q9)
% first-ply failure loads [N] (criteria crit) of Lin 2000's clamped 100 mm plate, lay-up th, n x n mesh, centre point load or uniform
% load (total load 1 N), at the inputs x = [E1 E2 G12 G13 G23 nu12 t Xt Xc Yt Yc S] (GPa, mm, MPa); M, L, P (unit load) for reliability.
% x(13) = R (tau23 strength, as ILSS) and q9 true: Lin's own idealisation, n x n nine-node elements, 2 x 2 Gauss points, transverse
% shear in the criteria (roadmap X77 stage B). Module: validation (private)  |  used by: v_DL, v_DN
m = matNames(); M = libraryMaterial({m.T300}); f = {'E1','E2','G12','G13','G23','nu12','','Xt','Xc','Yt','Yc','S','ILSS'};
for k = [1:6 8:numel(x)], M.(f{k}) = x(k); end
H = defaultEnv(); H.on = false; z6 = zeros(6,1); q9 = nargin > 5 && q9;
L = makeLaminate(M,1,th,x(7)); R = cltAnalyze(M,L,z6,0,H); P = ssPlateInput(R,L,100,100,n,n,'Fixed (all DOF)');
if uniform, P.press = [1e-4 0 0 100 100]; else, P.pts = [50 50 0 0 1 0 0]; end
if q9, P.corners = [0 0; 100 0; 100 100; 0 100]; P.map = [n n]; P.order = 9; Rs = plateSolveSkew(P); else, Rs = plateSolve(P); end
lam = zeros(1,numel(crit)); g = 1/sqrt(3);
for c = 1:numel(crit)
    F = defaultFail(crit(c));
    if q9, F.tshear = true; lam(c) = plateFailurePoints(Rs,R,L,F,z6,[-g -g; g -g; g g; -g g]).lambda; else, lam(c) = djFl(Rs,R,L,F); end
end
end
