function [N,Gx,Gy,w] = quadPoints(xy)
% Module: plate (private)  |  used by: quadMG
% integration points of one element of a general mesh for the mass and geometric matrices: N shape functions (points x nodes),
% Gx, Gy their x and y derivatives, w weights (area). The element follows from the number of nodes: 4 (2 x 2 Gauss), 9 (3 x 3 Gauss),
% 3 (the three edge centres: exact for the linear triangle; MITC3+ uses the same, its condensed bubble carries no mass)
nen = size(xy,1); g = 1/sqrt(3); h = sqrt(3/5);
pts = {[.5 0; .5 .5; 0 .5],[-g -g; g -g; g g; -g g],[],[],[],[],[kron([-h;0;h],ones(3,1)) repmat([-h;0;h],3,1)]}; pts = pts{nen - 2};
wt = {ones(3,1)/3,ones(4,1),[],[],[],[],kron([5;8;5],[5;8;5])/81}; wt = wt{nen - 2};
np = size(pts,1); N = zeros(np,nen); Gx = N; Gy = N; w = zeros(np,1);
for k = 1:np
    if nen == 3, [B,~,dJ,N(k,:)] = plateT3B(xy,pts(k,1),pts(k,2));
    elseif nen == 4, [B,~,dJ] = plateQuadB(xy,pts(k,1),pts(k,2)); N(k,:) = plateQuadShape(pts(k,1),pts(k,2));
    else, [B,~,dJ,N(k,:)] = plateQ9B(xy,pts(k,1),pts(k,2));
    end
    Gx(k,:) = B(1,1:5:end); Gy(k,:) = B(2,2:5:end); w(k) = wt(k)*dJ;   % row 1 of B is d/dx on u, row 2 d/dy on v: the shape gradients
end
end
