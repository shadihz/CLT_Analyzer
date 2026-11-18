function [rows,ws] = v_DI(rows)
% DI. basisValues edges found by the X73 mutation lever (roadmap X73, docs/plans/X73.md): the code moved to study/private helpers
%   unchanged (pins replayed); these checks close the gaps the existing groups left. Fixed before the first run.
rng(73); c = 0;
B2 = basisValues([10; 11]); c = c + ~isfinite(B2.normal.B);
B0 = basisValues([0; 1; 2; 3; 4; 5]); c = c + ~isnan(B0.lognormal.B) + ~isnan(B0.weibull.B);
Bk = basisValues(5*ones(6,1)); c = c + ~isnan(Bk.weibull.B);
x = 100 + 5*randn(15,1); Bl = basisValues(x); lx = log(x); kB = (mean(x) - Bl.normal.B)/std(x); kA = (mean(x) - Bl.normal.A)/std(x);
eL = max(abs([Bl.lognormal.B/exp(mean(lx) - kB*std(lx)) Bl.lognormal.A/exp(mean(lx) - kA*std(lx))] - 1));
m28 = basisValues(100 + 5*randn(28,1)); m29 = basisValues(100 + 5*randn(29,1));
c = c + ~strcmp(m28.nonpar.method,'Hanson-Koopmans') + ~strcmp(m29.nonpar.method,'rank');
x298 = sort(100 + 5*randn(298,1)); a298 = basisValues(x298); a299 = basisValues(100 + 5*randn(299,1));
c = c + ~isnan(a299.nonpar.kA) + ~(isfinite(a298.nonpar.kA) && a298.nonpar.kA > 0);
eH = abs(a298.nonpar.A/(x298(end)*(x298(1)/x298(end))^a298.nonpar.kA) - 1);
rows(end+1,:) = rec('DI1 basisValues edges (added after the X73 mutation lever): two values give a finite normal B; a zero value or a constant sample give no Weibull (and no lognormal for the zero); lognormal B and A = exp(mean ln x - k sd ln x) with the normal k (1e-12); n 28 Hanson-Koopmans, n 29 rank; n 299 A by rank, n 298 Hanson-Koopmans A = x(n) (x(1)/x(n))^kA (1e-12) (count + relative errors; a NaN counts, restated after the mutation lever)',0, ...
    c + ~(eL <= 1e-12 && eH <= 1e-12),0,sprintf('lognormal %.2g, HK A %.2g',eL,eH));
ws = struct();
end
