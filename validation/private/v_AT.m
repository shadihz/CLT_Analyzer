function [rows,ws] = v_AT(rows)
% AT. nonlinear in-plane shear, Ramberg-Osgood gamma = tau/G + (tau/K)^n (roadmap E3); data: Soden, Hinton, Kaddour 1998, Tables 4-7 (benchmarks/soden1998_shear.csv)
fx_ = fixture('AJ'); HW = fx_.HW; L55 = fx_.L55; MG5 = fx_.MG5;
fx_ = fixture('AK'); FK = fx_.FK; TK = fx_.TK;
fx_ = fixture('PRE'); H = fx_.H;
roT = [80 5; Inf 5]; gT = [0.002 0.01 0.03]'; [tT,GsT] = shearLaw(gT,5830,roT(1,:)); tL = shearLaw(gT,5830,roT(2,:));
rows(end+1,:) = rec('AT1 ply law: the stress returned satisfies gamma = tau/G + (tau/K)^n, secant = tau/gamma, K = Inf is linear (max error)',0, ...
    max([abs(tT/5830 + (tT/80).^5 - gT)./gT; abs(GsT - tT./gT)./GsT; abs(tL - 5830*gT)./tL]),1e-12,'Newton from the linear side');
roW = shearLawData({'E-glass/MY750 epoxy'}); MGn = MG5; RAT0 = cltAnalyze(MGn,L55,[100;50;0;0;0;0],0,H); RAT1 = cltSecant(MGn,L55,[100;50;0;0;0;0],H,[NaN NaN]);
rows(end+1,:) = rec('AT2 no shear law: the secant analysis is the linear CLT (max strain difference)',0,max(abs(RAT1.eps0 - RAT0.eps0))/max(abs(RAT0.eps0)),1e-12,'');
L45 = makeLaminate(MGn,'g',[45 -45 -45 45],0.25); RAT = cltSecant(MGn,L45,[120;0;0;0;0;0],H,roW); gAT = RAT.eps0(1) - RAT.eps0(2); tAT = 120/1/2;
rows(end+1,:) = rec('AT3 [+-45]s in tension (ASTM D3518): ply shear stress = sx/2 and ex - ey = gamma(tau) of the law (max error)',0, ...
    max([abs(max(abs(RAT.sigM(:,3))) - tAT)/tAT, abs(gAT - (tAT/5830 + (tAT/roW(1))^roW(2)))/gAT]),1e-6,sprintf('gamma = %.2f %% at tau = %.0f MPa',100*gAT,tAT));
TS = readtable(fullfile(fileparts(fileparts(mfilename('fullpath'))),'benchmarks','soden1998_shear.csv'),'TextType','char','Delimiter',',','ReadVariableNames',true);
nmS = {'AS4','T300','MY750','LY556'}; GS = [6600 5500 5830 5830]; roS = shearLawData({'AS4/3501-6','T300/BSL914C','E-glass/MY750 epoxy','E-glass/LY556 epoxy'}); eS = zeros(1,4);
for kS = 1:4
    dS = TS(strcmp(TS.set,nmS{kS}) & TS.tau > 0,:); eS(kS) = max(abs(shearLaw(dS.gamma_pct/100,GS(kS),roS(kS,:)) - dS.tau)./dS.tau);
end
rows(end+1,:) = rec('AT4 stored Ramberg-Osgood fits against the measured curves of the four WWFE laminae (max error per point)',0,max(eS),0.05,sprintf('AS4 %.1f, T300 %.1f, MY750 %.1f, LY556 %.1f %%',100*eS));
FK4 = FK; idT = strcmp(TK.set,'A55'); sT = [TK.sx(idT) TK.sy(idT) TK.sxy(idT)]; HT = HW; HT.Tsf = 120; rT = zeros(size(sT,1),2);
for iT = 1:size(sT,1)
    rT(iT,1) = progressiveFailure(MG5,L55,[sT(iT,:)*1 0 0 0],HT,FK4,4).ult;
    rT(iT,2) = progressiveFailure(MG5,L55,[sT(iT,:)*1 0 0 0],HT,FK4,4,struct('ro',roW)).ult;
end
rows(end+1,:) = rec('AT5 +-55 tubes (A55): nonlinear shear does not make the ultimate worse (mean error, nonlinear minus linear)',0,max(0,mean(abs(rT(:,2) - 1)) - mean(abs(rT(:,1) - 1))),0.02, ...
    sprintf('measured: linear %.0f %%, nonlinear %.0f %% mean error; medians %.2f and %.2f',100*mean(abs(rT(:,1) - 1)),100*mean(abs(rT(:,2) - 1)),median(rT(:,1)),median(rT(:,2))));
PT0 = progressiveFailure(MG5,L55,[100;50;0;0;0;0],H,FK4,4); PT1 = progressiveFailure(MG5,L55,[100;50;0;0;0;0],H,FK4,4,struct('ro',[NaN NaN]));
rows(end+1,:) = rec('AT6 ply discount with no shear law is unchanged (max difference of the events)',0,max(abs(PT1.events(:) - PT0.events(:))),0,'');
RAT0.cls = classifyLaminate(RAT0,L55); RAT0.fail = failAll(RAT0,FK); sAT = buildReport(RAT0,L55,MGn,roW);
rows(end+1,:) = rec('AT7 laminate report with a shear law shows the +-45 block and names the source (1 = yes)',1,double(contains(sAT,'+-45 SHEAR TEST') && contains(sAT,'Soden')),0,'');
ws = struct();
end
