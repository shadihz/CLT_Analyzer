function [rows,ws] = v_AZ(rows)
% AZ. parametric study and sensitivity (roadmap F2 stage A); closed forms and Euler's theorem for homogeneous functions
fx_ = fixture('A'); c = fx_.c; s = fx_.s;
fx_ = fixture('AL'); ML = fx_.ML;
fx_ = fixture('G'); in = fx_.in;
fx_ = fixture('PRE'); E1 = fx_.E1; E2 = fx_.E2; G12 = fx_.G12; nm = fx_.nm;
HZ = defaultEnv(); FZ = defaultFail(); LZ1 = makeLaminate(ML,1,0,1); thZ = 0:15:90;
TZ = paramStudy(ML,LZ1,[100;0;0;0;0;0],HZ,FZ,struct('kind','angle','plies',1),thZ); cZ = cosd(thZ(:)); sZ = sind(thZ(:));
ExZ = 1./(cZ.^4/ML.E1 + (1/ML.G12 - 2*ML.nu12/ML.E1)*cZ.^2.*sZ.^2 + sZ.^4/ML.E2);
rows(end+1,:) = rec('AZ1 angle sweep of one ply: Ex(theta) = transformation of the compliance (max error / E1)',0,max(abs(TZ.Ex/1e3 - ExZ))/ML.E1,1e-9,'theta = 0, 15, ..., 90; Ex in MPa, library moduli in GPa');
SZ1 = sensitivity(ML,LZ1,[100;0;0;0;0;0],HZ,FZ,0.01); gZ = @(T,nm,c) T.(c)(strcmp(T.input,nm));
rows(end+1,:) = rec('AZ2 0 deg ply under Nx: first-ply load = Xt h, and its sensitivity is 1 to Xt and to the thickness, 0 to E2 (max error)',0, ...
    max(abs([TZ.fpf(1)*100/(ML.Xt*1) - 1, gZ(SZ1,[ML.name{1} ' Xt'],'fpf') - 1, gZ(SZ1,'thickness (all plies)','fpf') - 1, gZ(SZ1,[ML.name{1} ' E2'],'fpf')])),1e-6,'Tsai-Wu gives Xt under sigma1 alone');
LZq = makeLaminate(ML,ML.name{1},[0 45 -45 90 90 -45 45 0],0.125); SZ = sensitivity(ML,LZq,[100;0;0;0;0;0],HZ,FZ,0.01); nZ = @(p) strcat(ML.name{1},{' '},p);
sumZ = @(ps,c) sum(cellfun(@(p) gZ(SZ,p,c),nZ(ps)));
eZ = [sumZ({'E1','E2','G12'},'Ex') - 1, sumZ({'E1','E2','G12'},'fpf'), sumZ({'Xt','Xc','Yt','Yc','S'},'fpf') - 1, gZ(SZ,'thickness (all plies)','fpf') - 1, gZ(SZ,'thickness (all plies)','Ex')];
rows(end+1,:) = rec('AZ3 quasi-isotropic: sensitivities sum as Euler''s theorem says (Ex degree 1 in E1, E2, G12; first-ply load degree 0 in the moduli, 1 in the strengths and the thickness) (max error)',0,max(abs(eZ)),2e-3,mat2str(round(eZ,5)));
TZ4 = paramStudy(ML,LZq,[100;0;0;0;0;0],HZ,FZ,struct('kind','angle','plies',[2 3 6 7]),[30 60]); LZd = LZq; LZd.th([2 3 6 7]) = [30 -30 -30 30]';
RZ = cltAnalyze(ML,LZd,[100;0;0;0;0;0],0,HZ); PZ = progressiveFailure(ML,LZd,[100;0;0;0;0;0],HZ,FZ,FZ.crit);
rows(end+1,:) = rec('AZ4 a sweep point (+-45 group set to +-30, signs kept) = the direct analysis (max relative difference)',0,max(abs([TZ4.Ex(1)/RZ.Ex, TZ4.fpf(1)/PZ.fpf, TZ4.ult(1)/PZ.ult] - 1)),1e-12,'');
TZ5 = paramStudy(ML,LZq,[100;0;0;0;0;0],HZ,FZ,struct('kind','T'),[23 80]); HZ5 = HZ; HZ5.on = true; HZ5.T = 80;
RZ5 = cltAnalyze(ML,LZq,[100;0;0;0;0;0],0,HZ5); PZ5 = progressiveFailure(ML,LZq,[100;0;0;0;0;0],HZ5,FZ,FZ.crit);
rows(end+1,:) = rec('AZ5 temperature sweep point (80 C, environment on) = the direct analysis (max relative difference)',0,max(abs([TZ5.Ex(2)/RZ5.Ex, TZ5.fpf(2)/PZ5.fpf] - 1)),1e-12,'thermal residual stresses included');
TZ6 = paramStudy(ML,LZq,[100;0;0;0;0;0],HZ,FZ,struct('kind','mat','mat',1,'prop','Yt'),ML.Yt*[1 2]); TZ6b = paramStudy(ML,LZq,[100;0;0;0;0;0],HZ,FZ,struct('kind','load','comp',2),[0 50]);
rows(end+1,:) = rec('AZ6 property and load sweeps: doubling Yt raises the first-ply load, adding Ny changes it, Ex unchanged by both (1 = yes)',1,double(TZ6.fpf(2) > TZ6.fpf(1) && TZ6b.fpf(2) ~= TZ6b.fpf(1) && all(abs(TZ6.Ex/TZ6.Ex(1) - 1) < 1e-12) && all(abs(TZ6b.Ex/TZ6b.Ex(1) - 1) < 1e-12)),0, ...
    sprintf('fpf %.4g -> %.4g; %.4g -> %.4g',TZ6.fpf,TZ6b.fpf));
bZ = {struct('kind','foo'),struct('kind','angle','plies',9),struct('kind','mat','mat',1,'prop','nope'),struct('kind','load','comp',7)}; okZ = 0;
for kZ = 1:4, try, paramStudy(ML,LZq,[100;0;0;0;0;0],HZ,FZ,bZ{kZ},1); catch ME, okZ = okZ + strcmp(ME.identifier,'paramStudy:par'); end, end
rows(end+1,:) = rec('AZ7 wrong study inputs are refused: unknown kind, ply out of range, unknown property, load component > 6 (refused)',4,okZ,0,'');
ws = struct();
ws.FZ = FZ;
ws.HZ = HZ;
end
