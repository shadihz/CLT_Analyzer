function [rows,ws] = v_AQ(rows)
% AQ. edge line loads and in-plane patch loads on the quadrilateral meshes (roadmap B8, found by the user: V-notch, exact mesh, edge load)
fx_ = fixture('AL'); LL = fx_.LL; RL = fx_.RL;
fx_ = fixture('Q'); PQ = fx_.PQ;
mQ = plateHoleMesh(100,80,50,40,15,8,8,4,1.5); [PQ1,qQ] = edgeTensionInput(RL,LL,100,80,mQ); PQ1.cut = [2 50 40 15 0]; PQ1.map = [8 8 4 1.5];
PQ2 = PQ1; PQ2.pts = zeros(0,7); PQ2.lines = [2 0 0 qQ 0 0]; RQ1 = plateSolveHole(PQ1); RQ2 = plateSolveHole(PQ2);
rows(end+1,:) = rec('AQ1 hole on the exact mesh: an edge line load gives the displacements of the hand-made nodal forces (max difference / max |u|)',0,max(abs([RQ2.u; RQ2.v] - [RQ1.u; RQ1.v]))/max(abs(RQ1.u)),1e-10,'consistent nodal forces');
fQ = @(PQ) reshape(sum(reshape(PQ,5,[]),2),1,5); sQ = struct('mesh',mQ,'ABD',RL.ABD,'As',shearStiffness(RL,LL,5/6),'lines',[2 13.3 61.7 10 0 0]); [~,FQ] = plateQuadAssemble(sQ); FQs = fQ(FQ);
rows(end+1,:) = rec('AQ2 part of an edge, ends inside elements: total force = q (s2 - s1) [N]',10*(61.7 - 13.3),FQs(1),1e-12,'clipped per mesh edge');
mN = plateNotchMesh(200,100,100,30,60,2,8,8,6,1.5); sN = sQ; sN.mesh = mN; sN.lines = [3 0 0 10 0 0]; [~,FN] = plateQuadAssemble(sN); FNs = fQ(FN);
rows(end+1,:) = rec('AQ3 notch open on the loaded edge: no load on the mouth, total = q (a - mouth width) [N]',10*(200 - abs(mN.notch.M2(1) - mN.notch.M1(1))),FNs(1),1e-12,'only where there is material');
[PN,~] = edgeTensionInput(RL,LL,200,100,struct('X',[200*ones(2,1) [0;100]])); PN.pts = zeros(0,7); PN.lines = [2 0 0 10 0 0]; PN.cut = [3 100 30 60 2]; PN.map = [32 32 24 1.5];   % fine map: with [8 8 6] only 3 large elements fall in the band (1.4 % off)
RNq = plateSolveHole(PN); RcN = plateRecover(RNq,RL,LL,defaultFail(4),zeros(6,1)); PNg = PN; PNg.nx = 80; PNg.ny = 40; RNg = plateSolve(PNg); RcG = plateRecover(RNg,RL,LL,defaultFail(4),zeros(6,1));
kN = RcN.xc > 180 & abs(RcN.yc - 50) < 20; kG = RcG.xc > 180 & abs(RcG.yc - 50) < 20;
rows(end+1,:) = rec('AQ4 notch, edge tension: membrane force near the loaded edge, exact mesh against the grid mesh [N/mm]',mean(RcG.Nx(kG)),mean(RcN.Nx(kN)),0.01,'far from the notch');
CQ = [0 0; 300 0; 360 200; 0 200]; sK = sQ; sK.mesh = plateSkewMesh(CQ,linspace(0,1,9),linspace(0,1,7)); sK.corners = CQ; sK.lines = [2 0 0 3 4 5]; [~,FKq] = plateQuadAssemble(sK); FKqs = fQ(FKq);
rows(end+1,:) = rec('AQ5 four-sided plate, load on the inclined right side: total force = (qx, qy, qz) x side length (max error) [N]',0,max(abs(FKqs(1:3) - [3 4 5]*hypot(60,200))),1e-9,'plate axes');
sP = sQ; sP.lines = zeros(0,6); sP.ipatch = [2 3 0 0 100 80]; [~,FP] = plateQuadAssemble(sP); FPs = fQ(FP);
rows(end+1,:) = rec('AQ6 in-plane patch load over the whole plate on the hole mesh: total = q x mesh area (max error) [N]',0,max(abs(FPs(1:2) - [2 3]*sum(mQ.area))),1e-9,'Gauss points inside the patch');
rows(end+1,:) = rec('AQ7 the supports balance the edge line load: sum Rx = -q b [N]',-qQ*80,RQ2.sumReact(1),1e-9,'equilibrium');
ws = struct();
end
