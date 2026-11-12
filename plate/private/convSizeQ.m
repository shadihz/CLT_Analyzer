function [nel0,mp,note] = convSizeQ(P)
% Module: plate (private)  |  used by: plateHoleConvergence
% size of the coarsest mesh of the convergence study on a general mesh (elements; estimated on the free outline), its map numbers
% [n1 n2 nr grade] and the note of the study
mp = [1 1 1 0]; if isfield(P,'map'), mp(1:numel(P.map)) = P.map(:)'; end
note = 'Mapped / quadrilateral mesh: the hole is exact on every level, so the estimates are clean. The failure index at the clamped edge or at the hole edge may still not converge.';
if isfield(P,'triOn') && P.triOn
    nel0 = ceil(2.4*polyarea(P.outline(:,1),P.outline(:,2))/P.tri(1)^2);      % equilateral triangles of side h: area / (0.433 h^2)
    note = 'Free outline on a triangle mesh: each level is a new mesh of half the element size (not a split of the coarser one), so a sequence may wobble a little; holes are polygons that approach the circle with refinement. The failure index at a clamped edge, a corner or a hole edge may not converge.';
elseif isfield(P,'quadOn') && P.quadOn
    nel0 = mp(1)*mp(2);
elseif ~isempty(P.cut) && P.cut(1,1) == 3
    nel0 = (2*mp(1) + mp(2))*mp(3);
else
    nel0 = 2*(mp(1) + mp(2))*mp(3);
end
end
