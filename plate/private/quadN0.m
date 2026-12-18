function N0 = quadN0(PQ,U,m,edof)
% Module: plate (private)  |  used by: quadBuckle
% membrane forces [Nx Ny Nxy] at the element centres of the state U (hygrothermal resultants subtracted)
N0 = plateQuadStrain(edofU(U,edof),m)*PQ.ABD';
if isfield(PQ,'NM') && ~isempty(PQ.NM), N0 = N0 - PQ.NM(:)'; end
N0 = N0(:,1:3);
end
