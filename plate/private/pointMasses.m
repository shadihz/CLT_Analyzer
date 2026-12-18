function M = pointMasses(P,nd,locate,id)
% Module: plate (private)  |  used by: plateMass, quadMass
% mass matrix of the point masses P.masses, rows [x y m] [tonne] (roadmap X105): translational inertia m N'N on u, v, w of the nodes
% that locate(r) returns with their shape function values N (grid: the element that holds the point; general mesh: the nearest node,
% N = 1). shortcut: no rotary inertia of the attached body; add it when a model needs the body's own moment of inertia
M = sparse(nd,nd); if ~isfield(P,'masses'), return; end
for r = 1:size(P.masses,1)
    massCheck(P.masses(r,3),id,r,'point mass'); [n,N] = locate(r);
    for d = 1:3, k = 5*(n(:) - 1) + d; M(k,k) = M(k,k) + P.masses(r,3)*(N(:)*N(:)'); end %#ok<SPRIX>
end
end
