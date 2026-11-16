function [FI,SR,mode,FIm] = failCalc(sM,sH,eM,eH,mrow,Me,F,crit)
% Module: failure (public)  |  used by: <GUI>, failAll, failEnvelope, plateRecover
% Plane-stress first-ply failure for every ply surface (rows).
%   sM,eM : stress / mechanical strain in ply axes caused by the MECHANICAL load
%   sH,eH : stress / stress-producing strain caused by hygrothermal load (kept fixed)
%   FI    : failure index at actual state (>= 1 -> failed)
%   SR    : factor on the mechanical load at which the criterion is reached
%           (0 = already failed by hygrothermal load alone, Inf = no mechanical load)
% Criteria 1-5 are evaluated for all rows at once (failure/private: fcLimit, fcTsaiHill, fcTsaiWu, fcHashin, branchSRV; roadmap X25,
% stacked Monte Carlo evaluations); Puck (7) row by row (puckPly), the mechanism-based criterion (6) in failMech.
FIm = [];
% round-off mechanical stress / strain (e.g. the mid-plane of a symmetric laminate under pure bending) counts as zero:
% otherwise SR = allowable / 1e-14 = 1e16 instead of Inf (independent check 2026-11-13, row CS4)
sM = sM.*~(abs(sM) <= 1e-12*max([abs(sM(:)); 0])); eM = eM.*~(abs(eM) <= 1e-12*max([abs(eM(:)); 0]));
if crit == 6                         % mechanism-based criterion (scenarios)
    [FI,SR,mode,FIm] = failMech(sM,sH,eM,eH,mrow,Me,F); return
end
mrow = mrow(:); S = reshape([Me.Xt(mrow) Me.Xc(mrow) Me.Yt(mrow) Me.Yc(mrow) Me.S(mrow)],numel(mrow),5);
switch crit
    case 1   % maximum stress
        [FI,SR,mode] = fcLimit(sM,sH,S(:,[1 3 5]),S(:,[2 4 5]));
    case 2   % maximum strain (GPa -> MPa: strengths are in MPa)
        Ev = 1e3*reshape([Me.E1(mrow) Me.E2(mrow) Me.G12(mrow)],numel(mrow),3);
        [FI,SR,mode] = fcLimit(eM,eH,S(:,[1 3 5])./Ev,S(:,[2 4 5])./Ev);
    case 3   % Tsai-Hill
        [FI,SR,mode] = fcTsaiHill(sM,sH,S);
    case 4   % Tsai-Wu
        [FI,SR,mode] = fcTsaiWu(sM,sH,S,F.f12);
    case 5   % Hashin (2-D)
        [FI,SR,mode] = fcHashin(sM,sH,S);
    case 7   % Puck: fibre fracture and the action-plane inter-fibre criterion (roadmap X56); maximum stress without p+ / p-
        nr = numel(mrow); FI = zeros(nr,1); SR = FI; mode = cell(nr,1);
        for r = 1:nr, [FI(r),SR(r),mode{r}] = puckPly(sM(r,:)',sH(r,:)',S(r,:),Me,mrow(r)); end
end
end
