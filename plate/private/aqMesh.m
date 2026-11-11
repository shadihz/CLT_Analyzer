function L = aqMesh(L,m,hole,isNotch)
% Module: plate (private)  |  used by: plateAccuracyQ
% discretisation lines of a mapped mesh: kind, element and node counts, sizes, aspect ratio, angles (warning below 20 degrees)
L{end+1} = 'Discretisation:';
ar = zeros(m.E,1); C = m.quads; isT = isfield(m,'type') && strcmp(m.type,'tri3'); if isT, C = m.elems; end, nc = size(C,2);   % triangles: their own three edges
for e = 1:m.E
    xy = m.X(C(e,:),:); s = sqrt(sum((xy([2:nc 1],:) - xy).^2,2)); ar(e) = max(s)/min(s);
end
mshTxt = 'mapped mesh (hole follows the exact circle)'; if isT, el = 'MITC3'; if isfield(m,'plus') && m.plus, el = 'MITC3+'; end, mshTxt = ['triangle mesh, ' el ' (free outline; holes as polygons)']; elseif isinf(hole(1)), mshTxt = 'quadrilateral mesh (straight edges, exact outline)'; elseif isNotch, mshTxt = 'mapped mesh (notch flanks and root follow the exact shape)'; end
L{end+1} = sprintf(['  - ' mshTxt ': %d elements, %d nodes, element size %.3g..%.3g mm (square root of area), max aspect ratio %.1f, minimum angle %.1f deg, maximum angle %.1f deg.'], ...
    m.E,m.nn,sqrt(min(m.area)),sqrt(max(m.area)),max(ar),m.minAngle,m.maxAngle);
if m.minAngle < 20, L{end+1} = '  - WARNING: elements with a minimum angle below 20 degrees (hole close to an edge or strongly skewed corner): refine or reshape; accuracy is reduced there.'; end
end
