function [rows,ws] = v_AC(rows)
% AC. sandwich beam tests: Steeves and Fleck, Int. J. Mech. Sci. 46 (2004) 585-608, Table 1 (foams), Table 2 (29 beams, width 35 mm); faces Ef = 30 GPa, strength 350 MPa, nu 0.18
fx_ = fixture('PRE'); H = fx_.H;
TS = readtable(fullfile(fileparts(fileparts(mfilename('fullpath'))),'benchmarks','steeves2004.csv'),'TextType','char','Delimiter',',','ReadVariableNames',true); nS = height(TS); ratS = zeros(nS,1); modeOK = true(nS,1); wrS = zeros(nS,1);
codeS = {'M','C','W','I'};
for kS = 1:nS
    if startsWith(TS.specimen{kS},'K'), cS = [280 90 3.85 3.3]; else, cS = [120 44 1.45 1.6]; end
    [PS,~,imS] = sandwichBeamCollapse(35,TS.tf(kS),TS.c(kS),TS.L(kS),30e3,350,cS(1),cS(2),cS(3),cS(4));
    ratS(kS) = PS(imS)/TS.observed_N(kS); modeOK(kS) = strcmp(codeS{imS},TS.analytic_mode{kS}); wrS(kS) = PS(3)/TS.observed_N(kS);
end
keepS = ~strcmp(TS.observed_mode,'CC');                                               % H1 crushed the core: not one of the four modes, excluded by the paper's own formulae too
rows(end+1,:) = rec('AC1 collapse formulae reproduce the published analytic/observed column: largest difference',0,max(abs(ratS(keepS) - TS.analytic_over_observed(keepS))),0.035,'H200 strength 3.85 MPa from Part I Table 1 (Part II gives 3.5); C1-C3 differ 0.03, not explained');
rows(end+1,:) = rec('AC2 predicted mode equals the published predicted mode: beams that differ (of 28)',0,nnz(~modeOK(keepS)),0,'count');
rows(end+1,:) = rec('AC3 predicted mode equals the OBSERVED mode: beams that differ (of 28; only G2, on the mode boundary)',1,nnz(keepS & ~cellfun(@(p,o) contains(o,p),TS.analytic_mode,TS.observed_mode)),0,'count; D2 failed in a mix of both');
rows(end+1,:) = rec('AC4 predicted collapse load against measured: mean absolute error over 28 beams below 10 % (fraction)',0,mean(abs(ratS(keepS) - 1)),0.10,'measured data');
rows(end+1,:) = rec('AC5 wrinkling not predicted where none was seen: smallest wrinkling load / measured load above 1 (1 = yes)',1,double(min(wrS) > 1),0,'formula on the safe side for all beams');
MfS = isotropicMaterial('fS',30,0.18,1); MfS.Xc = 350; MfS.Xt = 350; MfS.Yc = 350; MfS.Yt = 350; fS1 = defaultFail(1); tolS = [0.05 0.11 0.05 0.14 0.11 0.05];
listS = {'B1','D1','G1','H2','H3','K3'};
for jS = 1:6
    kS = find(strcmp(TS.specimen,listS{jS})); isK = jS == 6; if isK, cS = [0.28 0.09 3.3]; else, cS = [0.12 0.044 1.6]; end
    McS = isotropicMaterial('cS',cS(1),0.3,1); McS.G12 = cS(2); McS.G13 = cS(2); McS.G23 = cS(2); McS.Ez = cS(1); McS.S = cS(3); MS3 = twoMaterials(MfS,McS);
    LsS = TS.L(kS); ccS = TS.c(kS); tS = TS.tf(kS); PoS = TS.observed_N(kS); LS3 = makeLaminate(MS3,{'fS','cS','fS'},[0 0 0],[tS ccS tS]); RS3 = cltAnalyze(MS3,LS3,zeros(6,1),0,H);
    PS3 = ssPlateInput(RS3,LS3,LsS,35,80,4); PS3.cons = PS3.cons(1:2); PS3.cons(1).dof = [1 1 1 0 1]; PS3.cons(2).dof = [0 1 1 0 1];
    PS3.pts = [LsS/2*ones(5,1) transpose(0:35/4:35) zeros(5,2) PoS*[1;2;2;2;1]/8 zeros(5,2)]; RrS = plateSolve(PS3); RcS = plateRecover(RrS,RS3,LS3,fS1,zeros(6,1)); sfS = plateSandwich(RcS,RS3,LS3,0);
    if isK, gotS = max(RcS.FImax); txS = 'face index'; else, gotS = sfS.FI(strcmp(sfS.name,'Core shear')); txS = 'core shear index'; end
    rows(end+1,:) = rec(sprintf('AC6 beam %s, plate solver at the measured failure load: %s equals 1',listS{jS},txS),1,gotS,tolS(jS),'real test, elastic analysis'); %#ok<AGROW>
    dS = ccS + tS; beamS = PoS*LsS^3/(48*30e3*35*(tS*dS^2/2 + tS^3/6)) + PoS*LsS/(4*35*dS^2/ccS*cS(2)*1e3);
    rows(end+1,:) = rec(sprintf('AC7 beam %s: plate deflection at that load equals the Allen beam formula',listS{jS}),beamS,max(abs(RrS.w(:))),0.02,'stiffness route of the paper'); %#ok<AGROW>
end
ws = struct();
ws.TS = TS;
end
