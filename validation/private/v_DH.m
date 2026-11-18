function [rows,ws] = v_DH(rows)
% DH. checks that kill the X26 mutation survivors (roadmap X72, docs/plans/X72.md): pooled k-factors against NCAMP eqns 8-13 and the
%   exact noncentral-t factor, the Levene critical value, the modified-CV transformation (NCAMP 2.1.4.1), pooled-CV basis values,
%   edges, Levene down to one environment, MNR order, Scholz and Stephens 1987 Section 7. Tolerances fixed before the first run.
cfg = {[4 4],[5 20],[10 10 10],[30 30 30 30],[6 150 150]}; e1 = 0; e2 = [0 0]; fs = [];
qN = @(f) 1 - 2.323/sqrt(f) + 1.064/f + 0.9157/f^1.5 - 0.6530/f^2;                         % NCAMP eqns 8-13, written out
kN = @(nj,f,z,b,c) z/sqrt(qN(f)) + sqrt(1./(c*nj) + (b/(2*c))^2) - b/(2*c);
bB = @(f) 1.1372/sqrt(f) - 0.49162/f + 0.18612/f^1.5; cB = @(f) 0.36961 + 0.0040342/sqrt(f) - 0.71750/f + 0.19693/f^1.5;
bA = @(f) 2.0643/sqrt(f) - 0.95145/f + 0.51251/f^1.5; cA = @(f) 0.36961 + 0.0026958/sqrt(f) - 0.65201/f + 0.011320/f^1.5;
for c = 1:numel(cfg)
    [env,bt,x] = dhSet(cfg{c},100*(1:numel(cfg{c})),0.05); R = basisPooled(env,bt,x,struct()); P = R.pooled; f = sum(cfg{c}) - numel(cfg{c});
    if numel(P.envs) ~= numel(cfg{c}), e1 = e1 + 1; continue; end
    for j = 1:numel(cfg{c})
        nj = cfg{c}(j); e1 = max(e1,max(abs([P.kB(j)/kN(nj,f,1.2816,bB(f),cB(f)) P.kA(j)/kN(nj,f,2.3263,bA(f),cA(f))] - 1)));
        e2 = max(e2,abs([P.kB(j)/kFactor(nj,0.10,0.95,f) P.kA(j)/kFactor(nj,0.01,0.95,f)] - 1));
    end
    fs(end+1) = f; %#ok<AGROW>
end
rows(end+1,:) = rec('DH1 pooled k-factors of five synthetic pooled sets (nj 4 to 150, f 6 to 303; restated: first nj 3, which cannot pool: the ADK variance divides by n - 3) = NCAMP NCP-RP-2009-028 eqns 8-13 written out (largest relative difference; 1 if a set does not pool)',0, ...
    e1,1e-12,sprintf('f = %s',mat2str(fs)));
rows(end+1,:) = rec('DH2 the same factors against the exact noncentral-t factor kFactor(nj, p, 0.95, f): within the accuracy CMH-17-1H 8.3.5.5.1.1 states, 1.2 % (B) and 0.9 % (A) (largest error / allowance)',0, ...
    max(e2./[0.012 0.009]),1,sprintf('B %.3f %%, A %.3f %%',100*e2));
T = readtable(fullfile(fileparts(fileparts(mfilename('fullpath'))),'benchmarks','cmh17_example1.csv'),'TextType','char'); R = basisPooled(T.env,T.batch,T.value,struct());
Fd = @(F,d1,d2) betainc(d1*F/(d1*F + d2),d1/2,d2/2); L = R.levene; e3 = 0;
for s = [L.first L.final]
    k = numel(s.envs); N = sum([R.E(s.envs).n]); e3 = max(e3,abs(Fd(s.Fcrit,k - 1,N - k) - 0.95));
end
rows(end+1,:) = rec('DH3 Levene critical values of the first and final steps of Example 1 satisfy the F distribution function at 0.95 (betainc, an independent route from betaincinv); Natrella Table A-5 F(3, 60) = 2.76 at the same function (difference + |F(2.76) - 0.95| > 0.001)',0, ...
    e3 + (abs(Fd(2.76,3,60) - 0.95) > 0.001),1e-10,sprintf('Fcrit %.4f, %.4f',L.first.Fcrit,L.final.Fcrit));
e4 = 0; mcv = @(v) max(v/2 + 4,6).*(v < 8) + v.*(v >= 8);                                    % modified CV written out (CMH-17 8.4.4)
for j = 1:numel(R.E)
    E = R.E(j); [~,~,gi] = unique(E.b); xb = accumarray(gi,E.x)./accumarray(gi,1); yb = accumarray(gi,E.xmod)./accumarray(gi,1);
    sb = sqrt(accumarray(gi,(E.x - xb(gi)).^2)./(accumarray(gi,1) - 1)); cvb = 100*sb./xb;
    rt = (E.xmod - xb(gi))./((E.x - xb(gi)).*mcv(cvb(gi))./cvb(gi));
    e4 = max([e4; abs(yb./xb - 1); abs(std(E.xmod)/(mcv(E.cv)*E.mean/100) - 1); abs(rt/rt(1) - 1); double(rt(1) <= 0)]);   % C, C_i > 0 (square-root ratios): a mirrored batch fails (mutation lever)
