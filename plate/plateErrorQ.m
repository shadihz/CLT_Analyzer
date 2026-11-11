function [eta,etaG,S] = plateErrorQ(PQ,Res)
% PLATEERRORQ  recovery-based (Zienkiewicz-Zhu) discretisation error estimate of a plate result on a general mesh (roadmap X52).
%   [eta,etaG,S] = plateErrorQ(PQ,Res)   PQ = plateSolveQ input, Res = its result (linear static)
%   eta   E x 1 error of each element in the energy norm [sqrt(N.mm)]: its resultants [N; M] at the element centre against the
%         field recovered at its nodes by plateSPR, measured with the laminate compliance inv(ABD)
%   etaG  global relative error sqrt(sum eta^2 / (sum eta^2 + U*)), U* = energy of the recovered field
%   S     e6 (E x 6 generalised strains at the element centres), r (E x 6 resultants), rN (nn x 6 recovered nodal resultants)
%   As plateErrorIndicator for the rectangular grid, but with patch recovery instead of nodal averaging. Transverse shear is not
%   included; elements at singular points (point loads, re-entrant corners) are not left out: their error does not fall with
%   refinement. On 9-node meshes only the centre value of each element is used.
% Module: plate (public)  |  used by: validation
m = Res.mesh; S.e6 = plateQuadStrain(Res.U(Res.edof),m); S.r = S.e6*PQ.ABD';
if isfield(PQ,'NM') && ~isempty(PQ.NM), S.r = S.r - PQ.NM(:)'; end
S.rN = plateSPR(m,S.r); C = quadElementType(m); ne = size(C,2); q = zeros(m.E,1); us = q;
for i = 1:ne
    Rn = S.rN(C(:,i),:); d = Rn - S.r; q = q + sum((d/PQ.ABD).*d,2)/ne; us = us + sum((Rn/PQ.ABD).*Rn,2)/ne;
end
eta = sqrt(m.area.*q); etaG = sqrt(sum(eta.^2)/(sum(eta.^2) + sum(m.area.*us)));
end
