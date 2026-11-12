function [Ke,fe,Tb] = t3pElement(xy,PQ,NMv,sl,tol)
% Module: plate (private)  |  used by: quadElementType
% stiffness and load vector (15 corner DOF) of one MITC3+ element (xy 3 x 2; Lee, Lee and Bathe 2014): 7-point rule (exact to degree 5:
% the bubble curvature terms are of degree 4), then the two bubble rotations are condensed out at element level; loads as t3Element
q = sqrt(15); a = (6 - [q -q])/21; w = [9/40, (155 - [q q q -q -q -q])/1200];
rp = [1/3 1/3; a(1) a(1); 1 - 2*a(1) a(1); a(1) 1 - 2*a(1); a(2) a(2); 1 - 2*a(2) a(2); a(2) 1 - 2*a(2)];
K = zeros(17); fe = zeros(15,1); i = 1:15; b = 16:17;
for g = 1:7
    [B,Bs,A,N] = plateT3pB(xy,rp(g,1),rp(g,2));
    K = K + w(g)*A*(B'*PQ.ABD*B + Bs'*PQ.As*Bs);
    fe = fe + w(g)*A*(B(:,i)'*NMv + t3SurfLoad(N,xy,sl,tol));   % the bubble carries no load: its gradient integrates to zero
end
Tb = -(K(b,b)\K(b,i)); Ke = K(i,i) + K(i,b)*Tb;      % Tb: bubble rotations from the corner DOF (shear recovery, roadmap X61)
end