end
rows(end+1,:) = rec('DH4 modified-CV data (NCAMP 2.1.4.1 eqns 17-22) of every environment of Example 1: batch means kept, SD = modified CV x mean, within-batch deviations = one C x the per-batch C_i = S_i* / S_i x the original ones, C and C_i positive (restated after the mutation lever: the sign was not checked) (largest relative difference; 1 for a negative ratio)',0, ...
    e4,1e-12,'');
P = R.pooled; m = [R.E(1:3).mean]; cvp = P.cv/100; Rs = basisPooled(T.env,T.batch,T.value,struct('method','sd'));
e5 = max(abs([P.Bcv./(m.*(1 - P.kB*cvp)) P.Acv./(m.*(1 - P.kA*cvp))] - 1)) + ~isequal(P.B,P.Bcv) + ~isequal(Rs.pooled.B,Rs.pooled.Bsd) + ~isequal(Rs.pooled.A,Rs.pooled.Asd);
rows(end+1,:) = rec('DH5 pooled-CV basis values of Example 1: Bcv = m (1 - kB cvp), Acv = m (1 - kA cvp) (1e-12); opt.method ''sd'' gives the pooled-SD values, the default the pooled-CV ones (relative error + count)',0,e5,1e-12,'');
[env,bt,x] = dhSet([10 10],[100 200],0.05); R2 = basisPooled(env,bt,x,struct()); x2 = [100 + (1:6)'; 120 + (1:6)']; R3 = basisPooled(repmat({'X'},12,1),[ones(6,1); 2*ones(6,1)],x2,struct());
Rr = basisPooled(T.env',T.batch',T.value',struct()); Rq = basisPooled(string(T.env),T.batch,T.value,struct());
c7 = ~all(isfinite([R2.pooled.Bsd R2.pooled.Asd])) + isempty(R3.E.anova) + ~isfinite(R3.E.adk.stat) + ~isequaln(Rr,R) + ~isequaln(Rq,R) ...
    + ~isErr(@() basisPooled(T.env(1:end-1),T.batch,T.value,struct()),'basisPooled:data') + ~isErr(@() basisPooled(T.env,T.batch,[T.value(1:end-1); NaN],struct()),'basisPooled:data');
rows(end+1,:) = rec('DH7 edges: two environments pool to finite values, an environment of two different batches runs the ADK test and the ANOVA, row vectors and a string array give the same result as columns; refused: lengths that differ, a NaN value (count of failures)',0,c7,0,'');
[env,bt,x] = dhSet([12 12],[100 100],[0.02 0.15]); R8 = basisPooled(env,bt,x,struct());
c8 = ~isempty(R8.pooled.envs) + ~all(startsWith({R8.E.decision},'single'));
rows(end+1,:) = rec('DH8 two environments, CV 2 % and 15 %: Levene fails, one is removed, fewer than two remain: nothing pooled, both single point (count of failures)',0,c8,0,strjoin({R8.E.decision},' | '));
x9 = 10 + 0.1*(1:15)'; x9(3) = 25; x9(15) = 30; B9 = basisValues(x9);
rows(end+1,:) = rec('DH9 MNR: two outliers (25 at 3, 30 at 15; 30 removed first) are flagged in index order (1 if not [3 15])',0,~isequal(B9.outliers(:)',[3 15]),0,mat2str(B9.outliers(:)'));
xS = [38.7 41.5 43.8 44.5 45.5 46.0 47.7 58.0 39.2 39.3 39.7 41.4 41.8 42.9 43.3 45.8 34.0 35.0 39.0 40.0 43.0 43.0 44.0 45.0 34.0 34.8 34.8 35.4 37.2 37.8 41.2 42.8]';
RS = basisPooled(repmat({'P'},32,1),kron((1:4)',ones(8,1)),xS,struct()); a = RS.E.adk; sg = 3*(a.crit(2) - 1)/(1.960 + 1.149/sqrt(3) - 0.391/3);
rows(end+1,:) = rec('DH6 Scholz and Stephens 1987 Section 7 (paper smoothness, 4 laboratories x 8, Table 4): tie-adjusted A2akN = 3 ADK = 8.3926 and sigma_N = 1.2038 within 5e-5 relative (largest relative error)',0, ...
    max(abs([3*a.stat/8.3926 sg/1.2038] - 1)),5e-5,sprintf('A2akN %.4f, sigma %.4f',3*a.stat,sg));
ws = struct();
end
