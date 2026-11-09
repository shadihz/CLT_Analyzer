function [Kf,uv,ks] = plateStab(P,amode,fixed,dK,g,map,Kf)
% Module: plate (private)  |  used by: plateSolve
% weak in-plane stabilisation springs (P.stab, not for free vibration): stiffness ks = 1e-9 x mean u diagonal of the used nodes
% on the free u, v DOF uv
uv = []; ks = 0;
if ~P.stab || strcmp(amode,'modal'), return; end
nd = g.nd;
uv = find(~fixed(1:nd) & (mod((1:nd)'-1,5) < 2));
du_ = dK(1:5:end); ks = 1e-9*mean(du_(g.used));
Kf = Kf + sparse(map(uv),map(uv),ks,size(Kf,1),size(Kf,2));
end
