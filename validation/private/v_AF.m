function [rows,ws] = v_AF(rows)
% AF. open-hole tests: Nuismer and Whitney, ASTM STP 593 (1975) Tables 1, 3, 4; d0 = 0.04 in, a0 = 0.15 in as published (fitted to other data, so these are predictions)
fx_ = fixture('A'); Ri = fx_.Ri;
fx_ = fixture('PRE'); H = fx_.H;
TN = readtable(fullfile(fileparts(fileparts(mfilename('fullpath'))),'benchmarks','nuismer1975.csv'),'TextType','char','Delimiter',',','ReadVariableNames',true); nN = height(TN); erN = zeros(nN,2); ksi = 6.894757e-3;
mN = struct('graphite',[21.4 1.6 0.77 0.29],'glass',[5.6 1.2 0.6 0.26]); ktX = [0 0];
for kN = 1:nN
    pN = mN.(TN.material{kN}); MNw = isotropicMaterial('n',pN(1)*1e3*ksi,pN(4),1); MNw.E2 = pN(2)*1e3*ksi; MNw.G12 = pN(3)*1e3*ksi;
    if strcmp(TN.layup{kN},'QI'), aN = [0 45 -45 90 90 -45 45 0]; else, aN = [0 90 0 90 90 0 90 0]; end
    RN2 = cltAnalyze(MNw,makeLaminate(MNw,'n',aN,0.25),zeros(6,1),0,H); nsN = notchedStrength(RN2,TN.s0_ksi(kN),TN.d_in(kN),Inf,0.04,0.15);
    erN(kN,:) = [nsN.PSC nsN.ASC]/TN.s_infinite_ksi(kN) - 1;
    if strcmp(TN.layup{kN},'CP'), ktX(1 + strcmp(TN.material{kN},'graphite')) = nsN.KT; end
end
rows(end+1,:) = rec('AF1 orthotropic Kt, (0/90) glass, against the published value',3.74,ktX(1),0.005,'Nuismer and Whitney 1975');
rows(end+1,:) = rec('AF2 orthotropic Kt, (0/90) graphite, against the published value',5.11,ktX(2),0.005,'Nuismer and Whitney 1975');
rows(end+1,:) = rec('AF3 16 open-hole tests, point stress, published d0: mean absolute error (fraction)',0,mean(abs(erN(:,1))),0.15,sprintf('largest %.0f %%',100*max(abs(erN(:,1)))));
rows(end+1,:) = rec('AF4 16 open-hole tests, average stress, published a0: mean absolute error (fraction)',0,mean(abs(erN(:,2))),0.15,sprintf('largest %.0f %%',100*max(abs(erN(:,2)))));
dW = [3.175 6.35 12.7 25.4]; sW = [478 433 374 331];                                  % Wisnom and Hallett, Composites A 40 (2009) Table 1, IM7/8552 quasi-isotropic, thin ply blocks, W = 5 D
frW = @(x,d) notchedStrength(Ri,1,d,5*d,x,1).PSC; d0G = logspace(-1,1.5,120); resW = arrayfun(@(x) norm(arrayfun(@(d) frW(x,d),dW)/norm(arrayfun(@(d) frW(x,d),dW)) - sW/norm(sW)),d0G); [~,iW] = min(resW); d0W = d0G(iW); fW = arrayfun(@(d) frW(d0W,d),dW); s0W = (sW*transpose(fW))/(fW*transpose(fW));
rows(end+1,:) = rec('AF5 IM7/8552, D = 3.175 to 25.4 mm: least-squares fit of s0 and one d0, largest misfit (fraction): one fixed d0 cannot follow this size effect exactly',0,max(abs(s0W*fW./sW - 1)),0.08,sprintf('s0 = %.0f MPa, d0 = %.2f mm: a fit, not a prediction',s0W,d0W));
ws = struct();
ws.sW = sW;
end
