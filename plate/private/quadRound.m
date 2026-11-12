function [Res,eta,etaG,nx,ny] = quadRound(P)
% Module: plate (private)  |  used by: plateMeshAdaptQ
% one adaptive round on a general mesh: linear static solve (the solver of the convergence study, factor 1) and the patch-recovery
% error estimate (plateErrorQ)
[~,mp] = convSizeQ(P); [Res,nx,ny] = convSolveQ(P,mp,1); [eta,etaG] = plateErrorQ(P,Res);
end
