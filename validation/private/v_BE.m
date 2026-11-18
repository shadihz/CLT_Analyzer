function [rows,ws] = v_BE(rows)
% BE. layup optimisation features from the user's LaminateOptimizer.m (stiffness index, all criteria, required thickness, angle sets)
fx_ = fixture('AL'); ML = fx_.ML;
fx_ = fixture('AZ'); FZ = fx_.FZ; HZ = fx_.HZ;
fx_ = fixture('BD'); FD = fx_.FD; MD = fx_.MD; allB = fx_.allB; oB = fx_.oB;
ESq = layupOptimise(ML,1,struct('a',300,'b',200),[100;30;20;0;0;0],HZ,FZ,struct('designs',{{[45 -45 0 90]}},'objective','failure'));
LU = makeLaminate(ML,ML.name{1},[0 0],0.125); LQ = makeLaminate(ML,ML.name{1},[45 -45 0 90 90 0 -45 45],0.0625);
EU = layupOptimise(ML,1,struct('a',300,'b',200),[100;0;0;0;0;0],HZ,FZ,struct('designs',{{0}},'objective','failure'));
siU = cltAnalyze(ML,LU,zeros(6,1),0,HZ).Ex/cltAnalyze(ML,LQ,zeros(6,1),0,HZ).Ex;
oE = struct('plies',24,'objective','stiffness','contig',4,'min10',true,'outer45',true,'mn',6,'t',0.127,'top',5);
OE = layupOptimise(MD,1,struct('a',300,'b',200),[-60;-30;0;0;0;0],HZ,FD,oE); EE = layupOptimise(MD,1,struct('a',300,'b',200),[-60;-30;0;0;0;0],HZ,FD,setfield(oE,'designs',allB));
fE = EE.ok & EE.lamB >= 1 & EE.lamF >= 1; scE = sort(EE.si(fE),'descend');
rows(end+1,:) = rec('BE1 stiffness index (strain energy of the quasi-isotropic laminate / this one): 1 for equal 0/+-45/90, Ex / Ex(QI) for 0 deg under Nx; stiffness objective = full enumeration (max error)',0, ...
    max([abs(ESq.si - 1), abs(EU.si/siU - 1), max(abs(OE.lam(:) - scE(1:numel(OE.lam)))/scE(1)), double(~OE.proven)]),1e-12,sprintf('SI(0 deg) %.4f, best SI %.4f',EU.si,OE.lam(1)));
EC = layupOptimise(ML,1,struct('a',300,'b',200),[100;0;0;0;0;0],HZ,FZ,struct('designs',{{0}},'objective','failure'));
rows(end+1,:) = rec('BE2 0 deg laminate under Nx: first-ply load = Xt h / Nx for max stress, max strain, Tsai-Hill, Tsai-Wu and Hashin, Hashin mode fibre tension (max relative error)',0, ...
    max(abs(EC.fpfAll/(ML.Xt*0.25/100) - 1)) + double(~contains(EC.modes{1,5},'Fibre tension')),1e-9,sprintf('%s; Hashin mode %s',mat2str(round(EC.fpfAll,4)),EC.modes{1,5}));
dT = {[45 -45 0 0 90 90]}; ET = layupOptimise(MD,1,struct('a',300,'b',200),[-30;-10;0;0;0;0],HZ,FD,struct('designs',{dT},'objective','buckling','t',0.127));
ET2 = layupOptimise(MD,1,struct('a',300,'b',200),[300;0;0;0;0;0],HZ,FD,struct('designs',{dT},'objective','failure','t',0.127));
rows(end+1,:) = rec('BE3 required ply thickness for factor 1: t lambda_b^(-1/3) when buckling governs (D ~ t^3), t / lambda_f when failure governs (in-plane, no environment) (max relative error)',0, ...
    max(abs([ET.treq/(0.127*ET.lamB^(-1/3)), ET2.treq/(0.127/ET2.lamF)] - 1)),1e-6,sprintf('%.4g mm, %.4g mm',ET.treq,ET2.treq));
OA1 = layupOptimise(MD,1,struct('a',300,'b',200),[-50;-20;0;0;0;0],HZ,FD,setfield(rmfield(oB,'top'),'objective','both')); OA2 = layupOptimise(MD,1,struct('a',300,'b',200),[-50;-20;0;0;0;0],HZ,FD,setfield(setfield(rmfield(oB,'top'),'objective','both'),'angles',[90 0 45]));
OA3 = layupOptimise(MD,1,struct('a',300,'b',200),[-50;-20;0;0;0;0],HZ,FD,struct('plies',16,'objective','both','angles',[0 30 60 90],'contig',4,'t',0.127));
rows(end+1,:) = rec('BE4 allowed angles build the stacks: [90 0 45] = the default stacks (same optimum), [0 30 60 90] gives 0_2, +-30, +-60, 90_2 (1 = yes)',1, ...
    double(OA1.lam(1) == OA2.lam(1) && isequal(OA3.stacks,[0 0; 30 -30; 60 -60; 90 90]) && all(ismember(OA3.designs(1,:),[0 30 -30 60 -60 90]))),0,mat2str(OA3.designs(1,:)));
ws = struct();
end
