function [rows,ws] = v_Z(rows)
% Z. fixes from the audit: sign flips under residual stress, plate hygrothermal switch, input checks on quadrilateral meshes; literature benchmarks
fx_ = fixture('A'); Miso = fx_.Miso; Ri = fx_.Ri;
fx_ = fixture('C'); Li = fx_.Li;
fx_ = fixture('PRE'); H = fx_.H;
MZ = isotropicMaterial('z',100,0.3,0); MZ.Xt = 1500; MZ.Xc = 1000; MZ.Yt = 40; MZ.Yc = 246; MZ.S = 68; FZ = defaultFail(); zz3 = zeros(1,3); srZ = zeros(2,2);
for cZ = 1:2
    [~,srZ(cZ,1)] = failCalc([0 10 0],[0 -30 0],zz3,zz3,1,MZ,FZ,2*cZ + 1); [~,srZ(cZ,2)] = failCalc([0 -10 0],[0 30 0],zz3,zz3,1,MZ,FZ,2*cZ + 1);
end
rows(end+1,:) = rec('Z1 Tsai-Hill SR, residual -30 and load +10 MPa: sign flips, Yt governs (30 + 40)/10',7,srZ(1,1),1e-9,'closed form');
rows(end+1,:) = rec('Z2 Tsai-Hill SR, residual +30 and load -10 MPa: sign flips, Yc governs (30 + 246)/10',27.6,srZ(1,2),1e-9,'closed form');
rows(end+1,:) = rec('Z3 Hashin SR, residual -30 and load +10 MPa: Yt governs',7,srZ(2,1),1e-9,'closed form');
lamZ = 0:0.001:60; fiZ = arrayfun(@(l) failCalc(-l*[0 10 0] + [0 30 0],zz3,zz3,zz3,1,MZ,FZ,5),lamZ);
rows(end+1,:) = rec('Z4 Hashin SR, residual +30 and load -10 MPa equals the scan of its own failure index',lamZ(find(fiZ >= 1,1)),srZ(2,2),1e-3,'scan step 0.001');
HZ = H; HZ.on = true; HZ.Tsf = HZ.T + 100; RZ = cltAnalyze(Miso,Li,zeros(6,1),0,HZ); PZ = ssPlateInput(RZ,Li,100,100,8,8); PZ.press = [1e-3 0 0 100 100]; RsZ = plateSolve(PZ);
RcZ = plateRecover(RsZ,RZ,Li,defaultFail(),zeros(6,1)); RcZ0 = plateRecover(RsZ,Ri,Li,defaultFail(),zeros(6,1));
rows(end+1,:) = rec('Z5 environment on, hygrothermal load not applied to the plate: ply stress equals the environment-off value (max difference / max)',0,max(abs(RcZ.sgx(:) - RcZ0.sgx(:)))/max(abs(RcZ0.sgx(:))),1e-9,'recovery consistent with NM = 0');
consZ = struct('x1',{0,100,0,0},'y1',{0,0,0,100},'x2',{0,100,100,100},'y2',{100,100,0,100},'dof',{[0 0 1 1 1]},'row',{1,2,3,4});
PZq = struct('a',100,'b',100,'ABD',Ri.ABD,'As',shearStiffness(Ri,Li,5/6),'cons',consZ,'press',zeros(0,5),'pts',[100 50 1000 0 0 0 0],'lines',zeros(0,6),'ipatch',zeros(0,6),'NM',zeros(6,1),'stab',true,'cut',[2 50 50 20 0],'map',[8 8 4 1]);
idZ = {'plateSolveQ:inplane','plateSolveQ:singular','plateSolveQ:line'}; PZc = {PZq,PZq,PZq};
PZc{2}.cons = consZ([]); PZc{2}.pts = [50 10 0 0 1 0 0];
PZc{3}.cons = struct('x1',{13},'y1',{1.5},'x2',{13},'y2',{98.5},'dof',{[1 1 1 1 1]},'row',{1}); PZc{3}.pts = zeros(0,7); PZc{3}.press = [1e-3 0 0 100 100];
txZ = {'in-plane load held only by the stabilisation springs','no supports','support line that touches no nodes'};
for kZ = 1:3
    gotZ = ''; wS = warning('off','MATLAB:nearlySingularMatrix'); try, plateSolveHole(PZc{kZ}); catch eZ, gotZ = eZ.identifier; end; warning(wS);
    rows(end+1,:) = rec(sprintf('Z%d quadrilateral mesh rejects: %s (1 = yes)',5 + kZ,txZ{kZ}),1,double(strcmp(gotZ,idZ{kZ})),0,'same protection as plateSolve'); %#ok<AGROW>
