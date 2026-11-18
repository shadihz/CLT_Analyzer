function [rows,ws] = v_BY(rows)
% BY. large deflection on triangle meshes (roadmap X63): the centroid carries the von Karman terms (exact on a 3-node triangle), the
% rest of the MITC3 / MITC3+ stiffness is a constant element matrix. Levy 1942 (NACA TN 846) Table IX as BT3. Tolerances fixed before
% the first run (docs/plans/X63.md).
a = 100; z = zeros(0,6); sq = [0 0; a 0; a a; 0 a]; [ABD,As] = blIso(1e4,0.316,1); fv = logical([1 0 1 0 1]); fh = logical([0 1 1 1 0]);
cL = struct('x1',{0,a,0,0},'y1',{0,0,0,a},'x2',{0,a,a,a},'y2',{a,a,0,a},'dof',{fv,fv,fh,fh},'row',{1,2,3,4});   % hard support, normal in-plane held
PT = struct('a',a,'b',a,'ABD',ABD,'As',As,'cons',cL,'press',[1e-7 0 0 a a],'pts',zeros(0,7),'NM',zeros(6,1),'lines',z,'ipatch',z,'stab',false, ...
    'outline',sq,'tri',[a/12 1],'cut',z);
nl = struct('on',true,'steps',10,'tol',1e-8,'maxit',30); e1 = 0;
for pl = [0 1]
    P1 = PT; P1.tri = [a/12 pl]; RL = plateSolveTri(P1); P1.nlin = nl; P1.nlin.steps = 1; RN = plateSolveTri(P1); e1 = max(e1,max(abs(RN.w - RL.w))/max(abs(RL.w)));
end
rows(end+1,:) = rec('BY1 free outline (triangles), vanishing load: the large-deflection result equals the linear one with MITC3 and MITC3+ (largest relative difference of w)',0, ...
    e1,1e-6,'limit of vanishing load');
kL = [51.4 132.0 278.5]; wL = [0.952 1.402 1.846]; wT = [0 0 0]; wQ = wT; P2 = PT; P2.tri = [a/24 1]; P2.nlin = nl;
PK = rmfield(P2,{'outline','tri','cut'}); PK.corners = sq; PK.map = [24 24];
for k = 1:3
    P2.press = [kL(k)*1e4/a^4 0 0 a a]; PK.press = P2.press; wT(k) = max(abs(plateSolveTri(P2).w)); wQ(k) = max(abs(plateSolveSkew(PK).w));
end
rows(end+1,:) = rec('BY2 Levy 1942 Table IX (simply supported square, edges held in their plane, nu = 0.316, p a^4 / E h^4 = 51.4, 132, 278.5) on the free outline (MITC3+, h = a/24): centre w / h within 2 % of 0.952, 1.402, 1.846 (largest relative error)',0, ...
    max(abs(wT./wL - 1)),0.02,sprintf('triangles %s, Levy %s',mat2str(round(wT,4)),mat2str(wL)));
rows(end+1,:) = rec('BY3 the same loads: free outline (MITC3+, h = a/24) against the four-sided plate (4-node 24 x 24) within 1 % (largest relative difference)',0, ...
    max(abs(wT./wQ - 1)),0.01,sprintf('triangles %s, four-sided %s',mat2str(round(wT,4)),mat2str(round(wQ,4))));
% transient on the free outline (h = a/12): slow damped ramp to p a^4 / E h^4 = 132 against the static large-deflection state
P4 = PT; P4.press = [132*1e4/a^4 0 0 a a]; P4.analysis = 'modal'; P4.nmodes = 1; P4.I = 2e-9*[1 0 1/12]; T1 = 1/plateSolveTri(P4).modal.f(1);
P4.analysis = 'static'; P4.nlin = nl; RS = plateSolveTri(P4); P4.analysis = 'transient'; P4.nlin = struct('on',true,'tol',1e-8,'maxit',30);
P4.trans = struct('hist','ramp','td',20*T1,'T',20*T1,'dt',T1/20,'zeta',0.05,'probe',[a a]/2); RT = plateSolveTri(P4);
eW = abs(RT.trans.wp(end)/max(abs(RS.w)) - 1); eR = max(max(abs(RT.react/RT.sumLoad(3) - RS.react/RS.sumLoad(3))))/max(max(abs(RS.react/RS.sumLoad(3))));
rows(end+1,:) = rec('BY4 large-deflection transient on the free outline (h = a/12, slow ramp over 20 linear periods, 5 % damping, p a^4 / E h^4 = 132): the end deflection within 0.5 % of the static large-deflection one and the reactions at the peak within 2 % (largest error / allowance)',0, ...
    max(eW/0.005,eR/0.02),1,sprintf('end deflection %.2e, reactions %.2e',eW,eR));
% large in-plane shear (X50 leftover): off-centre patch load, immovable supports; the grid (plateNLAssemble) and the four-sided plate
% (plateNLAssembleQ) on the same 4-node mesh are separately written assemblies
b = 60; fI = logical([1 1 1 0 1]); gI = logical([1 1 1 1 0]);
cI = struct('x1',{0,a,0,0},'y1',{0,0,0,b},'x2',{0,a,a,a},'y2',{b,b,0,b},'dof',{fI,fI,gI,gI},'row',{1,2,3,4});
PG = struct('a',a,'b',b,'nx',12,'ny',8,'xs',[],'ys',[],'ABD',ABD,'As',As,'cons',cI,'press',[0.1 10 10 40 30],'pts',zeros(0,7),'NM',zeros(6,1),'lines',z,'ipatch',z, ...
    'stab',false,'nlin',nl);
RG = plateSolve(PG); PQ = rmfield(PG,{'nx','ny','xs','ys'}); PQ.corners = [0 0; a 0; a b; 0 b]; PQ.map = [12 8]; RQ = plateSolveSkew(PQ);
e5 = max(abs(max(abs(RQ.w)) - max(abs(RG.w(:)))),max(abs(RQ.react(:) - RG.react(:))))/max(max(abs(RG.w(:))),max(abs(RG.react(:))));
rows(end+1,:) = rec('BY5 large in-plane shear: off-centre patch load on a 100 x 60 plate with immovable supports (w about h): the grid and the four-sided plate (same 4-node mesh, separately written nonlinear assemblies) agree in the largest deflection and the reaction table (relative difference)',0, ...
    e5,1e-8,sprintf('largest w %.5f mm, largest |Nxy| %.3g N/mm',max(abs(RG.w(:))),max(abs(RQ.e6c*ABD(3,:)'))));
ws = struct();
end
