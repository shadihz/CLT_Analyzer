function lam = stackBuck(A,B,D,plate,loads,mn)
% Module: study (private)  |  used by: stackEval
% buckling factor of one stack (roadmap X34): galerkinBuckling (simply supported, D16 = D26 left out) with the reduced bending
% stiffness D* = D - B A^-1 B of an unsymmetric laminate, smallest over the load cases (in-plane parts)
Ds = D - B/A*B; lam = Inf;
for k = 1:size(loads,2), lam = min(lam,galerkinBuckling([Ds(1,1) Ds(1,2)+2*Ds(3,3) Ds(2,2)],plate.a,plate.b,loads(1:3,k)',mn)); end
end
