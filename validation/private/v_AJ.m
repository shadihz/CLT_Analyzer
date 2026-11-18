function [rows,ws] = v_AJ(rows)
% AJ. ply failure criteria against the World-Wide Failure Exercise: Soden, Hinton, Kaddour, Compos. Sci. Technol. 58 (1998) Table 1 (properties), 62 (2002) Tables 1-3, 6a, 4 (tests)
fx_ = fixture('PRE'); H = fx_.H;
TW = readtable(fullfile(fileparts(fileparts(mfilename('fullpath'))),'benchmarks','wwfe2002_lamina.csv'),'TextType','char','Delimiter',',','ReadVariableNames',true);
pW = struct('E1',[53.48 17.7 5.83 0.278 1140 570 35 114 72],'T',[138 11 5.5 0.28 1500 900 27 200 80],'E2',[45.6 16.2 5.83 0.278 1280 800 40 145 73]); setsW = {'E1','T','E2'}; twW = {'E-glass/LY556, transverse + shear','T300/914C, longitudinal + shear','E-glass/MY750, longitudinal + transverse'}; tolW = [0.12 0.20 0.05]; nWall = 0; unsW = 0;
for kW = 1:3
    idW = strcmp(TW.set,setsW{kW}); sW3 = [TW.s1(idW) TW.s2(idW) TW.t12(idW)]; qW = pW.(setsW{kW}); MW = isotropicMaterial('w',qW(1),qW(4),1); MW.E2 = qW(2); MW.G12 = qW(3); MW.Xt = qW(5); MW.Xc = qW(6); MW.Yt = qW(7); MW.Yc = qW(8); MW.S = qW(9);
    [~,srW] = failCalc(sW3,0*sW3,0*sW3,0*sW3,ones(size(sW3,1),1),MW,defaultFail(),4); nWall = nWall + numel(srW); unsW = max(unsW,max(srW));
    rows(end+1,:) = rec(sprintf('AJ1 Tsai-Wu on %d lamina tests, %s: mean error of predicted / measured (fraction)',numel(srW),twW{kW}),0,mean(abs(srW - 1)),tolW(kW),sprintf('over-predicts %.0f %% of the points, by up to %.0f %%',100*mean(srW > 1),100*(max(srW) - 1))); %#ok<AGROW>
    [~,srH] = failCalc(sW3,0*sW3,0*sW3,0*sW3,ones(size(sW3,1),1),MW,defaultFail(),5);
    rows(end+1,:) = rec(sprintf('AJ2 Hashin on the same tests, %s: mean error (fraction)',twW{kW}),0,mean(abs(srH - 1)),0.20,sprintf('over-predicts %.0f %% of the points, by up to %.0f %%',100*mean(srH > 1),100*(max(srH) - 1))); %#ok<AGROW>
end
MG5 = isotropicMaterial('g',45.6,0.278,1); MG5.E2 = 16.2; MG5.G12 = 5.83; MG5.Xt = 1280; MG5.Xc = 800; MG5.Yt = 40; MG5.Yc = 145; MG5.S = 73; MG5.a1 = 8.6e-6; MG5.a2 = 26.4e-6; HW = H; HW.on = true; HW.T = 23; HW.Tsf = 120; HW.Mc = 0; HW.degrade = false;
L55 = makeLaminate(MG5,'g',[55 -55 -55 55],0.25); wp = [69 92;106 106;137 116;134 103;197 124;209 122;300 151;271 135;302 151;268 134]; sW0 = zeros(10,1); sW1 = sW0;
for kW = 1:10, sW0(kW) = min(min(failAll(cltAnalyze(MG5,L55,[wp(kW,2);wp(kW,1);0;0;0;0],0,H),defaultFail()).SR(:,4))); sW1(kW) = min(min(failAll(cltAnalyze(MG5,L55,[wp(kW,2);wp(kW,1);0;0;0;0],0,HW),defaultFail()).SR(:,4))); end
rows(end+1,:) = rec('AJ3 +-55 tubes: first-ply failure comes well before the measured first leak, mean ratio without residual stress below 0.7 (1 = yes)',1,double(mean(sW0) < 0.7),0,sprintf('mean %.2f, with residual stress %.2f: a leak needs a crack path, it is not first-ply failure',mean(sW0),mean(sW1)));
MLY = MG5; MLY.E1 = 53.48; MLY.E2 = 17.7; MLY.Xt = 1140; MLY.Xc = 570; MLY.Yt = 35; MLY.Yc = 114; MLY.S = 72; L30 = makeLaminate(MLY,'g',[90 30 -30 -30 30 90],[0.172 0.414 0.414 0.414 0.414 0.172]); f30 = [292.3 312;592.3 157.5;730.8 385.5;557.7 269.3;720.5 384;548.7 405;-266.7 67.5;628.2 277.5;39.9 -107.2;-179.2 -82.4;-348.5 -40;577.2 0;-346.5 0;0 291;0 -113.6]; s30 = zeros(15,1);
for kW = 1:15, s30(kW) = min(failAll(cltAnalyze(MLY,L30,[2*f30(kW,1);2*f30(kW,2);0;0;0;0],0,HW),defaultFail()).SR(:,4)); end
rows(end+1,:) = rec('AJ4 (90/+-30/90): first-ply prediction / measured FINAL failure, median below 1 (1 = yes): first-ply is mostly a lower bound',1,double(median(s30) < 1),0,sprintf('but above final on %d of 15 points, up to %.1f times: not a safe limit under compression',nnz(s30 > 1),max(s30)));
ws = struct();
ws.HW = HW;
ws.L30 = L30;
ws.L55 = L55;
ws.MG5 = MG5;
ws.MLY = MLY;
end
