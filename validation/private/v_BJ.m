function [rows,ws] = v_BJ(rows)
% BJ. one material schema (ub-mode review finding 1): every consumer follows materials/materialSchema
sch = materialSchema(); P = {sch.prop}; nP = numel(sch); lib = materialLibrary(''); M = libraryMaterial(lib{1,2}); cJ = [sch.lib];
dJ = tempname; mkdir(dJ); fJ = fullfile(dJ,'s.csv'); exportMaterialCSV(fJ,[lib(1,2) lib(1,cJ)]); TJ = readtable(fJ,'Delimiter',',','TextType','char'); rJ = importMaterialCSV(fJ); rmdir(dJ,'s');
okJ = isequal(fieldnames(M)',[{'name'} P]) && all(arrayfun(@(k) M.(P{k}) == lib{1,cJ(k)}*sch(k).toStruct,1:nP)) && isequal(TJ.property',P) && ...
    size(rJ,2) == nP + 1 && isequal(rJ(2:end),lib(1,cJ)) && numel(unique(cJ)) == nP && ~any(ismember(cJ,[1 2 24])) && all(cellfun(@isnumeric,lib(:,cJ)),'all');
rows(end+1,:) = rec('BJ1 material schema: libraryMaterial fields and units, CSV export properties, import row width and library columns all follow materialSchema (1 = yes)',1,double(okJ),0,sprintf('%d properties',nP));
tG = [0 30 40; 90 30 10; 45 20 30]; vG = [30 10 20*sqrt(2)];                     % fibre angle, x, y in a 100 x 80 plate; distance to the nearest edge along the fibre
eG = max([abs(arrayfun(@(k) geomLe(tG(k,2),tG(k,3),100,80,tG(k,1)),1:3)./vG - 1), abs(geomLe(0,40,100,80,0) - 1e-6)]);
Lg = makeLaminate(M,M.name{1},[0 90 90 0],0.25); Rg = cltAnalyze(M,Lg,zeros(6,1),0,defaultEnv()); Pg = ssPlateInput(Rg,Lg,100,80,8,8); Pg.press = [1e-3 0 0 100 80];
Fg = defaultFail(6); Fg.mech.geo = true; Rec1 = plateRecover(plateSolve(Pg),Rg,Lg,Fg,zeros(6,1));
rows(end+1,:) = rec('BJ2 geometric embedded fibre length (mechanism criterion, plate option): distance to the edge along the fibre = closed form at 0, 90, 45 deg, 1e-6 floor on an edge; the plate recovery runs with it (max error)',0, ...
    eG + ~all(isfinite(Rec1.FImax(:))),1e-12,'review finding 5: geomLe was never run');
mn = matNames(); cat3 = @(nm) lib{strcmp(lib(:,2),nm),1};
rows(end+1,:) = rec('BJ3 library categories: all 11 appear; the Kevlar rows are aramid, the film adhesive an adhesive film, BMI high-temperature carbon (one label variable per category)',1, ...
    double(numel(unique(lib(:,1))) == 11 && strcmp(cat3(mn.K49),'Aramid') && strcmp(cat3(mn.KFab),'Aramid') && strcmp(cat3(mn.AF163),'Adhesive film') && ...
    strcmp(cat3(mn.BMI),'Carbon high-temp / thermoplastic')),0,'review finding 9: NASGU showed cA reassigned before use');
sE = [0 0 0 80; 0 80 0 0; 100 0 100 80; 0 0 100 0; 100 80 0 80; 10 0 50 0];
rows(end+1,:) = rec('BJ4 matchEdge: the four plate edges in both directions give 1 to 4, part of an edge gives 5 (point / free segment)',0, ...
    norm(arrayfun(@(k) matchEdge(sE(k,:),100,80),1:6) - [1 1 2 3 4 5]),0,'review finding 5: matchEdge was never run');
Pp = ssPlateInput(Rg,Lg,100,80,8,8,'Fixed (all DOF)'); Pp.press = [1e-3 25 20 75 60]; Pp.ipatch = [2e-3 -1e-3 25 20 75 60];   % patches on element lines
Rp = plateSolve(Pp);
rows(end+1,:) = rec('BJ5 partial pressure and in-plane patch loads: the load sums equal q x patch area (Fx, Fy, Fz = 4, -2, 2 N on 50 x 40 mm; max error)',0, ...
    max(abs(Rp.sumLoad - [4 -2 2])),1e-12,'review: patchLoad never run after the plateSolve split');
rows(end+1,:) = rec('BJ5b the support reactions of the patch-loaded plate balance the loads (largest component / total load; penalty and stabilisation level)',0, ...
    max(abs(Rp.sumLoad + Rp.sumReact))/norm(Rp.sumLoad),1e-6,'equilibrium of the patch loads');
rvB = struct('kind',{'thick','angle'},'plies',{[1 4],[2 3]},'dist',{'normal','normal'},'cov',{0.05,0.02});
RmB = monteCarlo(M,Lg,[100;0;0;0;0;0],defaultEnv(),defaultFail(4),rvB,40,struct('seed',3)); okB = false;
try, monteCarlo(M,Lg,[100;0;0;0;0;0],defaultEnv(),defaultFail(4),struct('kind','thick','plies',9,'dist','normal','cov',0.05),5); catch eB, okB = strcmp(eB.identifier,'monteCarlo:rv'); end
rows(end+1,:) = rec('BJ6 Monte Carlo with random ply thickness and angle: names, sample means near the current values (0.25 mm, 90 deg), finite load factors; plies out of range refused',1, ...
    double(startsWith(RmB.names{1},'thickness of plies') && startsWith(RmB.names{2},'angle of plies') && abs(mean(RmB.X(:,1))/0.25 - 1) < 0.03 && ...
    abs(mean(RmB.X(:,2))/90 - 1) < 0.02 && all(isfinite(RmB.lam)) && okB),0,'review: mcPlyBase never run after the monteCarlo split');
ws = struct();
end
