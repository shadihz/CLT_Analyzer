function [info,bs,Ut,lt,prev,n] = nlSwitch(c,info,bs,cp,Ut,lt,prev,n)
% Module: plate (private)  |  used by: nlCritical
% branch switching at the bifurcation cp = {Uc, lc, phi, q} (roadmap X102; Wagner and Wriggers 1988, eigenvector injection): one
% arc-length step of the length of the step that crossed the point, with the existing corrector (nlArcCorrect). Arriving on the
% primary branch (prev nearly orthogonal to phi) the predictor is bs.sign dl phi / |phi| (largest entry positive) with no load change;
% arriving along phi (on a buckled branch) it is the primary tangent q (= K \ Ff just before the point) without its phi part, with a
% rising load. Tried with dl, dl / 2, dl / 4; then the path goes on as before (warning). On success the last stored step is replaced by
% the critical state, the first state of the new branch is stored, info.switched gets [lambda step of the critical state]
[Uc,lc,phi,q] = cp{:}; dl = norm(prev); ph = phi/norm(phi);
if abs(prev'*ph) > 0.5*dl, q = q - ph*(ph'*q); DU = q/norm(q); Dl = 1/norm(q);
else, [~,i] = max(abs(phi)); DU = bs.sign*sign(phi(i))*ph; Dl = 0; end
for f = [1 0.5 0.25]
    [Us,ls,ok,it,U] = nlArcCorrect(c,Uc,lc,f*dl*DU,f*dl*Dl,f*dl);
    if ok, break; end
end
if ~ok, warning('plateSolve:branchFailed','Branch switching failed at load factor %.4g; the path goes on along the same branch.',lc); return; end
info.steps = info.steps - 1; info.lambda(end) = []; info.iter(end) = []; info.wmax(end) = []; info.e6hist(end) = []; info.Uhist(end) = [];
[~,~,Ucf] = c.res(Uc,lc); info = nlRecord(info,c,Ucf,lc,0); info.switched(end+1,:) = [lc info.steps];
info = nlRecord(info,c,U,ls,it - 1); bs.sw = true; Ut = Us; lt = ls; prev = Us - Uc; n = nlInertia(c,Us,ls);
end
