function [xg,yg,wg] = quadGauss(m)
% Module: plate (private)  |  used by: quadMass
% coordinates and weights (E x points) of the integration points of quadPoints on every element of a general mesh
C = quadElementType(m);
for e = m.E:-1:1
    xy = m.X(C(e,:),:); [N,~,~,w] = quadPoints(xy);
    xg(e,:) = N*xy(:,1); yg(e,:) = N*xy(:,2); wg(e,:) = w;
end
end
