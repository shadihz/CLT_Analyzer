function Res = weightSum(Res,Fw,P)
% Module: plate (private)  |  used by: plateSolve, plateSolveQ
% Res.weight (roadmap X105) from the weight load Fw when there is one: force [Fx Fy Fz] [N], mass [kg] and centre of mass [x y] [mm]
% (the nodal weights along the gravity direction P.grav as point weights)
if ~any(Fw), return; end
F3 = reshape(Fw,5,[])'; F3 = F3(:,1:3); s = F3*P.grav(:)/norm(P.grav);
Res.weight = struct('force',sum(F3,1),'mass',1e3*sum(s)/norm(P.grav),'centre',[sum(Res.X(:).*s), sum(Res.Y(:).*s)]/sum(s));
end
