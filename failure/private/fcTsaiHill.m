function [FI,SR,mode] = fcTsaiHill(sm,sh,S)
% Module: failure (private)  |  used by: failCalc
% Tsai-Hill for every row; S = [Xt Xc Yt Yc S] per row (with the transverse shear strengths [.. R S13], X77); X, Y follow the sign of
% the stress; SR = smallest of the four sign branches
s = sm + sh; z = zeros(size(sm,1),2);
P = @(X,Y) [1./X.^2, -1./(2*X.^2), 1./Y.^2, 1./S(:,5:end).^2];
n = size(S,1); col = @(c) S(sub2ind(size(S),(1:n)',c));                % per row: column 1 / 2 Xt / Xc, 3 / 4 Yt / Yc
FI = qformV(P(col(1 + (s(:,1) < 0)),col(3 + (s(:,2) < 0))),s,s);
SR = min([branchSRV(P(S(:,1),S(:,3)),z,sm,sh,[1 1]), branchSRV(P(S(:,1),S(:,4)),z,sm,sh,[1 -1]), ...
    branchSRV(P(S(:,2),S(:,3)),z,sm,sh,[-1 1]), branchSRV(P(S(:,2),S(:,4)),z,sm,sh,[-1 -1])],[],2);
mode = repmat({'Combined (Tsai-Hill)'},size(sm,1),1);
end
