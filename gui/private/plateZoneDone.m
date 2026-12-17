function pr = plateZoneDone(pr,m,P,Res)
% PLATEZONEDONE  a static result of a plate with laminate zones (roadmap X33 stage B): first-ply load factor of every element with
% its zone's laminate (plateZoneFailure; a mechanism or Puck criterion is evaluated as Tsai-Wu); no ply recovery (it takes one
% laminate), so the ply field maps stay empty and the report lists the zones.
% Module: gui (private)  |  used by: plateStatic
r = m.res; F = r.F; if F.crit > 5, F.crit = 4; end
restr = any(arrayfun(@(c) c.dof(1) || c.dof(2),P.cons));
pr.zone = struct('ff',plateZoneFailure(Res,r.M,[{r.L} {P.zones.L}],F),'crit',F.crit);
pr.lin = plateLinearityCheck(Res,r.R.h,restr); pr.P = P; pr.Res = Res; pr.Rec = []; pr.ff = []; pr.tt = Res.tt;
end
