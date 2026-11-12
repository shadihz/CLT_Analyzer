function M = quadMass(PQ,m)
% Module: plate (private)  |  used by: quadModal, quadTransient
% consistent mass matrix of a general mesh (quadMG) after checking the mass per area PQ.I: it must be positive definite (rotary inertia included)
if ~isfield(PQ,'I') || ~(PQ.I(1) > 0 && PQ.I(3) > 0) || PQ.I(2)^2 >= PQ.I(1)*PQ.I(3)
    error('plateEigQ:inertia','Natural frequencies and the transient response need the mass per area: give PQ.I = plateInertia(R,L,M).');
end
M = quadMG(m,PQ.I,[]);
end
