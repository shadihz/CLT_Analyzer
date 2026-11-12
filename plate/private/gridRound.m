function [Res,eta,etaG,nx,ny] = gridRound(P)
% Module: plate (private)  |  used by: plateMeshAdapt
% one adaptive round on the rectangular grid: linear static solve and the nodal-averaging error estimate (plateErrorIndicator)
Res = plateSolve(P); [eta,etaG] = plateErrorIndicator(P,Res); nx = P.nx; ny = P.ny;
end
