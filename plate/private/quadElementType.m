function [C,elemFn] = quadElementType(m)
% Module: plate (private)  |  used by: plateQuadAssemble
% element connectivity and element routine of a quadrilateral mesh: 9-node MITC9 (m.type 'quad9', plateQuad9) or 4-node MITC4
C = m.quads; elemFn = @quadElement;
if isfield(m,'type') && strcmp(m.type,'quad9'), C = m.elems; elemFn = @q9Element; end
end
