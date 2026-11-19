function [lam,M,L,P] = dlLam(x,th,n,uniform,crit)
% first-ply failure loads [N] (criteria crit) of Lin 2000's clamped 100 mm plate, lay-up th, n x n mesh, centre point load or uniform
% load (total load 1 N), at the inputs x = [E1 E2 G12 G13 G23 nu12 t Xt Xc Yt Yc S] (GPa, mm, MPa); M, L, P (unit load) for reliability.
% Module: validation (private)  |  used by: v_DL
m = matNames(); M = libraryMaterial({m.T300}); f = {'E1','E2','G12','G13','G23','nu12','','Xt','Xc','Yt','Yc','S'};
for k = [1:6 8:12], M.(f{k}) = x(k); end
H = defaultEnv(); H.on = false; z6 = zeros(6,1);
L = makeLaminate(M,1,th,x(7)); R = cltAnalyze(M,L,z6,0,H); P = ssPlateInput(R,L,100,100,n,n,'Fixed (all DOF)');
if uniform, P.press = [1e-4 0 0 100 100]; else, P.pts = [50 50 0 0 1 0 0]; end
Rs = plateSolve(P); lam = zeros(1,numel(crit));
for c = 1:numel(crit), lam(c) = djFl(Rs,R,L,defaultFail(crit(c))); end
end
