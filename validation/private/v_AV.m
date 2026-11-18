function [rows,ws] = v_AV(rows)
% AV. transient moisture diffusion through the thickness (roadmap E5 stage B); exact solutions and data: Shen, Springer 1976 (benchmarks/shen1976.source.txt)
fx_ = fixture('A'); s = fx_.s;
fx_ = fixture('AJ'); L55 = fx_.L55; MG5 = fx_.MG5;
fx_ = fixture('AU'); HG = fx_.HG; LU = fx_.LU; MU = fx_.MU;
fx_ = fixture('PRE'); H = fx_.H;
jV = (0:200)'; cEx = @(x,ts) 1 - 4/pi*sum(sin((2*jV + 1)*pi*x(:)')./(2*jV + 1).*exp(-(2*jV + 1).^2*pi^2*ts),1)';   % Eq. 17, x = 0..1, ts = D t / h^2
gEx = @(ts) 1 - 8/pi^2*sum(exp(-(2*jV + 1).^2*pi^2*ts)./(2*jV + 1).^2);                                             % Eq. 19
tsV = [0.02 0.1 0.5]; SV = fickSolve(1,1,1,1,0,'both',tsV); eP = 0; eG = 0;
for kV = 1:3, eP = max(eP,max(abs(SV.M(:,kV) - cEx(SV.z + 0.5,tsV(kV))))); eG = max(eG,abs(SV.Mbar(kV) - gEx(tsV(kV)))); end
rows(end+1,:) = rec('AV1 Fick solver, plate wet on both faces: moisture profile against the exact solution (Jost, Eq. 17) at D t/h^2 = 0.02, 0.1, 0.5 (max error / Mm)',0,eP,0.005,'');
rows(end+1,:) = rec('AV2 weight gain against the exact solution (Eq. 19) at the same times (max error / Mm)',0,eG,0.005,'');
SV1 = fickSolve(1,1,1,1,0,'top',tsV);
rows(end+1,:) = rec('AV3 wet on one face only: weight gain = both faces with s = 2h (max error / Mm)',0,max(abs(SV1.Mbar(:) - arrayfun(@(ts) gEx(ts/4),tsV(:)))),0.005,'Shen, Springer: s = 2h');
[DV,MmV] = moistureData({'T300/Fiberite 1034'},350,90);
rows(end+1,:) = rec('AV4 T300/1034 at 350 K and 90 percent: Mm = 0.00014 phi^2 = 1.13 percent, D = 2.6e-7 mm^2/s (max error)',0,max(abs([MmV/1.134 - 1, DV/2.6e-7 - 1])),1e-3,'Eq. 10, Example 1');
gAp = @(ts) 1 - exp(-7.3*ts.^0.75);                                                                % the paper's approximate Eq. 4
SV4 = fickSolve(12.5,DV,MmV,1,0.5,'both',linspace(1e6,1.5e8,300)); tV4 = interp1(SV4.Mbar,SV4.t,1.0); gT4 = (1 - 0.5)/(MmV - 0.5);
tAp4 = 12.5^2/DV*(-log(1 - gT4)/7.3)^(1/0.75); tEx4 = 12.5^2/DV*fzero(@(ts) gEx(ts) - gT4,[1e-4 1]);
rows(end+1,:) = rec('AV5 Example 1, 12.5 mm plate from 0.5 to 1 percent: the paper''s 7.6e7 s from Eq. 4 with the stored data, and the solver = exact Eq. 19 (max error)',0, ...
    max(abs([tAp4/7.6e7 - 1, tV4/tEx4 - 1])),0.01,sprintf('exact %.3g s, approximate %.3g s',tEx4,tAp4));
[DV2,MmV2] = moistureData({'T300/Fiberite 1034'},333,10); SV5 = fickSolve(12.5,DV2,MmV2,1,1.0,'both',10*86400); tsV5 = DV2*10*86400/12.5^2;
rows(end+1,:) = rec('AV6 Example 2, drying 10 days at 333 K and 10 percent: the paper''s 0.97 percent from Eq. 4, and the solver = exact Eq. 19 (max error, percent)',0, ...
    max(abs([1 + gAp(tsV5)*(MmV2 - 1) - 0.97, SV5.Mbar(end) - (1 + gEx(tsV5)*(MmV2 - 1))])),0.005,sprintf('exact %.3f, approximate %.3f percent: Eq. 4 is poor at small D t/h^2',1 + gEx(tsV5)*(MmV2 - 1),1 + gAp(tsV5)*(MmV2 - 1)));
SV6 = fickSolve([1;3],[1;0.1],[2;1],[1;2],0,'both',200);
rows(end+1,:) = rec('AV7 two layers, long exposure: every ply saturated, laminate moisture = weight average of Mm [percent]',(1*1*2 + 3*2*1)/(1*1 + 3*2),SV6.Mbar(end),1e-6,'');
HV = H; HV.on = true; HV.T = 23; HV.Tsf = 23; HV.Mc = 0.8; HV.degrade = false; RV0 = cltAnalyze(MG5,L55,[100;20;0;0;0;0],0,HV);
HV1 = HV; HV1.Mprof = fickSolve(L55.t,ones(4,1),0.8*ones(4,1),ones(4,1),0.8,'both',1); RV1 = cltAnalyze(MG5,L55,[100;20;0;0;0;0],0,HV1);
rows(end+1,:) = rec('AV8 a uniform profile in the laminate analysis = the uniform moisture content (max stress difference / max stress)',0,max(abs(RV1.sigG(:) - RV0.sigG(:)))/max(abs(RV0.sigG(:))),1e-10,'');
MV = MU; MV.b1 = 0.003; MV.b2 = 0.003; HV2 = HG; HV2.dTz = 0; HV2.Mc = 0; zV = linspace(-1,1,9)'; HV2.Mprof = struct('z',zV,'M',1 + (zV + 1)/2,'t',1,'Mbar',1.5);
RV2 = cltAnalyze(MV,LU,zeros(6,1),0,HV2);
rows(end+1,:) = rec('AV9 free isotropic plate, linear moisture profile 1 to 2 percent: curvature = beta dM / h, no stress (max error)',0, ...
    max([abs(RV2.kap(1:2) - 0.003*0.01/2)/(0.003*0.01/2); max(abs(RV2.sigG(:)))/(70e3*0.003*0.01)]),1e-10,'exact');
ws = struct();
end
