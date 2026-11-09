function [sl,NMv] = quadSurfaceLoads(PQ)
% Module: plate (private)  |  used by: plateQuadAssemble
% surface loads as rows [qx qy qz x1 y1 x2 y2] (pressure and in-plane patches) and the hygrothermal resultants NMv (6 x 1)
NMv = zeros(6,1); if isfield(PQ,'NM') && ~isempty(PQ.NM), NMv = PQ.NM(:); end      % hygrothermal resultants [N; M]: load = int B'*NM dA
sl = zeros(0,7);
if isfield(PQ,'press') && ~isempty(PQ.press), sl = [sl; zeros(size(PQ.press,1),2) PQ.press]; end
if isfield(PQ,'ipatch') && ~isempty(PQ.ipatch), sl = [sl; PQ.ipatch(:,1:2) zeros(size(PQ.ipatch,1),1) PQ.ipatch(:,3:6)]; end
end
