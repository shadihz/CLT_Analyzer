function w = weightSum(Fw,X,Y,grav)
% Module: plate (private)  |  used by: plateSolve, plateSolveQ
% summary of the weight load Fw (roadmap X105): force [Fx Fy Fz] [N], mass [kg] and centre of mass [x y] [mm] (the nodal weights
% along the gravity direction as point weights)
F3 = reshape(Fw,5,[])'; F3 = F3(:,1:3); s = F3*grav(:)/norm(grav);
w = struct('force',sum(F3,1),'mass',1e3*sum(s)/norm(grav),'centre',[X(:)'*s, Y(:)'*s]/sum(s));
end
