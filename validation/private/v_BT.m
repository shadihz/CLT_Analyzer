function [rows,ws] = v_BT(rows)
% BT. large deflection on nine-node meshes (roadmap X50). Exact strip with immovable ends (as group R); Levy 1942 (NACA TN 846, Table
% IX: simply supported square, edges held in their plane, uniform pressure, nu = 0.316; supplied). Tolerances fixed before the first run.
a = 100; [ABD,As] = blIso(1e4,0.3,1); z = zeros(0,6); sq = [0 0; a 0; a a; 0 a];
P = struct('a',a,'b',a,'ABD',ABD,'As',As,'cons',blSS(a,a,'Simply supported (hard)'),'press',[1e-7 0 0 a a],'pts',zeros(0,7),'NM',zeros(6,1),'lines',z,'ipatch',z, ...
    'stab',true,'corners',sq,'map',[4 4],'order',9);
RL = plateSolveSkew(P); P.nlin = struct('on',true,'steps',1,'tol',1e-8,'maxit',30); RN = plateSolveSkew(P);   % 1e-12 first: below the reachable residual (4-node too)
rows(end+1,:) = rec('BT1 nine-node four-sided plate, tiny load: the large-deflection solution equals the linear one (largest relative difference of w)',0, ...
    max(abs(RN.w - RL.w))/max(abs(RL.w)),1e-6,'limit of vanishing load');
