function pr = plateStatic(pr,m)
% PLATESTATIC  static or transient plate solve, recovery, linearity check (large deflection: against the linear solution) and the
% first-ply failure load (old GUI solvePlate, runTransient).
% Module: gui (private)  |  used by: modelPlateSolve
P = pr.P; r = m.res; p = m.plate;
if strcmp(pr.kind,'transient')
    P.analysis = 'transient'; t = p.trans; P.trans = struct('hist',t.hist,'td',t.td,'T',t.T,'dt',t.dt,'zeta',t.zeta/100,'probe',[]);
end
tic; Res = plateRunMesh(P); Res.tt = toc; Res.sig = plateSig(m,P);
if ~isempty(P.zones), pr = plateZoneDone(pr,m,P,Res); return; end   % laminate zones (X33): no ply recovery
Rec = plateRecover(Res,r.R,r.L,r.F,P.NM); restr = any(arrayfun(@(c) c.dof(1) || c.dof(2),P.cons));
if P.nlin.on && strcmp(pr.kind,'static')                % large deflection: the linear solution shows how wrong it would be
    Pl = P; Pl.nlin.on = false; Pl.nlin.imp = 0; pr.resLin = plateRunMesh(Pl);
    pr.lin = plateLinearityCheck(pr.resLin,r.R.h,restr); pr.lin.overActual = 100*(abs(Res.nl.lambda(end))*max(abs(pr.resLin.w(:)))/max(abs(Res.w(:))) - 1);   % at the load of the last step (X91; 1 = full load)
else
    pr.lin = plateLinearityCheck(Res,r.R.h,restr);
end
pr.ff = plateFailureLoad(Res,Rec,r.R,r.L,r.F,P.NM);
pr.P = P; pr.Res = Res; pr.Rec = Rec; pr.tt = Res.tt;
end
