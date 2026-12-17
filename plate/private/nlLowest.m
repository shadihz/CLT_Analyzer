function [mu,phi,K] = nlLowest(c,U,lam)
% Module: plate (private)  |  used by: nlCritical
% eigenvalue mu of the tangent K closest to zero at the state (U, lam), its eigenvector phi (free DOF) and K (roadmap X102)
[~,K] = c.res(U,lam); [phi,mu] = eigs((K + K')/2,1,'smallestabs');
end
