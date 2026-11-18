function [rows,ws] = v_DV(rows)
% DV. data integrity of the transcribed benchmark files: row count and sum of the absolute values of every set against the printed tables
%   (independent audit 2026-11-16: every file compared with its source; wwfe2002_lamina.csv set T had 32 of the 34 printed rows, 18 of them with shifted shear values)
%   Soden, Hinton, Kaddour, Compos. Sci. Technol. 62 (2002) Tables 1-3 (lamina), 4, 5, 6b, 6c, 9 (laminates); 58 (1998) Tables 4-7 (shear curves); Steeves and Fleck 2004 Table 2;
%   Nuismer and Whitney 1975 Tables 1 and 3; Fagerberg 2004 Table 1 and Appendix C2; benchmarks.csv: Pagano 1970, Zenkour 2007, Natarajan et al. 2013 (reference column)
ws = struct(); dB = fullfile(fileparts(fileparts(mfilename('fullpath'))),'benchmarks');
TL = readtable(fullfile(dB,'wwfe2002_lamina.csv'),'TextType','char','Delimiter',',','ReadVariableNames',true);
setsL = {'E1','T','E2'}; nL = [16 34 21]; sL = [1857.7 26671.5 20055];
for k = 1:3
    id = strcmp(TL.set,setsL{k});
    rows(end+1,:) = rec(sprintf('DV1 wwfe2002_lamina.csv set %s: number of rows (Soden et al. 2002 Tables 1-3 as printed)',setsL{k}),nL(k),nnz(id),0,'transcription check'); %#ok<AGROW>
    rows(end+1,:) = rec(sprintf('DV2 wwfe2002_lamina.csv set %s: sum of the absolute values [MPa]',setsL{k}),sL(k),sum(abs([TL.s1(id); TL.s2(id); TL.t12(id)])),1e-9,'transcription check'); %#ok<AGROW>
end
TK = readtable(fullfile(dB,'wwfe2002_laminates.csv'),'TextType','char','Delimiter',',','ReadVariableNames',true);
setsK = {'L30','L30s','A55','A55c','QI'}; nK = [45 36 30 26 38]; sK = [24065.6 16350.6 23000.8 20069 29123.8];
for k = 1:5
    id = strcmp(TK.set,setsK{k});
    rows(end+1,:) = rec(sprintf('DV3 wwfe2002_laminates.csv set %s: number of rows (Soden et al. 2002 Tables 4, 5, 6b, 6c, 9 without the documented exclusions)',setsK{k}),nK(k),nnz(id),0,'transcription check'); %#ok<AGROW>
    rows(end+1,:) = rec(sprintf('DV4 wwfe2002_laminates.csv set %s: sum of the absolute values [MPa]',setsK{k}),sK(k),sum(abs([TK.sx(id); TK.sy(id); TK.sxy(id)])),1e-9,'transcription check'); %#ok<AGROW>
end
TH = readtable(fullfile(dB,'soden1998_shear.csv'),'TextType','char','Delimiter',',','ReadVariableNames',true);
setsH = {'AS4','T300','MY750','LY556'}; nH = [25 19 38 35]; sH = [889.689 920.422 2121.416 1891.565];
for k = 1:4
    id = strcmp(TH.set,setsH{k});
    rows(end+1,:) = rec(sprintf('DV5 soden1998_shear.csv set %s: number of points (Soden et al. 1998 Tables 4-7 as printed)',setsH{k}),nH(k),nnz(id),0,'transcription check'); %#ok<AGROW>
    rows(end+1,:) = rec(sprintf('DV6 soden1998_shear.csv set %s: sum of strain [%%] and stress [MPa] values',setsH{k}),sH(k),sum(abs([TH.gamma_pct(id); TH.tau(id)])),1e-9,'transcription check'); %#ok<AGROW>
end
TS = readtable(fullfile(dB,'steeves2004.csv'),'TextType','char','Delimiter',',','ReadVariableNames',true);
rows(end+1,:) = rec('DV7 steeves2004.csv: number of beams (Steeves and Fleck 2004 Table 2 lists 29)',29,height(TS),0,'transcription check');
rows(end+1,:) = rec('DV7b steeves2004.csv: sum of the numeric columns',55425.05,sum(abs([TS.c; TS.tf; TS.L; TS.observed_N; TS.analytic_over_observed])),1e-9,'transcription check');
TN = readtable(fullfile(dB,'nuismer1975.csv'),'TextType','char','Delimiter',',','ReadVariableNames',true);
rows(end+1,:) = rec('DV8 nuismer1975.csv: number of specimens (Nuismer and Whitney 1975 Table 1, circular holes)',16,height(TN),0,'transcription check');
rows(end+1,:) = rec('DV8b nuismer1975.csv: sum of W, d, notched and unnotched strengths',1740.099,sum(abs([TN.W_in; TN.d_in; TN.s_infinite_ksi; TN.s0_ksi])),1e-9,'transcription check');
TF = readtable(fullfile(dB,'fagerberg2004.csv'),'TextType','char','Delimiter',',','ReadVariableNames',true);
rows(end+1,:) = rec('DV9 fagerberg2004.csv: number of core qualities (Fagerberg 2004 Table 1)',7,height(TF),0,'transcription check');
rows(end+1,:) = rec('DV9b fagerberg2004.csv: sum of core moduli and the four critical loads',10554,sum(abs([TF.Ec_MPa; TF.Gc_MPa; TF.lay090_test1; TF.lay090_test2; TF.lay900_test1; TF.lay900_test2])),1e-9,'transcription check');
TB = readtable(fullfile(dB,'benchmarks.csv'),'TextType','char','Delimiter',',','ReadVariableNames',true);
rows(end+1,:) = rec('DV10 benchmarks.csv: number of rows (Pagano 1970 Tables 1-3, Natarajan et al. 2013 Tables 2 and 6, Zenkour 2007 Tables 2-5)',39,height(TB),0,'transcription check');
rows(end+1,:) = rec('DV10b benchmarks.csv: sum of the reference column',92.29801,sum(abs(TB.reference)),1e-9,'transcription check');
end
