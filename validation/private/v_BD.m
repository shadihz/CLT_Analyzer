function [rows,ws] = v_BD(rows)
% BD. layup optimisation, exact branch and bound (roadmap F3); sources in benchmarks/layupopt.source.txt
fx_ = fixture('A'); s = fx_.s;
fx_ = fixture('AZ'); HZ = fx_.HZ;
fx_ = fixture('B'); k = fx_.k;
gD = 6.894757e-6; lbD = 0.175127;                                           % psi -> GPa, lb/in -> N/mm
MD = isotropicMaterial('gr',1,0.3,1600); MD.E1 = 18.5e6*gD; MD.E2 = 1.89e6*gD; MD.G12 = 0.93e6*gD; MD.nu12 = 0.3;      % graphite-epoxy of all three papers
MD.Xt = 0.008*MD.E1*1e3; MD.Xc = MD.Xt; MD.Yt = 0.029*MD.E2*1e3; MD.Yc = MD.Yt; MD.S = 0.015*MD.G12*1e3;               % max-strain allowables of Le Riche, Haftka 1995 as strengths
FD = defaultFail(2); sq = @(s) [s{:}];                                     % maximum strain criterion
s45 = @(k) repmat([45 -45],1,k); s0 = @(k) zeros(1,2*k); s90 = @(k) 90*ones(1,2*k);
oS = struct('plies',64,'objective','buckling','contig',0,'mn',2,'t',0.127);
OS = layupOptimise(MD,1,struct('a',508,'b',254),[-lbD;-lbD;0;0;0;0],HZ,FD,oS);
dS = {sq({s45(1) s90(5) s45(1) s90(4) s45(1) s90(4)}), sq({s90(1) s45(1) s90(3) s45(1) s90(4) s45(1) s90(5)}), sq({s45(1) s90(4) s45(1) s90(9) s45(1)}), ...
      sq({s90(5) s45(2) s90(1) s45(3) s90(1) s45(4)}), sq({s90(2) s45(2) s90(8) s45(1) s90(3)})};                     % Soremekun et al. 2001 Table 3 (correct ones)
ES = layupOptimise(MD,1,struct('a',508,'b',254),[-lbD;-lbD;0;0;0;0],HZ,FD,setfield(oS,'designs',dS));
rows(end+1,:) = rec('BD1 Soremekun et al. 2001: 64 plies, 20 x 10 in, Nx = Ny = 1 lb/in: the optimum 3973.01 is reached and proven, and their five printed designs have it (max relative difference)',0, ...
    max(abs([OS.lam(1); ES.lamB(:)]/3973.01 - 1))/double(OS.proven),5e-6,sprintf('proven %d, %d nodes',OS.proven,OS.nodes));
LD = [13000 1625; 12500 3125; 9800 4900]*lbD; oL = struct('plies',[40 64],'objective','minplies','contig',4,'sf',1.5,'mn',10,'t',0.127,'top',400);
dL = {sq({s45(5) s0(2) s45(1) s0(2) s90(1) s0(1)}), sq({s45(2) s90(1) s45(3) s0(1) s45(1) s0(2) s45(1) s0(1)}), sq({s90(1) s45(2) s90(1) s45(1) s90(1) s45(1) s45(5)})};   % Le Riche, Haftka 1995 Table 2
pL = zeros(3,1); eL = zeros(3,1); nL = zeros(3,1); okL = true;
for kD = 1:3
    OL = layupOptimise(MD,1,struct('a',508,'b',127),[-LD(kD,:)';0;0;0;0],HZ,FD,oL); EL = layupOptimise(MD,1,struct('a',508,'b',127),[-LD(kD,:)';0;0;0;0],HZ,FD,setfield(oL,'designs',dL(kD)));
    pL(kD) = OL.plies; eL(kD) = abs(EL.lam/OL.lam(1) - 1); nL(kD) = nnz(OL.lam >= 0.999*OL.lam(1)); okL = okL && OL.proven && OL.provenBelow;
end
rows(end+1,:) = rec('BD2 Le Riche, Haftka 1995 load cases 1-3 (max strain x 1.5, buckling, 4-ply contiguity): minimum thickness 48 plies proven (no feasible 44-ply design), and their designs are global optima (1 = yes)',1, ...
    double(okL && all(pL == 48) && max(eL) < 1e-9 && nL(2) == 3 && nL(1) > 13),0,sprintf('plies %s; designs within 0.1 %% of the optimum: %s (paper: >13, 3, 13)',mat2str(pL'),mat2str(nL')));
LM = [12000 1500; 10800 2700; 9000 4500]*lbD; dM = sq({s90(2) s45(3) s0(2) s45(1) s0(2) s90(1) s0(1)});
OM = layupOptimise(MD,1,struct('a',508,'b',127),[-LM';zeros(4,3)],HZ,FD,oL); EM = layupOptimise(MD,1,struct('a',508,'b',127),[-LM';zeros(4,3)],HZ,FD,setfield(oL,'designs',{dM}));
rows(end+1,:) = rec('BD3 Le Riche, Haftka 1995 multiple load case (three load sets at once): 48 plies proven, their design feasible and optimal (1 = yes)',1, ...
    double(OM.proven && OM.provenBelow && OM.plies == 48 && EM.lam >= 1 && abs(EM.lam/OM.lam(1) - 1) < 1e-9),0,sprintf('optimum %.4f, theirs %.4f',OM.lam(1),EM.lam));
