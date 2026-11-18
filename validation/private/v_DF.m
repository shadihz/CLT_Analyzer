function [rows,ws] = v_DF(rows)
% DF. basis values from structured data (roadmap X26, docs/plans/X26.md): CMH-17-1H Vol. 1 8.4.8.1.1 CMH17-STAT Example 1 and 8.4.8.2
%   STAT17 Examples 1-2 (benchmarks/cmh17pool.source.txt, cmh17_example1.csv: values printed to 0.1). Tolerances fixed before the first run.
T = readtable(fullfile(fileparts(fileparts(mfilename('fullpath'))),'benchmarks','cmh17_example1.csv'),'TextType','char');
R = basisPooled(T.env,T.batch,T.value,struct());
ev = {'CTD','RTD','ETD','ETW','ETW2'}; [~,j] = ismember(ev,R.envs);
% Table 8.4.8.1.1(a): per batch [mean sd n MNR critical]
tb = [118.261 4.390 6 1.281 1.887; 124.179 7.996 6 1.380 1.887; 116.345 3.548 7 1.583 2.02; 97.973 7.795 7 1.670 2.02; 100.024 7.007 7 1.616 2.02; ...
      99.445 5.425 7 1.818 2.02; 91.134 6.566 7 1.610 2.02; 90.207 6.692 6 1.566 1.887; 92.554 3.815 7 1.512 2.02; 93.577 17.940 7 1.815 2.02; ...
      93.662 24.568 8 2.008 2.127; 104.006 11.218 7 2.119 2.02; 101.517 6.571 7 1.859 2.02; 110.419 6.361 7 1.671 2.02; 97.083 5.271 6 1.848 1.887];
G = vertcat(R.E(j).batches); out = [R.E(j).batchOutlier]';
d1 = nnz(abs(G(:,1)./tb(:,1) - 1) > 0.002) + nnz(abs(G(:,2)./tb(:,2) - 1) > 0.02) + nnz(G(:,3) ~= tb(:,3)) + nnz(abs(G(:,4)./tb(:,4) - 1) > 0.02) ...
    + nnz(abs(G(:,5) - tb(:,5)) > 0.0015) + ~isequal(find(out),12);
rows(end+1,:) = rec('DF1 CMH-17 Table 8.4.8.1.1(a): per batch mean (0.2 %), standard deviation and MNR (2 %), count, MNR critical value (3 digits) for the 15 batches, and the one outlier ETW batch 3 (differences)',0,d1,0,'data printed to 0.1');
a = [R.E(j).adk]; pass = [a.pass];
xS = [106.358 105.899 88.464 103.902 80.206 109.200 61.014 99.321 115.862 82.613 85.369 115.802 44.322 117.328 88.678 ...
      107.677 108.960 116.123 80.233 106.146 104.668 104.235];          % ETW to 3 decimals (STAT17 Example 1, as row BC1)
Rw = basisPooled(repmat({'ETW'},22,1),[ones(7,1); 2*ones(8,1); 3*ones(7,1)],xS,struct()); e2 = max(abs([Rw.E.adk.stat a(5).stat]./[0.793 3.02] - 1));
rows(end+1,:) = rec('DF2 k-sample Anderson-Darling per environment: ETW 0.793 (from its 3-decimal values, STAT17 Example 1; restated: first from the values printed to 0.1, 0.756, the rounding makes ties) and ETW2 3.02 within 2 %, and the decisions of the text (only ETW2 fails at alpha 0.025) (relative error; 1 if a decision differs)',0, ...
    e2 + ~isequal(pass,[true true true true false]),0.02,sprintf('ADK %s',mat2str([a.stat],4)));
c4 = vertcat(a([4 5]).crit); e8 = max(abs(c4 - [2.65 2.25 1.94; 2.63 2.23 1.93]),[],'all'); ok1 = 0;
try, basisPooled({'A';'A';'A'},[1;1;1],[1;2;3],struct()); catch ME, ok1 = strcmp(ME.identifier,'basisPooled:batches'); end
rows(end+1,:) = rec('DF8 ADK critical values at alpha 0.01, 0.025, 0.05 against STAT17 (ETW: k 3, n 22: 2.65 2.25 1.94; ETW2: n 20: 2.63 2.23 1.93) within 0.005, and data with one batch refused (largest difference; 1 if not refused)',0, ...
    e8 + ~ok1,0.005,mat2str(c4,4));
