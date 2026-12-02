function [o,fm,ie,sm,is] = ptFailMax(c,Rec)
% PTFAILMAX  failure check header: largest failure index and smallest strength ratio (old GUI ptFailMax).
% Module: gui (private)  |  used by: modelPlateText
cn = critNames(); o = {'',sprintf('FAILURE CHECK (%s, ply stresses at element centroids, both ply surfaces):',cn{c.F.crit})};
[fm,ie] = max(Rec.FImax); [sm,is] = min(Rec.SRmin); pl = Rec.crit(ie);
o{end+1} = sprintf('  max FI = %.3f  in element %d at (x=%.1f, y=%.1f), ply %d (%g%s)  -> %s',fm,ie,Rec.xc(ie),Rec.yc(ie),pl,c.L.th(pl),char(176),ternary(fm >= 1,'FAILED','safe'));
end
