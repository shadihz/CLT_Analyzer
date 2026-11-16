function [FI,SR,md] = puckPly(sm,sh,st,Me,i)
% Module: failure (private)  |  used by: failCalc
% Puck's criterion for one ply surface (criterion 7, roadmap X56): fibre fracture effort s1 / Xt or -s1 / Xc and the inter-fibre
% effort of puckIFF (Puck and Schuermann 1998 Table 1); FI = the larger effort (1 at fracture). sm, sh mechanical and hygrothermal
% ply stresses (3 x 1), st = [Xt Xc Yt Yc S], Me.pp(i), Me.pm(i) = p+, p-. SR = the factor on sm at which the effort of sh + SR sm reaches 1 (sh
% held; 1 / FI without sh: the efforts are proportional to the stress). Without Puck parameters: maximum stress, and md says so.
p = [0 0]; if isfield(Me,'pp'), p = [Me.pp(i) Me.pm(i)]; end
if ~all(p > 0)
    [FI,SR,md] = maxLimit(sm,sh,st([1 3 5]),st([2 4 5])); md = [md ' (no Puck parameters: maximum stress)']; return
end
[FI,md] = puckEffort(sm + sh,st,p);
if ~any(sm), SR = inf; return; end
if ~any(sh), SR = 1/FI; return; end
if puckEffort(sh,st,p) >= 1, SR = 0; return; end
hi = 1/max(puckEffort(sm,st,p),realmin); k = 0;
while puckEffort(sh + hi*sm,st,p) < 1 && k < 60, hi = 2*hi; k = k + 1; end     % convex in the factor: one crossing
SR = inf; if k < 60, SR = fzero(@(x) puckEffort(sh + x*sm,st,p) - 1,[0 hi],optimset('TolX',1e-15*hi)); end
end
