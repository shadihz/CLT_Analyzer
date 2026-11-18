function [rows,ws] = v_BC(rows)
% BC. basis values from test data, CMH-17 single-sample procedure (roadmap F2 stage C); sources in benchmarks/basisvalues.source.txt
fx_ = fixture('B'); k = fx_.k;
xS = [106.358 105.899 88.464 103.902 80.206 109.200 61.014 99.321 115.862 82.613 85.369 115.802 44.322 117.328 88.678 ...
      107.677 108.960 116.123 80.233 106.146 104.668 104.235];                                     % CMH-17-1H STAT17 Example 1 (ETW compression)
BS = basisValues(xS); gS = [BS.normal.osl 0.006051 1e-6; BS.lognormal.osl 0.000307 1e-6; BS.weibull.osl 0.0219 1e-4; BS.weibull.scale 104 0.5; BS.weibull.shape 7.29 0.005; ...
    BS.lognormal.mu 4.55 0.005; BS.lognormal.sigma 0.235 0.0005; BS.normal.B 61.5 0.05; BS.lognormal.B 60.8 0.05; BS.weibull.B 65.2 0.05; BS.nonpar.B 37.9 0.05; ...
    BS.normal.A 36.1 0.05; BS.lognormal.A 44.3 0.05; BS.weibull.A 41.5 0.05; BS.nonpar.A 13.0 0.05; BS.nonpar.rB 10 0; BS.mean 96.9 0.05; BS.sd 18.8 0.05];
rows(end+1,:) = rec('BC1 CMH-17 STAT17 Example 1 (22 values): OSLs, Weibull and lognormal parameters, B and A of all four models, Hanson-Koopmans rank, at the printed precision (max error / half the last digit)',0, ...
    max(abs(gS(:,1) - gS(:,2))./max(gS(:,3),eps)),1,sprintf('chosen: %s (STAT17: nonparametric); B %s',BS.chosen,mat2str(round([BS.normal.B BS.lognormal.B BS.weibull.B BS.nonpar.B],1))));
rows(end+1,:) = rec('BC2 ... the method chosen is nonparametric and the maximum normed residual test flags 44.322 only (STAT17: outlier after pooling) (1 = yes)',1, ...
    double(strcmp(BS.chosen,'nonparametric') && isequal(xS(BS.outliers),44.322)),0,mat2str(xS(BS.outliers)));
kT = [2 20.581 37.094; 3 6.157 10.553; 5 3.408 5.741; 10 2.355 3.981; 20 1.927 3.295; 50 1.646 2.862; 104 1.522 2.676; 133 1.492 2.631];   % CMH-17 Tables 8.5.10, 8.5.11
eK1 = max(abs([arrayfun(@(n) kFactor(n,0.10,0.95),kT(:,1)) - kT(:,2); arrayfun(@(n) kFactor(n,0.01,0.95),kT(:,1)) - kT(:,3)]));
nT = [3 6.158 0.95 0.10; 5 3.407 0.95 0.10; 11 2.275 0.95 0.10; 20 1.926 0.95 0.10; 50 1.646 0.95 0.10; 3 10.552 0.95 0.01; 20 3.295 0.95 0.01; ...
      6 4.408 0.99 0.10; 10 3.048 0.99 0.10; 50 1.821 0.99 0.10; 10 5.075 0.99 0.01; 50 3.124 0.99 0.01; 10 3.532 0.90 0.01];             % Natrella 1963 Table A-7 and its example
