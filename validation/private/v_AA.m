function [rows,ws] = v_AA(rows)
% AA. sandwich plates (roadmap D1-D3). Exact solution = paganoExact, which reproduces Pagano 1970 Tables 1-3; formulas of failSandwich: Hexcel, HexWeb Honeycomb Sandwich Design Technology
fx_ = fixture('A'); Ri = fx_.Ri;
fx_ = fixture('C'); Li = fx_.Li;
fx_ = fixture('PRE'); H = fx_.H;
MA = isotropicMaterial('fA',250,0.25,1000); MA.E2 = 10; MA.G12 = 5; MA.G13 = 5; MA.G23 = 2; McA = isotropicMaterial('cA',0.4,0.25,100); McA.G12 = 0.16; McA.G13 = 0.6; McA.G23 = 0.6; McA.Ez = 5;
MSw = twoMaterials(MA,McA); LA = makeLaminate(MSw,{'fA','cA','fA'},[0 0 0],[0.1 0.8 0.1]); RA = cltAnalyze(MSw,LA,zeros(6,1),0,H);
Cf = inv([1/25 -0.01 -0.01; -0.01 1 -0.25; -0.01 -0.25 1]); Cc = inv([25 -6.25 -0.5; -6.25 25 -0.5; -0.5 -0.5 2]);
layA = [struct('t',0.1,'C',Cf,'G44',0.2,'G55',0.5,'G66',0.5), struct('t',0.8,'C',Cc,'G44',0.06,'G55',0.06,'G66',0.016), struct('t',0.1,'C',Cf,'G44',0.2,'G55',0.5,'G66',0.5)];
SA = [4 10 20 100]; tolA = [0.04 0.01 0.005 0.005]; q0A = 1e-3;
for kA = 1:4
    aA = SA(kA); PA = ssPlateInput(RA,LA,aA,aA,40,40); dA = aA/40; [XA,YA] = ndgrid(dA*(1:39),dA*(1:39));
    PA.pts = [XA(:) YA(:) zeros(numel(XA),2) q0A*sin(pi*XA(:)/aA).*sin(pi*YA(:)/aA)*dA^2 zeros(numel(XA),2)]; RsA = plateSolve(PA); sA = paganoExact(layA,aA,1);
    rows(end+1,:) = rec(sprintf('AA1 sandwich plate a/h = %d: max |w| against the exact solution (normalised)',aA),100*sA.w(0)/aA^4,100*1e4/(q0A*aA^4)*max(abs(RsA.w(:))),tolA(kA),'equilibrium shear stiffness; 5/6 gave -29 % at a/h = 10'); %#ok<AGROW>
end
RcA = plateRecover(RsA,RA,LA,defaultFail(),zeros(6,1)); sgA = sA.sig(2,0);
rows(end+1,:) = rec('AA2 sandwich plate a/h = 100: core shear stress from the interface recovery against the exact one (Pagano Table 3: 0.324)',abs(sgA(4))/aA,max(abs(RcA.txz(:,1)))/(q0A*aA),0.02,'equilibrium recovery');
Mh = isotropicMaterial('hA',70,0.3,1); Mh.Ez = 70; Lh = makeLaminate(Mh,'hA',0,2); Rh = cltAnalyze(Mh,Lh,zeros(6,1),0,H); Ah = shearStiffness(Rh,Lh,5/6);
rows(end+1,:) = rec('AA3 equilibrium shear factor of one homogeneous layer is 5/6',5/6,Ah(1,1)/(Mh.G12*1e3*2),1e-12,'closed form');
LA2 = makeLaminate(MSw,{'fA','cA','fA'},[0 0 0],[0.1 0.8 0.1]); M0 = MSw; M0.Ez = [0;0]; R0A = cltAnalyze(M0,LA2,zeros(6,1),0,H);
rows(end+1,:) = rec('AA4 no core material: stiffness stays 5/6 of the sum of G*t (nothing changes for ordinary laminates)',5/6*(0.2*5e3 + 0.8*600),[1 0]*shearStiffness(R0A,LA2,5/6)*[1;0],1e-12,'closed form');
MF = isotropicMaterial('Al',70,0.3,2700); MC = libraryMaterial(matNames().H100); MC.name = {'H100'}; f0 = fieldnames(MF); MC = orderfields(MC,f0); MS = twoMaterials(MF,MC);
LS = makeLaminate(MS,{'Al','H100','Al'},[0 0 0],[0.5 20 0.5]); RS = cltAnalyze(MS,LS,zeros(6,1),0,H); sg6 = -100*ones(1,6); sfA = failSandwich(RS,LS,sg6,0*sg6,0.8,1);
fiA = @(n) sfA.FI(strcmp(sfA.name,n));
rows(end+1,:) = rec('AA5 face wrinkling: FI = 100/(0.5*(35*135*70000)^(1/3)) against the design formula',100/(0.5*(35*135*70e3)^(1/3)),fiA('Face wrinkling'),1e-9,'Hexcel');
rows(end+1,:) = rec('AA6 core shear: FI = tau/S of Divinycell H100',0.8/1.6,fiA('Core shear'),1e-12,'data sheet S = 1.6 MPa');
rows(end+1,:) = rec('AA7 core crushing: FI = pressure/compressive strength of Divinycell H100',1/2,fiA('Core crushing (surface pressure)'),1e-12,'data sheet 2.0 MPa');
rows(end+1,:) = rec('AA8 shear crimping: FI = sum of face resultants / (tc Gc)',(100*0.5 + 100*0.5)/(20*35),fiA('Shear crimping'),1e-12,'Hexcel');
rows(end+1,:) = rec('AA9 solid core has no intracell buckling mode (count)',0,nnz(strcmp(sfA.name,'Intracell buckling')),0,'cell size 0');
MN = libraryMaterial(matNames().Nomex); MN.name = {'Nx'}; MN = orderfields(MN,f0); MS2 = twoMaterials(MF,MN); LN = makeLaminate(MS2,{'Al','Nx','Al'},[0 0 0],[0.5 20 0.5]); RN = cltAnalyze(MS2,LN,zeros(6,1),0,H); sfN = failSandwich(RN,LN,sg6,0*sg6,0,0);
rows(end+1,:) = rec('AA10 honeycomb: intracell buckling FI = 100/(2*Ef*(tf/s)^2)',100/(2*70e3*(0.5/3.175)^2),sfN.FI(strcmp(sfN.name,'Intracell buckling')),1e-3,'Hexcel; Ef from the face stiffness with nu');
rows(end+1,:) = rec('AA11 laminate without a core: sandwich check is off (1 = yes)',1,double(~failSandwich(Ri,Li,[0 0],[0 0],0,0).on),0,'ordinary laminates unchanged');
LSp = makeLaminate(MS,{'Al','H100','Al'},[0 0 0],[0.5 20 0.5]); PSp = ssPlateInput(RS,LSp,300,200,20,20); PSp.press = [1e-3 0 0 300 200]; RpS = plateSolve(PSp); sfP = plateSandwich(plateRecover(RpS,RS,LSp,defaultFail(),zeros(6,1)),RS,LSp,1e-3);
rows(end+1,:) = rec('AA12 plate sandwich check: core shear FI within 50 % of the strip estimate q*b/(2*d*S)',1e-3*200/(2*20.5*1.6),sfP.FI(strcmp(sfP.name,'Core shear')),0.5,'a plate carries the load both ways, so below the strip value');
ws = struct();
ws.LN = LN;
ws.LS = LS;
ws.MSw = MSw;
ws.RA = RA;
ws.RN = RN;
ws.RS = RS;
ws.layA = layA;
ws.q0A = q0A;
end