end
PZw = PZq; PZw.cons = consZ; PZw.pts = [50 50 0 0 5 0 0]; gotZ = ''; try, plateSolveHole(PZw); catch eZ, gotZ = eZ.identifier; end
rows(end+1,:) = rec('Z9 point load in the hole of a mapped mesh is refused (1 = yes)',1,double(strcmp(gotZ,'plateQuadAssemble:pointLoad')),0,'no material there');
PZw.pts = [70 50 0 0 5 0 0]; RzW = plateSolveHole(PZw); rows(end+1,:) = rec('Z9b point load exactly on the hole edge is accepted, with the full load',5,RzW.sumLoad(3),1e-12,'material there');
PZw.pts = [120 50 0 0 5 0 0]; gotZ = ''; try, plateSolveHole(PZw); catch eZ, gotZ = eZ.identifier; end
rows(end+1,:) = rec('Z9c point load outside a mapped plate is refused (1 = yes)',1,double(strcmp(gotZ,'plateQuadAssemble:pointLoad')),0,'no material there');
PZs = ssPlateInput(Ri,Li,100,100,20,20); PZs.cut = [2 50 50 20 0]; PZs.pts = [50 50 0 0 5 0 0]; gotZ = ''; try, plateSolve(PZs); catch eZ, gotZ = eZ.identifier; end
rows(end+1,:) = rec('Z9d point load in a hole on the standard mesh is refused (it used to be dropped) (1 = yes)',1,double(strcmp(gotZ,'plateSolve:pointLoad')),0,'no material there');
PZs.pts = zeros(0,7); PZs.press = [1e-3 0 0 100 100]; PZs.cons(end+1) = struct('x1',50,'y1',50,'x2',50,'y2',50,'dof',[0 0 1 0 0],'row',5); gotZ = ''; try, plateSolve(PZs); catch eZ, gotZ = eZ.identifier; end
rows(end+1,:) = rec('Z9e point support in a hole on the standard mesh is refused (1 = yes)',1,double(strcmp(gotZ,'plateSolve:pointSupport')),0,'no material there');
PZs.cons(end) = []; RzS = plateSolve(PZs); nZ = unique(RzS.nodes(RzS.active,:)); okZ = 0; for iZ = transpose(nZ), PZs.press = zeros(0,5); PZs.pts = [RzS.X(iZ) RzS.Y(iZ) 0 0 5 0 0]; Rz1 = plateSolve(PZs); okZ = okZ + (abs(Rz1.sumLoad(3) - 5) < 1e-9); end
rows(end+1,:) = rec('Z9f a point load on any node that has material, rim included, is accepted with the full load (share of nodes)',1,okZ/numel(nZ),0,'standard mesh with a hole');
gZ = plateNotchOutline(300,200,180,100,30,1,4);
rows(end+1,:) = rec('Z11 deep notch with a chosen edge: depth from the left edge [mm]',180,gZ.depth,0,'root at x = 180');
PZn = PZq; PZn.a = 300; PZn.b = 200; PZn.cut = [3 180 100 30 1 4]; PZn.map = [16 12 12 3]; PZn.pts = zeros(0,7); PZn.press = [1e-3 0 0 300 200];
PZn.cons = struct('x1',{300,0,0},'y1',{0,0,200},'x2',{300,300,300},'y2',{200,0,200},'dof',{[1 1 1 1 1]},'row',{1,2,3}); RzN = plateSolveHole(PZn);
rows(end+1,:) = rec('Z12 deep notch from the left, conforming mesh: mesh area equals plate minus notch (0.1 % facets allowed)',300*200 - polyarea(gZ.poly(:,1),gZ.poly(:,2)),sum(RzN.mesh.area),1e-3,'opens to the left edge');
rows(end+1,:) = rec('Z13 deep notch from the left: no support warnings on plate edges (count)',0,numel(RzN.warn),0,'the edge rows follow mesh lines');
gotZ = ''; try, retention(23,25,180,23); catch eZ, gotZ = eZ.identifier; end
rows(end+1,:) = rec('Z14 moisture above 10 % is refused (1 = yes)',1,double(strcmp(gotZ,'retention:moisture')),0,'Chamis parabola turns upward');
fZ = [tempname '.csv']; writematrix([0 0; 1 2; 2 4.4],fZ); evalc('oZ = compareWithExperiment(fZ,@(x) 2*x);'); close(gcf); delete(fZ);
rows(end+1,:) = rec('Z15 experiment comparison with a 0,0 data row: MAPE [%] over the other rows',100*mean([0 0.4/4.4]),oZ.mape,1e-9,'residuals 0 and 0.4, divided by the measured values');
PZe = PZq; PZe.cut = zeros(0,5); gotZ = ''; try, plateHoleConvergence(PZe,[1 2 4]); catch eZ, gotZ = eZ.identifier; end
rows(end+1,:) = rec('Z16 convergence study with the mapped mesh and no cutout gives the clear solver message (1 = yes)',1,double(strcmp(gotZ,'plateSolveHole:cut')),0,'input check');
PZl = PZc{3}; PZl.cons = struct('x1',{0,100,0,0,0},'y1',{0,0,0,100,0},'x2',{0,100,100,100,100},'y2',{100,100,0,100,100},'dof',{[1 1 1 1 1]},'row',{1,2,3,4,5}); RzL = plateSolveHole(PZl);
rows(end+1,:) = rec('Z17 diagonal support line that passes the hole: warning about the gap (1 = yes)',1,double(numel(RzL.warn) == 1),0,'acts only at some nodes');
bZ = runBenchmarks(false);
rows(end+1,:) = rec('Z10 literature benchmarks (runBenchmarks): rows that fail',0,nnz(~bZ.Pass),0,'validation/benchmarks/benchmarks.csv');
ws = struct();
ws.bZ = bZ;
end