eK2 = max(abs(arrayfun(@(k) kFactor(nT(k,1),nT(k,4),nT(k,3)),1:size(nT,1))'./nT(:,2) - 1));   % relative: Natrella's small-n entries (n = 3, 6) differ from the exact (and nctinv) by 0.05-0.07 %
nAp = 16:200; eK3 = max(abs([(1.282 + exp(0.958 - 0.520*log(nAp) + 3.19./nAp))./arrayfun(@(n) kFactor(n,0.10,0.95),nAp), ...
    (2.326 + exp(1.34 - 0.522*log(nAp) + 3.87./nAp))./arrayfun(@(n) kFactor(n,0.01,0.95),nAp)] - 1));
rows(end+1,:) = rec('BC3 normal tolerance factors (exact noncentral t) = CMH-17 Tables 8.5.10, 8.5.11 within 0.003 and Natrella Table A-7 at confidence 0.90, 0.95, 0.99 within 0.1 %; CMH-17 approximation (used for n >= 16, as STAT17) within 0.2 % (max error / allowed)',0, ...
    max([eK1/0.003,eK2/0.001,eK3/0.002]),1,sprintf('CMH-17 %.1e, Natrella %.1e, approximation %.1e; CMH-17 kB used z = 1.282 (exact z gives up to 0.002 less)',eK1,eK2,eK3));
vT = [16 5.774 10.654; 18 5.605 10.311; 50 4.702 8.474; 80 4.477 8.017];                            % CMH-17 Tables 8.5.8, 8.5.9
vS = [2 690.804 1284.895; 5 13.145 24.45; 9 7.449 13.855; 10 6.711 12.573; 15 5.875 10.861];        % NCAMP Table 2-2 (= CMH-17 Tables 8.5.8, 8.5.9 for n >= 10)
eV = max(abs([arrayfun(@(n) weibullV(n,0.10),vT(:,1))./vT(:,2) - 1; arrayfun(@(n) weibullV(n,0.01),vT(:,1))./vT(:,3) - 1]));
rows(end+1,:) = rec('BC4 Weibull tolerance factors VB, VA: tables for n = 2 to 15 (NCAMP Table 2-2), the printed CMH-17 / NCAMP approximation for n >= 16 within 0.8 % of Tables 8.5.8, 8.5.9 (max error / allowed)',0, ...
    max([eV/0.008, max(abs([arrayfun(@(n) weibullV(n,0.10),vS(:,1)) - vS(:,2); arrayfun(@(n) weibullV(n,0.01),vS(:,1)) - vS(:,3)]))/1e-9, double(~isnan(weibullV(1,0.10)))]),1, ...
    sprintf('approximation %.2g (CMH-17 states 0.5 %%; the printed 5.1/(n-1) gives 0.7 %% at n = 16)',eV));
nc = [9.29 0.88 20 7.59 6.39 0; 3.49 0.22 19 3.06 2.76 0; 3.49 0.22 19 3.00 2.66 1; 55.31 2.87 20 49.78 45.84 0; 19.02 1.04 25 17.11 15.73 0; ...
      55.31 2.87 20 48.28 43.29 1; 41.44 1.86 20 36.45 32.90 1; 19.02 1.04 25 16.66 14.97 1; 99.35 3.44 16 92.35 87.41 0; 98.79 2.75 16 93.20 89.25 0];   % NCAMP NCP-RP-2009-028 Rev B: TT, TC, UNT1 CTD
eN = zeros(size(nc,1),1);
for kC = 1:size(nc,1)
    zC = linspace(-1,1,nc(kC,3)); zC = (zC - mean(zC))/std(zC); BN = basisValues(nc(kC,1) + nc(kC,2)*zC,struct('modcv',nc(kC,6) == 1));
    if nc(kC,6), gN = [BN.modcv.B BN.modcv.A]; else, gN = [BN.normal.B BN.normal.A]; end
    eN(kC) = max(abs(gN - nc(kC,4:5)));
end
rows(end+1,:) = rec('BC5 NCAMP Hexcel 8552 IM7 single-point Normal and modified-CV B-basis and A-estimates from mean, sd, n (10 cases; max error, rounding of the report 0.03)',0,max(eN),0.03,mat2str(round(eN',3)));
xW = [148 154 158 160 161 162 166 170 182 195 236]; BW = basisValues(xW);                                 % Stephens 1974, Illustration 2
rows(end+1,:) = rec('BC6 Anderson-Darling: Stephens 1974 Illustration 2 (weights), modified A2* = 1.095 for normality (Case 3)',1.095,BW.normal.adstar,0.0005/1.095,'A2 (1 + 4/n - 25/n^2)');
stC = RandStream('mt19937ar','Seed',11); nR = 2000; rjN = 0; rjW = 0; cvN = 0; cvW = 0; q10W = (-log(0.9))^(1/10);
for kC = 1:nR
    xN = 100 + 7*randn(stC,20,1); BN = basisValues(xN); rjN = rjN + (BN.normal.osl <= 0.05); cvN = cvN + (BN.normal.B < 100 - 1.2816*7);
    xV = (-log(rand(stC,20,1))).^(1/10); BV = basisValues(xV); rjW = rjW + (BV.weibull.osl <= 0.05); cvW = cvW + (BV.weibull.B < q10W);
end
eC = [rjN/nR - 0.05, rjW/nR - 0.05, cvN/nR - 0.95, cvW/nR - 0.95];
rows(end+1,:) = rec('BC7 2,000 simulated samples of 20: the OSL rejects a true normal and a true Weibull model about 5 % of the time, and the B-basis lies below the true 10 % point about 95 % of the time (max deviation)',0, ...
    max(abs(eC)),0.015,sprintf('rejections %.3f %.3f, coverage %.3f %.3f',rjN/nR,rjW/nR,cvN/nR,cvW/nR));
x30 = 50 + (1:30); B30 = basisValues(x30); xNeg = [xS(1:21) -1]; BNg = basisValues(xNeg); okC = 0;
for cC = {[1], [1 NaN 3]}, try, basisValues(cC{1}); catch ME, okC = okC + strcmp(ME.identifier,'basisValues:data'); end, end
rows(end+1,:) = rec('BC8 n = 30: nonparametric B = the lowest value (rank 1); a non-positive value leaves only normal and nonparametric; one value or a NaN is refused (1 = yes)',1, ...
    double(B30.nonpar.B == 51 && strcmp(B30.nonpar.method,'rank') && isnan(BNg.weibull.B) && isnan(BNg.lognormal.B) && isfinite(BNg.normal.B) && okC == 2),0,'');
ws = struct();
end