L = R.levene; e3 = abs(L.first.F/6.331 - 1);
rows(end+1,:) = rec('DF3 Levene (about the median, normalised data): CTD RTD ETD ETW F 6.331 within 2 %, and ETW the environment removed (restated on the user''s choice: the modified-CV F, printed 4.399 and 0.276, does not reproduce with the NCAMP 2.1.4.1 transformation and is reported only) (relative error; 1 if ETW is not the one removed)',0, ...
    e3 + ~isequal(R.pooled.envs(:)',{'CTD','RTD','ETD'}),0.02,sprintf('F %.3f, %.3f, %.3f',L.first.F,L.first.Fmod,L.final.Fmod));
P = R.pooled; m3 = [R.E(j(1:3)).mean];
rows(end+1,:) = rec('DF4 pooled coefficient of variation of CTD RTD ETD 6.02 % (0.5 %); the pooled-CV values are the means times one factor when the factors are equal (property, 1e-12) (relative error)',0, ...
    abs(P.cv/6.02 - 1) + (max(abs(P.Bcv./m3 - mean(P.Bcv./m3))) > 1e-12)*any(diff([R.E(j(1:3)).n]) == 0),0.005,sprintf('pooled CV %.3f %%',P.cv));
e5 = max(abs([P.Bsd./[108.69 88.51 80.67] P.Asd./[101.52 81.32 73.49]] - 1));
rows(end+1,:) = rec('DF5 pooled B- and A-basis of CTD RTD ETD (Figure 8.4.8.1.1(p), pooled standard deviation, original data) within 0.5 % (largest relative error)',0,e5,0.005, ...
    sprintf('B %s, A %s',mat2str(P.Bsd,5),mat2str(P.Asd,5)));
e6 = max(abs([P.modcv/7.00 P.Bmod./[106.82 86.66 78.81] P.Amod./[98.39 78.21 70.37]] - 1));
rows(end+1,:) = rec('DF6 modified CV 7.00 % and the modified-CV pooled B- and A-basis of CTD RTD ETD within 0.5 % (largest relative error)',0,e6,0.005, ...
    sprintf('CV* %.2f %%, B %s, A %s',P.modcv,mat2str(P.Bmod,5),mat2str(P.Amod,5)));
e = T.value(strcmp(T.env,'ETW2')); b = T.batch(strcmp(T.env,'ETW2')); V = basisAnova(e,b);
e7 = max([abs([V.msb V.mse]./[304 37.7] - 1)/0.01 abs([V.TB V.TA V.B V.A]./[4.55 7.79 63.2 34.6] - 1)/0.005]);
rows(end+1,:) = rec('DF7 STAT17 Example 2 (ETW2, ANOVA): MSB 304, MSE 37.7 within 1 %; TB 4.55, TA 7.79, B 63.2, A 34.6 within 0.5 % (largest error / allowance)',0,e7,1, ...
    sprintf('MSB %.4g MSE %.4g TB %.4g TA %.4g B %.4g A %.4g',V.msb,V.mse,V.TB,V.TA,V.B,V.A));
dec = {R.E(j).decision}; sB = [R.E(j(1:3)).single]; e9 = max(abs([sB.B]./[107.25 86.72 80.64] - 1));
ok9 = startsWith(dec{1},'pooled') && startsWith(dec{3},'pooled') && contains(dec{4},'variance') && contains(dec{5},'Anderson-Darling') && contains(dec{5},'ANOVA');
rows(end+1,:) = rec('DF9 decisions of Example 1 (in place of Example 2, whose data are not transcribed): CTD RTD ETD pooled, ETW single point for its variance, ETW2 single point (ANOVA) for its ADK; the single-point B-basis of CTD RTD ETD 107.25 86.72 80.64 within 0.5 % (relative error; 1 if a decision differs)',0, ...
    e9 + ~ok9,0.005,strjoin(dec,' | '));
ws = struct();
end
