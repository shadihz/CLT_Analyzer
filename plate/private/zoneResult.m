function z = zoneResult(P,g,U)
% Module: plate (private)  |  used by: plateSolve
% laminate zones of a solved plate (roadmap X33 stage B): zone id and resultants [Nx Ny Nxy Mx My Mxy] of every element
% (element-centroid strains times the element's own ABD), for plateZoneFailure
[ABDe,~,id] = zoneABD(P,g); e6 = plateElemStrain(edofU(U,g.edof),g.mesh);
z = struct('id',id,'N',sum(reshape(ABDe,[],6,6).*permute(e6,[1 3 2]),3));
end
