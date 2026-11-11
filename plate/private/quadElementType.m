function [C,elemFn] = quadElementType(m)
% Module: plate (private)  |  used by: plateQuadAssemble
% element connectivity and element routine of the mesh: 9-node MITC9 (m.type 'quad9', plateQuad9), 3-node MITC3 (m.type 'tri3',
% plateTriMesh) or 4-node MITC4
C = m.quads; elemFn = @quadElement;
if isfield(m,'type') && strcmp(m.type,'quad9'), C = m.elems; elemFn = @q9Element; end
if isfield(m,'type') && strcmp(m.type,'tri3'), C = m.elems; elemFn = @t3Element; end   % 3-node MITC3 (plateTriMesh, roadmap B4)
if isequal(elemFn,@t3Element) && isfield(m,'plus') && m.plus, elemFn = @t3pElement; end   % MITC3+ (m.plus = true, roadmap X54)
end
