function [f,R1,R2,R3,K] = glAdd(F,s)
% Module: plate (private)  |  used by: plateNLAssemble, plateNLAssembleQ, nlShearTangent
% contributions of the Green-Lagrange in-plane terms (roadmap X86; F from glTerms) for the membrane forces s(:,1:3) = [Nx Ny Nxy] (E x 3):
% f = sum_k (tx Nx + ty Nxy) G1 + (ty Ny + tx Nxy) G2 (internal force, E x ne), R1..R3 = the membrane rows they add to Bbar (E x ne:
% tx G1, ty G2, ty G1 + tx G2) and K = sum_k G' [Nx Nxy; Nxy Ny] G (geometric stiffness, ne x ne x E). All 0 for an empty F.
f = 0; R1 = 0; R2 = 0; R3 = 0; K = 0; E = size(s,1);
for k = 1:numel(F)
    a = F(k); G1 = a.G1 + zeros(E,1); G2 = a.G2 + zeros(E,1);
    f = f + (a.tx.*s(:,1) + a.ty.*s(:,3)).*G1 + (a.ty.*s(:,2) + a.tx.*s(:,3)).*G2;
    R1 = R1 + a.tx.*G1; R2 = R2 + a.ty.*G2; R3 = R3 + a.ty.*G1 + a.tx.*G2;
    P1 = permute(G1,[2 3 1]); P2 = permute(G2,[2 3 1]); n = @(c) reshape(s(:,c),1,1,E);
    K = K + n(1).*pagemtimes(P1,'none',P1,'transpose') + n(2).*pagemtimes(P2,'none',P2,'transpose') ...
        + n(3).*(pagemtimes(P1,'none',P2,'transpose') + pagemtimes(P2,'none',P1,'transpose'));
end
end
