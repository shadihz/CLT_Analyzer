function [eta,etaG,S] = plateErrorQ(PQ,Res)
% PLATEERRORQ  recovery-based (Zienkiewicz-Zhu) discretisation error estimate of a plate result on a general mesh (roadmap X52).
%   [eta,etaG,S] = plateErrorQ(PQ,Res)   PQ = plateSolveQ input, Res = its result (linear static)
%   eta   E x 1 error of each element in the energy norm [sqrt(N.mm)]: its resultants [N; M] at the element centre against the
%         field recovered at its nodes by plateSPR, measured with the laminate compliance inv(ABD)
%   etaG  global relative error sqrt(sum eta^2 / (sum eta^2 + U*)), U* = energy of the recovered field
%   S     e6 (E x 6 generalised strains at the element centres), r (E x 6 resultants), rN (nn x 6 recovered nodal resultants);
%         with PQ.As the transverse shear forces [Qx Qy] (MITC strains at the centre) are columns 7-8 and enter the norm with inv(As)
%         (Zienkiewicz and Zhu 1989 include the shear energy; roadmap X61); without PQ.As bending and membrane only
%   As plateErrorIndicator for the rectangular grid, but with patch recovery instead of nodal averaging. Elements at singular points (point loads, re-entrant corners) are not left out: their error does not fall with
%   refinement. On 9-node meshes only the centre value of each element is used.
% Module: plate (public)  |  used by: validation
m = Res.mesh; S.e6 = plateQuadStrain(Res.U(Res.edof),m); S.r = S.e6*PQ.ABD';
if isfield(PQ,'NM') && ~isempty(PQ.NM), S.r = S.r - PQ.NM(:)'; end
Cm = PQ.ABD;                                      % compliance of the norm: [N; M], with the shear forces [Qx; Qy] when PQ.As is given (X61)
if isfield(PQ,'As') && ~isempty(PQ.As), S.r = [S.r quadShear(m,Res.U(Res.edof),PQ)*PQ.As']; Cm = blkdiag(PQ.ABD,PQ.As); end
S.rN = plateSPR(m,S.r); C = quadElementType(m); ne = size(C,2); q = zeros(m.E,1); us = q;
% exact integral of the squared nodal interpolation (Zienkiewicz-Zhu integrate the norm; a nodal average overstated the error
% by 20 % on uniform and 40 % on graded triangle meshes, roadmap X53): linear triangle, bilinear parallelogram
% shortcut: 9-node elements keep the nodal average; use the 3 x 3 Gauss rule if their estimate is needed accurately
W = eye(ne)/ne; if ne == 3, W = (ones(3) + eye(3))/12; elseif ne == 4, W = toeplitz([4 2 1 2])/36; end
d = cell(1,ne); g = d; for i = 1:ne, g{i} = S.rN(C(:,i),:); d{i} = g{i} - S.r; end
for i = 1:ne
    for j = find(W(i,:))
        q = q + W(i,j)*sum((d{i}/Cm).*d{j},2); us = us + W(i,j)*sum((g{i}/Cm).*g{j},2);
    end
end
eta = sqrt(m.area.*q); etaG = sqrt(sum(eta.^2)/(sum(eta.^2) + sum(m.area.*us)));
end
