function [rows,ws] = v_AU(rows)
% AU. through-thickness temperature gradient (roadmap E5 stage A): H.dTz = top minus bottom face temperature, H.k3 = conductivity per material
fx_ = fixture('AJ'); L55 = fx_.L55; MG5 = fx_.MG5;
fx_ = fixture('PRE'); H = fx_.H;
HU = H; HU.on = true; HU.T = 80; HU.Tsf = 120; HU.Mc = 0.5; HU.degrade = true; HU0 = HU; HU0.dTz = 0;
RU0 = cltAnalyze(MG5,L55,[100;20;0;10;0;0],0,HU); RU1 = cltAnalyze(MG5,L55,[100;20;0;10;0;0],0,HU0);
rows(end+1,:) = rec('AU1 no gradient (dTz = 0): every result identical to the uniform temperature (max difference)',0,max(abs([RU1.sigG(:) - RU0.sigG(:); RU1.eps0 - RU0.eps0; RU1.kap - RU0.kap])),0,'same code path');
MU = isotropicMaterial('al',70,0.3,2700); MU.a1 = 23e-6; MU.a2 = 23e-6; LU = makeLaminate(MU,'al',[0 0 0 0],0.5);
HG = H; HG.on = true; HG.T = 23; HG.Tsf = 23; HG.Mc = 0; HG.degrade = false; HG.dTz = 50; RU = cltAnalyze(MU,LU,zeros(6,1),0,HG);
rows(end+1,:) = rec('AU2 free isotropic plate, linear gradient: curvature = alpha dT / h, no stress at any ply surface (max error, stress / (E alpha dT))',0, ...
    max([abs(RU.kap(1:2) - 23e-6*50/2)/(23e-6*50/2); max(abs(RU.sigG(:)))/(70e3*23e-6*50)]),1e-10,'exact');
MU2 = twoMaterials(MU,isotropicMaterial('fo',0.1,0.3,100)); MU2.a1(2) = 50e-6; MU2.a2(2) = 50e-6; LU2 = makeLaminate(MU2,{'al','fo'},[0 0],[1 3]);
HG2 = HG; HG2.k3 = [200; 0.04]; RU2 = cltAnalyze(MU2,LU2,zeros(6,1),0,HG2); rU = [1/200 3/0.04];
rows(end+1,:) = rec('AU3 two materials in series: interface temperature from the thermal resistances t/k3 [C]',23 + 50*rU(1)/sum(rU),RU2.H.Tz(2),1e-12,'steady conduction');
PU2 = ssPlateInput(RU,LU,200,100,20,10); PU2.cons = struct('x1',{0,200,0},'y1',{0,0,100},'x2',{0,200,0},'y2',{0,0,100},'dof',{[1 1 1 0 0],[0 1 1 0 0],[0 0 1 0 0]},'row',{1,2,3});
NMU = RU.ABD*[RU.eps0h; RU.kaph]; PU2.NM = NMU; PU2.stab = false; RsU = plateSolve(PU2); RcU = plateRecover(RsU,RU,LU,defaultFail(),NMU);   % three points hold every rigid motion: no stabilisation springs (they resist the free expansion, 2e-6)
rows(end+1,:) = rec('AU4 plate on three points with the gradient: it bends freely, no ply stress (uses the surface free strains) (max stress / (E alpha dT))',0, ...
    max(abs([RcU.sgx(:); RcU.sgy(:)]))/(70e3*23e-6*50) + double(max(abs(RsU.w(:))) < 1e-3),1e-8,sprintf('max |w| = %.3g mm',max(abs(RsU.w(:)))));
ws = struct();
ws.HG = HG;
ws.LU = LU;
ws.MU = MU;
end
