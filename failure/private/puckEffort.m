function [f,md] = puckEffort(s,st,p)
% Module: failure (private)  |  used by: puckPly
% Puck stress exposure of ply stress s = [s1 s2 t21]: the larger of the fibre effort (s1 / Xt or -s1 / Xc) and the inter-fibre effort
% of puckIFF; md names the governing part. st = [Xt Xc Yt Yc S], p = [p+ p-]
ff = s(1)/st(1); fd = 'tension'; if s(1) < 0, ff = -s(1)/st(2); fd = 'compression'; end
[fi,mo,th] = puckIFF(s(2),s(3),st(3),st(4),st(5),p); f = max(ff,fi); ab = 'ABC';
if ff >= fi, md = ['Fibre fracture (' fd ')']; else, md = sprintf('Inter-fibre fracture, mode %s (fracture angle %.0f deg)',ab(mo),th); end
end
