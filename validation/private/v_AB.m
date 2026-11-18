function [rows,ws] = v_AB(rows)
% AB. sandwich validation (roadmap D4). Beam: Allen formula as given by Steeves and Fleck, Int. J. Mech. Sci. 46 (2004) eq. 1-3. Test: Norris et al., FPL 1961, cork core, as tabulated by Yu and Nakhla, CANCOM 2017
fx_ = fixture('PRE'); H = fx_.H;
MfB = isotropicMaterial('fB',70,0,1); McB = isotropicMaterial('cB',0.1,0,1); McB.G12 = 0.03; McB.G13 = 0.03; McB.G23 = 0.03; McB.Ez = 0.1; MB = twoMaterials(MfB,McB);
tfB = 1; cB = 20; dB = cB + tfB; LsB = 200; bB = 20; LB = makeLaminate(MB,{'fB','cB','fB'},[0 0 0],[tfB cB tfB]); RB = cltAnalyze(MB,LB,zeros(6,1),0,H);
PB = ssPlateInput(RB,LB,LsB,bB,80,4); PB.cons = PB.cons(1:2); PB.cons(1).dof = [0 1 1 0 1]; PB.cons(2).dof = [1 1 1 0 1];
PB.pts = [LsB/2*ones(5,1) transpose(0:5:20) zeros(5,2) [50;100;100;100;50]*1 zeros(5,2)]; ResB = plateSolve(PB); PtB = 400;
EIB = 70e3*bB*tfB*dB^2/2 + 70e3*bB*tfB^3/6 + 100*bB*cB^3/12; AGB = bB*dB^2*30/cB;
rows(end+1,:) = rec('AB1 sandwich beam in three-point bending: mid-span deflection against the Allen formula P L^3/(48 EI) + P L/(4 AG)',PtB*LsB^3/(48*EIB) + PtB*LsB/(4*AGB),max(abs(ResB.w(:))),0.03,'bending and core shear; Steeves and Fleck 2004');
rows(end+1,:) = rec('AB2 same beam: the core shear part is a large share of the deflection, so AB1 tests it (share above 30 %) (1 = yes)',1,double((PtB*LsB/(4*AGB))/(PtB*LsB^3/(48*EIB) + PtB*LsB/(4*AGB)) > 0.3),0,'without it AB1 would only test bending');
Efn = 9500*6.894757; Ecn = 1.18*6.894757; Gcn = Ecn/(2*1.136); tfn = 0.0196*25.4; MfN = isotropicMaterial('fN',Efn/1e3,0.25,1); McN = isotropicMaterial('cN',Ecn/1e3,0.136,1); McN.G13 = Gcn/1e3; McN.G23 = Gcn/1e3; McN.G12 = Gcn/1e3; McN.Ez = Ecn/1e3;
MNr = twoMaterials(MfN,McN); LNr = makeLaminate(MNr,{'fN','cN','fN'},[0 0 0],[tfn 25.4 tfn]); RNr = cltAnalyze(MNr,LNr,zeros(6,1),0,H); testN = 385.7/(2*0.0196)*6.894757e-3;
sNr = failSandwich(RNr,LNr,-testN*ones(1,6),zeros(1,6),0,0);
rows(end+1,:) = rec('AB3 face wrinkling test (aluminium faces, cork core): predicted failure stress [MPa] against measured (conservative design value expected)',testN,testN/sNr.FI(strcmp(sNr.name,'Face wrinkling')),0.15,'test 385.7 lb/in on two faces; published comparison formulas range from 23 to 47 percent high');
rows(end+1,:) = rec('AB4 same test: the design formula is on the safe side (predicted below measured) (1 = yes)',1,double(sNr.FI(strcmp(sNr.name,'Face wrinkling')) > 1),0,'Hexcel coefficient 0.5');
M3 = twoMaterials(MfB,McB); L3 = makeLaminate(M3,{'fB','cB','fB','cB','fB'},[0 0 0 0 0],[1 10 1 5 1]); R3 = cltAnalyze(M3,L3,zeros(6,1),0,H); s3 = failSandwich(R3,L3,-100*ones(1,10),zeros(1,10),[0.3 0.6],0);
rows(end+1,:) = rec('AB5 two cores: core shear is the worse of the two',max(0.3,0.6)/McB.S,s3.FI(strcmp(s3.name,'Core shear')),1e-12,'each core checked');
rows(end+1,:) = rec('AB6 two cores: total core thickness [mm]',15,s3.tc,1e-12,'block detection');
MA6 = libraryMaterial(matNames().AF163); MA6.name = {'AF'}; MA6 = orderfields(MA6,fieldnames(M3)); M6 = twoMaterials(M3,MA6); L6 = makeLaminate(M6,{'fB','AF','cB','AF','fB'},[0 0 0 0 0],[1 0.24 20 0.24 1]); R6 = cltAnalyze(M6,L6,zeros(6,1),0,H); s6 = failSandwich(R6,L6,-100*ones(1,10),zeros(1,10),0,0);
rows(end+1,:) = rec('AB7 film adhesive counts as part of the face, not as a core: core thickness [mm]',20,s6.tc,1e-12,'library material 3M AF 163-2');
ws = struct();
end
