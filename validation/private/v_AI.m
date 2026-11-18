function [rows,ws] = v_AI(rows)
% AI. biaxial wrinkling: Fagerberg and Zenkert 2005 Table 1, 3 and Figure 10a, VALUES READ FROM THE FIGURE (about +-0.05e5 N/m): UD face 0.5 mm on H60, fibres along x, load ratio r = Ny/Nx
fx_ = fixture('PRE'); H = fx_.H;
MfI = isotropicMaterial('fI',107,0.3,1); MfI.E2 = 15; MfI.G12 = 4.3; McI = isotropicMaterial('cI',0.056,0.25,1); McI.G12 = 0.022; McI.G13 = 0.022; McI.G23 = 0.022; McI.Ez = 0.056; MI = twoMaterials(MfI,McI);
LI = makeLaminate(MI,[1 2 1],[0 0 0],[0.5 50 0.5]); RI = cltAnalyze(MI,LI,zeros(6,1),0,H); nmI = 'Wrinkling, layered face (no knock-down)'; PI = @(r) 1/getfield(failSandwich(RI,LI,-[1 1 0 0 1 1]*2,-[1 1 0 0 1 1]*2*r,0,0),'FI',{5});
rows(end+1,:) = rec('AI1 strip theory, r = 0: load per face [N/mm] against their theory line (read from the figure)',212,PI(0),0.03,'Figure 10a, read off');
rows(end+1,:) = rec('AI2 strip theory, r = 1: load per face [N/mm] against their theory line (read from the figure)',110,PI(1),0.05,'Figure 10a, read off');
rows(end+1,:) = rec('AI3 strip theory, r = 0.25 against their tests (mean of six near r = 0 to 0.3, read from the figure): over-prediction about 30 % (ratio)',1.3,PI(0.25)/161,0.08,'tests stop at r = 0.3: unsafe without a knock-down');
hI = failSandwich(RI,LI,-[1 1 0 0 1 1]*2,0*[1 1 0 0 1 1],0,0); rows(end+1,:) = rec('AI4 Hoff design formula on the same panel stays below those tests (1 = yes)',1,double(1/hI.FI(strcmp(hI.name,'Face wrinkling')) < 161),0,'safe side');
ws = struct();
end
