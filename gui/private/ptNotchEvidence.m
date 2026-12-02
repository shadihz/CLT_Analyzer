function [o,nBad] = ptNotchEvidence(c,Res,Rec)
% PTNOTCHEVIDENCE  notched strength (one circular hole, Whitney-Nuismer) and the trust notes of resultEvidence; nBad = result types
% not validated (old GUI ptNotchEvidence).
% Module: gui (private)  |  used by: modelPlateText
o = {}; P = c.P; ns = c.p.notched;
hasNs = ns(1) > 0 && ~isempty(P.cut) && size(P.cut,1) == 1 && P.cut(1,1) == 2;
if hasNs
    n = notchedStrength(c.R,ns(1),2*P.cut(1,4),P.b,ns(2),ns(3));
    o{end+1} = sprintf('NOTCHED STRENGTH along x (Whitney-Nuismer, gross section): point stress %.4g MPa (d0 = %g mm), average stress %.4g MPa (a0 = %g mm); Kt infinite %.3g, finite width %.3g. Only as good as d0, a0: they must come from a test on this laminate.',n.PSC,ns(2),n.ASC,ns(3),n.KT,n.KTW);
end
ctx = struct('plate',true,'a',P.a,'b',P.b,'large',isfield(Res,'nl'),'rzt',isfield(Res,'psx'),'nlshear',isfield(Res,'secant'),'contact',c.p.contact, ...
    'biaxial',any(Rec.Nx < 0 & Rec.Ny < 0) || max(abs(Rec.Nxy)) > 0.1*max(abs(Rec.Nx)));
if hasNs, ctx.notch = [2*P.cut(1,4) ns(1) ns(2) ns(3) abs(P.cut(1,3) - P.b/2)]; end
ev = resultEvidence(c.R,c.L,ctx); o = [o ev.lines]; nBad = ev.nBad;
end
