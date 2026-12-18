function M = quadMass(PQ,m)
% Module: plate (private)  |  used by: quadModal, quadTransient, plateQuadAssemble
% consistent mass matrix of a general mesh (quadMG) after checking the mass per area PQ.I: it must be positive definite (rotary inertia
% included); plus the mass patches PQ.mpatch and the point masses PQ.masses on the nearest node (roadmap X105)
if ~isfield(PQ,'I') || ~(PQ.I(1) > 0 && PQ.I(3) > 0) || PQ.I(2)^2 >= PQ.I(1)*PQ.I(3)
    error('plateEigQ:inertia','Natural frequencies and the transient response need the mass per area: give PQ.I = plateInertia(R,L,M).');
end
I = reshape(PQ.I,1,3); if isfield(PQ,'mpatch') && ~isempty(PQ.mpatch), [xg,yg,wg] = quadGauss(m); I = elemInertia(PQ,repmat(I,m.E,1),xg,yg,wg,sum(wg,2),'plateQuadAssemble'); end
M = quadMG(m,I,[]) + pointMasses(PQ,5*m.nn,@(r) deal(quadPointNode(m,PQ.masses(r,1),PQ.masses(r,2),'plateQuadAssemble:pointMass',r,'Point mass'),1),'plateQuadAssemble');
end
