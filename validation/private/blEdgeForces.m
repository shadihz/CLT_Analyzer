function pts = blEdgeForces(m,q)
% consistent nodal forces of the in-plane tension q [N/mm] on the edge x = a of a mesh with straight edges (point-load rows of plateSolveQ)
a = max(m.X(:,1)); idn = find(abs(m.X(:,1) - a) < 1e-9); [ys,o] = sort(m.X(idn,2)); idn = idn(o); dy = diff(ys);
pts = [m.X(idn,:) q*([dy;0] + [0;dy])/2 zeros(numel(idn),4)];
end
