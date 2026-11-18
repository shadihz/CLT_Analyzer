function [rows,ws] = v_AG(rows)
% AG. wrinkling tests: Fagerberg, J. Sandwich Struct. Mater. 6 (2004) Tables 1, C1, C2, loads per face [N/mm]; strip formula: Fagerberg and Zenkert, J. Sandwich Struct. Mater. 7 (2005) eq. 10
fx_ = fixture('PRE'); H = fx_.H;
TF = readtable(fullfile(fileparts(fileparts(mfilename('fullpath'))),'benchmarks','fagerberg2004.csv'),'TextType','char','Delimiter',',','ReadVariableNames',true);
MfG = isotropicMaterial('fG',107,0.3,1); MfG.E2 = 15; MfG.G12 = 4.3; angG = {[0 90 90 0],[90 0 0 90]}; colG = {[4 5],[6 7]}; flagG = {TF.wrinkled_090,TF.wrinkled_900}; rP = []; rH = [];
for kG = 1:height(TF)
    McG = isotropicMaterial('cG',TF.Ec_MPa(kG)/1e3,0.25,1); McG.G12 = TF.Gc_MPa(kG)/1e3; McG.G13 = McG.G12; McG.G23 = McG.G12; McG.Ez = McG.E1; MG = twoMaterials(MfG,McG);
    for lG = 1:2
        LG = makeLaminate(MG,[1 1 1 1 2 1 1 1 1],[angG{lG} 0 angG{lG}],[0.25*ones(1,4) 50 0.25*ones(1,4)]); RG = cltAnalyze(MG,LG,zeros(6,1),0,H);
        sG = failSandwich(RG,LG,-ones(1,18),zeros(1,18),0,0); pG = 1/sG.FI(strcmp(sG.name,'Wrinkling, layered face (no knock-down)')); hG = 1/sG.FI(strcmp(sG.name,'Face wrinkling'));
        if flagG{lG}(kG), mG = mean(TF{kG,colG{lG}}); rP(end+1) = pG/mG; rH(end+1) = hG/mG; end %#ok<AGROW>
    end
end
rows(end+1,:) = rec('AG1 Fagerberg wrinkling tests: layered-face formula / measured, mean (9 material combinations)',1,mean(rP),0.25,sprintf('range %.2f to %.2f; he reports a slight overestimate, no knock-down',min(rP),max(rP)));
rows(end+1,:) = rec('AG2 same tests: the Hoff design formula stays on the safe side (largest predicted / measured below 1) (1 = yes)',1,double(max(rH) < 1),0,sprintf('range %.2f to %.2f',min(rH),max(rH)));
LsG = makeLaminate(MG,[1 1 1 1 2 1 1 1 1],[0 90 90 0 0 0 90 90 0],[0.25*ones(1,4) 50 0.25*ones(1,4)]); RsG = cltAnalyze(MG,LsG,zeros(6,1),0,H);
sU = failSandwich(RsG,LsG,-ones(1,18),zeros(1,18),0,0); sB = failSandwich(RsG,LsG,-ones(1,18),-ones(1,18),0,0); nmG = 'Wrinkling, layered face (no knock-down)';
rows(end+1,:) = rec('AG3 strip formula: equal biaxial compression is no easier than the worst uniaxial direction of a square-symmetric face',max(sU.FI(strcmp(sU.name,nmG)),failSandwich(RsG,LsG,zeros(1,18),-ones(1,18),0,0).FI(strcmp(sU.name,nmG))),sB.FI(strcmp(sB.name,nmG)),0.35,'load is the same along every strip, stiffness is not');
sS = failSandwich(RsG,LsG,zeros(1,18),zeros(1,18),0,0,ones(1,18));
rows(end+1,:) = rec('AG4 strip formula: pure in-plane shear also wrinkles the face, on a diagonal strip (1 = yes)',1,double(sS.FI(strcmp(sS.name,nmG)) > 0),0,'shear was ignored before');
ws = struct();
end
