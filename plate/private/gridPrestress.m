function N0 = gridPrestress(P,g,U)
% Module: plate (private)  |  used by: plateBuckling
% membrane forces [Nx Ny Nxy] per element of the state U (laminate zones: each element's ABD); removed elements carry none
e6 = plateElemStrain(edofU(U,g.edof),g.mesh); r6 = e6*P.ABD' - P.NM(:)';
if hasZones(P), A = zoneABD(P,g); r6 = sum(reshape(A,[],6,6).*permute(e6,[1 3 2]),3); end   % laminate zones (X33): each element's ABD
N0 = r6(:,1:3); N0(~g.active,:) = 0;
end