L = 100; b = 10; D = ABD(4,4); fS = typeFlags('Simply supported (hard)','v'); fS(1) = true; qS = 4*384*D/(5*L^4);   % w_lin = 4 h
cS = struct('x1',{0,L,0,0},'y1',{0,0,0,b},'x2',{0,L,L,L},'y2',{b,b,0,b},'dof',{fS,fS,typeFlags('Symmetry plane','h'),typeFlags('Symmetry plane','h')},'row',{1,2,3,4});
PS = P; PS.a = L; PS.b = b; PS.corners = [0 0; L 0; L b; 0 b]; PS.map = [16 2]; PS.cons = cS; PS.press = [qS 0 0 L b]; PS.nlin = struct('on',true,'steps',8,'tol',1e-8,'maxit',30);
% PS.map 16 x 2: first 8 x 2, where Nx was 1.3 % off (it converges as h^2, like the 4-node mesh)
RS = plateSolveSkew(PS); [wex,Nex] = stripImmovable(qS,L,D,ABD(1,1)); NxS = mean(RS.e6c*ABD(1,:)');   % membrane force from the centre strains (mutation)
rows(end+1,:) = rec('BT2 strip with immovable ends on a nine-node four-sided plate (16 x 2), w_lin = 4 h: centre deflection and mean membrane force Nx within 0.5 % of the exact strip solution; at most 8 Newton iterations per step and vertical equilibrium (largest relative error; 1 if a check fails)',0, ...
    max(abs(max(abs(RS.w))/wex - 1),abs(NxS/Nex - 1)) + ~(RS.nl.maxIter <= 8 && abs(RS.sumLoad(3) + RS.sumReact(3)) < 1e-6*abs(RS.sumLoad(3))),0.005,sprintf('w %.5f against %.5f mm, Nx %.4f against %.4f N/mm, %d iterations',max(abs(RS.w)),wex,NxS,Nex,RS.nl.maxIter));
[ABD,As] = blIso(1e4,0.316,1); fv = logical([1 0 1 0 1]); fh = logical([0 1 1 1 0]);   % hard simple support, edges held in their plane (normal), free along
cL = struct('x1',{0,a,0,0},'y1',{0,0,0,a},'x2',{0,a,a,a},'y2',{a,a,0,a},'dof',{fv,fv,fh,fh},'row',{1,2,3,4});
PL = P; PL.ABD = ABD; PL.As = As; PL.cons = cL; PL.stab = false; PL.nlin = struct('on',true,'steps',10,'tol',1e-8,'maxit',30);
kL = [51.4 132.0 278.5]; wL = [0.952 1.402 1.846]; w9 = [0 0 0]; w4 = w9;   % reference: the grid solver (own assembly; first the 4-node four-sided plate)
PG = rmfield(PL,{'corners','map','order'}); PG.nx = 24; PG.ny = 24; PG.xs = []; PG.ys = [];
for k = 1:3
    PL.press = [kL(k)*1e4/a^4 0 0 a a]; PG.press = PL.press; w9(k) = max(abs(plateSolveSkew(PL).w)); w4(k) = max(abs(plateSolve(PG).w(:)));
end
rows(end+1,:) = rec('BT3 Levy 1942 Table IX (simply supported square, edges held in their plane, nu = 0.316, p a^4 / E h^4 = 51.4, 132 and 278.5): nine-node 8 x 8 centre w / h within 2 % of 0.952, 1.402 and 1.846, and within 1 % of the rectangular grid 24 x 24 (largest error / allowance)',0, ...
    max([abs(w9./wL - 1)/0.02, abs(w9./w4 - 1)/0.01]),1,sprintf('nine-node %s, grid %s, Levy %s',mat2str(round(w9,4)),mat2str(round(w4,4)),mat2str(wL)));
[ABD,As] = blIso(1e4,0.3,1); fi = logical([1 1 1 0 1]); fj = logical([1 1 1 1 0]); b = 200;
cH = struct('x1',{0,b,0,0},'y1',{0,0,0,b},'x2',{0,b,b,b},'y2',{b,b,0,b},'dof',{fi,fi,fj,fj},'row',{1,2,3,4});
PH = struct('a',b,'b',b,'ABD',ABD,'As',As,'cons',cH,'press',[2e-3 0 0 b b],'pts',zeros(0,7),'NM',zeros(6,1),'lines',z,'ipatch',z,'stab',false, ...
    'cut',[2 100 100 20 0 0],'map',[8 8 6 1],'order',9);
RHL = plateSolveHole(PH); PH.nlin = struct('on',true,'steps',8,'tol',1e-8,'maxit',30); RHN = plateSolveHole(PH);
rows(end+1,:) = rec('BT4 exact hole mesh (nine-node O-grid, immovable simply supported edges) with large deflection: solves with vertical equilibrium (1e-6) and is stiffer than the linear solution (max |w| ratio below 1) (1 if a check fails)',0, ...
    ~(abs(RHN.sumLoad(3) + RHN.sumReact(3)) < 1e-6*abs(RHN.sumLoad(3)) && max(abs(RHN.w))/max(abs(RHL.w)) < 1),0,sprintf('nonlinear / linear max |w| = %.3f',max(abs(RHN.w))/max(abs(RHL.w))));
% mid-side nodes on the hole circle (X50 stage B): 16 sectors around the hole; chords miss 8e-4 of the area, a parabola per arc 1.6e-6
PA = rmfield(PH,'nlin'); PA.map = [4 4 3 1]; PA.cons = blSS(b,b,'Simply supported (hard)'); PA.stab = true; RA = plateSolveHole(PA); Aex = b^2 - pi*20^2;
rows(end+1,:) = rec('BT5 nine-node exact hole mesh with 16 sectors: the area that the pressure load integrates (total load / q) equals a b - pi r^2 within 5e-6 (relative error; mid-side nodes on the arc)',0, ...
    abs(abs(RA.sumLoad(3))/PA.press(1) - Aex)/Aex,5e-6,sprintf('area %.4f against %.4f mm^2',abs(RA.sumLoad(3))/PA.press(1),Aex));
% BT6 (Kt closer to Heywood with arcs than with chords) was dropped after its first run: arcs move Kt by 1 % or less at [4 4 3], [8 8 6],
% [16 16 12] (chords -29.9 / -6.3 / +1.0 %, arcs -28.9 / -5.8 / +1.2 %): the mesh density, not the chord, sets the error of this mesh
ws = struct();
end
