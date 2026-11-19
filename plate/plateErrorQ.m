function [eta,etaG,S] = plateErrorQ(PQ,Res)
% PLATEERRORQ  recovery-based (Zienkiewicz-Zhu) discretisation error estimate of a plate result on a general mesh (roadmap X52).
%   [eta,etaG,S] = plateErrorQ(PQ,Res)   PQ = plateSolveQ input, Res = its result (linear static)
%   eta   E x 1 error of each element in the energy norm [sqrt(N.mm)]: its resultants [N; M] at the element centre against the
%         field recovered at its nodes by plateSPR, measured with the laminate compliance inv(ABD)
%   etaG  global relative error sqrt(sum eta^2 / (sum eta^2 + U*)), U* = energy of the recovered field
%   S     e6 (E x 6 generalised strains at the element centres), r (E x 6 resultants), rN (nn x 6 recovered nodal resultants);
%         with PQ.As the transverse shear forces [Qx Qy] (MITC strains at the centre) are columns 7-8 and enter the norm with inv(As)
%         (Zienkiewicz and Zhu 1989 include the shear energy; roadmap X61); without PQ.As bending and membrane only;
%         rE = the element values compared at each element node (cell; 9-node: the element field at its nodes)
%   As plateErrorIndicator for the rectangular grid, but with patch recovery instead of nodal averaging. Elements at singular points
%   (point loads, re-entrant corners) are not left out: their error does not fall with refinement.
% Module: plate (public)  |  used by: validation
m = Res.mesh; S.e6 = plateQuadStrain(edofU(Res.U,Res.edof),m); S.r = S.e6*PQ.ABD';
if isfield(PQ,'NM') && ~isempty(PQ.NM), S.r = S.r - PQ.NM(:)'; end
Cm = PQ.ABD;                                      % compliance of the norm: [N; M], with the shear forces [Qx; Qy] when PQ.As is given (X61)
if isfield(PQ,'As') && ~isempty(PQ.As), S.r = [S.r quadShear(m,edofU(Res.U,Res.edof),PQ)*PQ.As']; Cm = blkdiag(PQ.ABD,PQ.As); end
S.rN = plateSPR(m,S.r); C = quadElementType(m); ne = size(C,2); S.rE = repmat({S.r},1,ne);
% exact integral of the squared nodal interpolation (Zienkiewicz-Zhu integrate the norm; a nodal average overstated the error
% by 20 % on uniform and 40 % on graded triangle meshes, roadmap X53): linear triangle, bilinear and biquadratic parallelogram;
% 9-node elements compare with their own field at the nine nodes (S.rE; the centre value alone hid their order, roadmap X61)
W = toeplitz([4 2 1 2])/36; if ne == 3, W = (ones(3) + eye(3))/12; end
if ne == 9                                         % 9-node: own field at the nodes; recovery from the 2 x 2 Gauss points (ZZ 1992 Part 1)
    g = 1/sqrt(3); Ue = edofU(Res.U,Res.edof); W = q9Weights(); S.rE = q9PointRes(m,Ue,PQ,[-1 1 1 -1 0 1 0 -1 0],[-1 -1 1 1 -1 0 1 0 0]);
    [rg,xg] = q9PointRes(m,Ue,PQ,[-g g g -g],[-g -g g g]); S.rN = q9SPR(m,rg,xg,S.rN);
end
[q,us] = errNorm(S.rN,S.rE,C,W,Cm);
eta = sqrt(m.area.*q); etaG = sqrt(sum(eta.^2)/(sum(eta.^2) + sum(m.area.*us)));
end