oB = struct('plies',24,'contig',4,'min10',true,'outer45',true,'no090',true,'mn',6,'t',0.127,'top',5); gB = dec2base(0:3^6-1,3) - '0' + 1; stB = [0 0; 45 -45; 90 90];
allB = arrayfun(@(r) reshape(stB(gB(r,:),:)',1,[]),(1:size(gB,1))','UniformOutput',false); eBD = 0;
for objB = {'buckling','failure','both'}
    oBo = setfield(oB,'objective',objB{1}); OB = layupOptimise(MD,1,struct('a',300,'b',200),[-50;-20;0;0;0;0],HZ,FD,oBo);
    EB = layupOptimise(MD,1,struct('a',300,'b',200),[-50;-20;0;0;0;0],HZ,FD,setfield(oBo,'designs',allB)); sc = sort(EB.lam(EB.ok),'descend');
    eBD = max(eBD,max(abs(OB.lam(:) - sc(1:numel(OB.lam)))./sc(1)));
end
rows(end+1,:) = rec('BD4 branch and bound = full enumeration (729 designs, all rules on): the five best scores for the buckling, failure and combined objectives (max relative difference)',0,eBD,1e-12,'');
dR = {[s45(1) s0(3) s90(2)], [s0(1) s45(1) s90(1) s45(1) s0(1) s90(1)], [s45(1) 0 0 90 90 s45(1) s0(1) s90(1)], [s45(1) s90(1) s45(1) s90(1) s45(1) s90(1) s45(1) s90(1) s45(1) s0(1) s45(1)], [s45(1) s0(1) s45(1) s90(1) s45(1) s0(1)]};
ER = layupOptimise(MD,1,struct('a',300,'b',200),[-50;-20;0;0;0;0],HZ,FD,setfield(oB,'designs',dR));
rows(end+1,:) = rec('BD5 rule checks on hand-made layups: 6 contiguous 0 deg, 0 deg outside, a 0/90 contact, under 10 % 0 deg, a valid one (expected [0 0 0 0 1])',1,double(isequal(ER.ok(:)',[false false false false true])),0,mat2str(ER.ok(:)'));
LX = makeLaminate(MD,'gr',[0 90 0 90 90 0 90 0],0.127); RX = cltAnalyze(MD,LX,zeros(6,1),0,HZ); PXb = ssPlateInput(RX,LX,300,200,24,16); PXb.analysis = 'buckle'; PXb.nmodes = 1;
PXb.lines = [1 0 0 1 0 0; 2 0 0 -1 0 0; 3 0 0 0 0.5 0; 4 0 0 0 -0.5 0]; RXb = plateSolve(PXb);   % Nx = -1, Ny = -0.5 N/mm (compression)
EX = layupOptimise(MD,1,struct('a',300,'b',200),[-1;-0.5;0;0;0;0],HZ,FD,struct('designs',{{[0 90 0 90]}},'t',0.127,'mn',10));
rows(end+1,:) = rec('BD6 closed-form buckling (cross-ply, D16 = D26 = 0) = finite-element buckling of the simply supported plate under Nx, Ny',EX.lamB,RXb.buck.lambda(1),0.01,'FSDT elements, 24 x 16');
OK7 = layupOptimise(MD,1,struct('a',508,'b',254),[-lbD;-lbD;0;0;0;0],HZ,FD,setfield(oS,'maxNodes',50)); okI = 0;
bI = {struct('plies',62),struct('plies',64,'objective','foo'),struct('plies',64,'stacks',[30 30])};
for kD = 1:3, try, layupOptimise(MD,1,struct('a',508,'b',254),[-lbD;-lbD;0;0;0;0],HZ,FD,bI{kD}); catch ME, okI = okI + strcmp(ME.identifier,'layupOptimise:input'); end, end
try, layupOptimise(MD,1,struct('a',508,'b',254),[-lbD;0;0;1;0;0],HZ,FD,oS); catch ME, okI = okI + strcmp(ME.identifier,'layupOptimise:input'); end
rows(end+1,:) = rec('BD7 node limit: not proven, the reported bound is above the best found; wrong inputs refused (plies not a multiple of 4, unknown objective, an unbalanced stack (30, 30), moments) (1 = yes)',1, ...
    double(~OK7.proven && OK7.bound >= OK7.lam(1) && okI == 4),0,sprintf('bound %.4g, best %.4g, refused %d of 4',OK7.bound,OK7.lam(1),okI));
ws = struct();
ws.FD = FD;
ws.MD = MD;
ws.allB = allB;
ws.oB = oB;
end
