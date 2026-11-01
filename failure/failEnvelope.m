function [X,Y,psi,rad] = failEnvelope(M,L,H,F,crit)
% Module: failure (public)  |  used by: <GUI>
% first-ply failure envelope in the (Nx,Ny) plane (Nxy = M = 0), by superposition
R1 = cltAnalyze(M,L,[1;0;0;0;0;0],0,H);
R2 = cltAnalyze(M,L,[0;1;0;0;0;0],0,H);
psi = 0:4:360; X = nan(size(psi)); Y = X; rad = X;
for j = 1:numel(psi)
    c = cosd(psi(j)); s = sind(psi(j));
    [~,sr] = failCalc(c*R1.sigMm + s*R2.sigMm,R1.sigMh,c*R1.epsMm + s*R2.epsMm,R1.epsMh, ...
        R1.mrow,R1.Me,F,crit);
    v = min(sr);
    if isfinite(v), X(j) = v*c; Y(j) = v*s; rad(j) = v; end
end
end
