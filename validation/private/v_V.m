function [rows,ws] = v_V(rows)
% V. large deflection on quadrilateral meshes (roadmap B3 stage S5)
fx_ = fixture('T'); AQ = fx_.AQ; BQ = fx_.BQ; LQ = fx_.LQ; RQl = fx_.RQl; consQ = fx_.consQ; qQ = fx_.qQ;
fx_ = fixture('U'); FU = fx_.FU;
PV = ssPlateInput(RQl,LQ,AQ,BQ,30,20,'Fixed (all DOF)'); PV.press = [qQ 0 0 AQ BQ]; PV.nlin = struct('on',true,'steps',6,'tol',1e-6,'maxit',30);
mV = plateMesh(PV); [XV,YV] = ndgrid(mV.xs,mV.ys); mVq = plateQuadMesh([XV(:) YV(:)],mV.nodes);
RsV = plateSolve(PV); RqV = plateSolveQ(struct('mesh',mVq,'ABD',PV.ABD,'As',PV.As,'cons',PV.cons,'press',PV.press,'nlin',PV.nlin));
rows(end+1,:) = rec('V1 large deflection, quad solver on a rectangular mesh equals plateSolve: max |w| difference / max |w|',0,max(abs(RqV.w - RsV.w(:)))/max(abs(RsV.w(:))),1e-7,'same element, same Newton scheme');
RecVs = plateRecover(RsV,RQl,LQ,FU,zeros(6,1)); RecVq = plateRecover(RqV,RQl,LQ,FU,zeros(6,1)); ffV = plateFailureLoad(RsV,RecVs,RQl,LQ,FU,zeros(6,1)); ffVq = plateFailureLoad(RqV,RecVq,RQl,LQ,FU,zeros(6,1));
rows(end+1,:) = rec('V2 large deflection, first-ply failure load factor on the quad mesh equals the structured one',ffV.lambda,ffVq.lambda,1e-6,'load history based');
rows(end+1,:) = rec('V3 large deflection on the quad mesh: vertical equilibrium |loads + reactions|/|loads|',0,abs(RqV.sumLoad(3) + RqV.sumReact(3))/abs(RqV.sumLoad(3)),1e-6,'internal force vector at the solution');
PH = struct('a',AQ,'b',BQ,'ABD',PV.ABD,'As',PV.As,'cons',consQ,'press',PV.press,'pts',zeros(0,7),'lines',zeros(0,6),'ipatch',zeros(0,6),'NM',zeros(6,1),'stab',true,'cut',[2 150 100 100/3 0],'map',[24 16 12 1.5],'nlin',PV.nlin);
RhN = plateSolveHole(PH); PH.nlin.on = false; RhL = plateSolveHole(PH);
rows(end+1,:) = rec('V4 hole plate, large deflection: max |w| well below the linear value (stiffening, ratio < 0.1) (1 = yes)',1,double(max(abs(RhN.w))/max(abs(RhL.w)) < 0.1),0,'membrane action');
rows(end+1,:) = rec('V5 hole plate, large deflection: max |w| [mm] on the 24-16-12 mesh (regression value from the converged study, 4.4349 +- 0.5 %)',4.4349,max(abs(RhN.w)),0.005,'Richardson limit 4.4349 (order 1.7)');
ws = struct();
end
