function [rows,ws] = v_DA(rows)
% DA. Puck as ply criterion 7 and in-situ strengths in every first-ply criterion (roadmap X56 with the in-situ half of X57,
% docs/plans/X56.md). Tolerances fixed before the first run.
m = matNames(); lib = materialLibrary(''); sch = materialSchema(); col = @(p) sch(strcmp({sch.prop},p)).lib; row = @(n) strcmp(lib(:,2),n);
TS = readtable(fullfile(fileparts(fileparts(mfilename('fullpath'))),'benchmarks','soden1998_shear.csv'),'TextType','char'); s = strcmp(TS.set,'AS4'); G = 1e3*lib{row(m.AS4),5};
bS = sum(TS.tau(s).^3.*(TS.gamma_pct(s)/100 - TS.tau(s)/G))/sum(TS.tau(s).^6);         % cubic least squares as the AK rows (Camanho Table 3 method)
bB = 1.53e-14/6.894757293168361e-3^3;                                                    % Hahn and Tsai 1973 eq. 33, boron / Narmco 5505, psi^-3 -> MPa^-3
bL = cell2mat(lib(:,col('beta12')))*1e-8; iL = cell2mat(lib(:,col('insitu')));
ud = ismember(lib(:,1),{'Carbon/epoxy UD','Carbon high-temp / thermoplastic','Glass','Aramid','Boron','Natural fibre'}) & ~contains(lib(:,2),{'fabric','roving','CSM'});
okU = all(bL(ud) > 0 | contains(lib(ud,24),'beta unsourced'));
e1 = max(abs([bL(row(m.AS4))/bS bL(row(m.B))/bB] - 1));
okI = isequal(sort(lib(iL == 1,2)),sort({m.AS4; m.AS4W; m.IM7; m.PEEK})) && contains(lib{row(m.IM7),24},'GIc/GIIc from the same source');
rows(end+1,:) = rec('DA1 library shear nonlinearity beta: AS4/3501-6 = the cubic fit to Soden 1998 (as the AK rows), boron = Hahn and Tsai 1973 (1e-12); every unidirectional row has a sourced beta or says "beta unsourced"; in-situ flag only on the rows with a sourced toughness (AS4/3501-6, IM7/8552, AS4/APC-2: Reeder 1992 arrived after the plan) (largest relative error; 1 if a check fails)',0, ...
    e1 + ~(okU && okI),1e-12,sprintf('AS4 %.6g, boron %.6g 1/MPa^3; %d unidirectional rows, %d with beta; in-situ: %s',bS,bB,nnz(ud),nnz(bL(ud) > 0),strjoin(lib(iL == 1,2)',', ')));
H = struct('on',false,'T',23,'Tsf',23,'Mc',0,'Tref',23,'degrade',false); Hi = H; Hi.insitu = true;
M = libraryMaterial({m.AS4,m.T300}); L = makeLaminate(M,[1 1 2 1 1],[0 90 45 90 0],0.125); ld = [100;0;0;0;0;0];
R = cltAnalyze(M,L,ld,0,Hi); O = inSituStrength(M,L,M.beta12); a4 = L.mat == 1; pr = R.mrow(2:2:end);
e2 = max(abs([R.Me.Yt(pr(a4)) R.Me.S(pr(a4))]./[O.Yt(a4) O.S(a4)] - 1),[],'all');
okT = R.Me.Yt(pr(3)) == M.Yt(2) && R.Me.S(pr(3)) == M.S(2) && contains(R.insitu.why{3},'toughness');
rows(end+1,:) = rec('DA2 in-situ strengths through the library (H.insitu): the AS4/3501-6 plies of [0/90/45/90/0] (45 = T300/5208) get the Yt and S of inSituStrength with the library beta (1e-12); the T300 ply (no sourced toughness) keeps its unidirectional values and the result says why (largest relative error; 1 if a check fails)',0, ...
    e2 + ~okT,1e-12,sprintf('90 plies Yt %.1f, S %.1f MPa (unidirectional %g, %g); T300: %s',R.Me.Yt(pr(2)),R.Me.S(pr(2)),M.Yt(1),M.S(1),R.insitu.why{3}));
M1 = libraryMaterial({m.AS4}); L3 = makeLaminate(M1,1,[0 90 0],0.125); F = defaultFail(1); g = zeros(1,5); cr = [1 3 4 5 7];
for k = 1:5
    F.crit = cr(k); Ru = cltAnalyze(M1,L3,ld,0,H); Ri = cltAnalyze(M1,L3,ld,0,Hi);
    [~,su] = failCalc(Ru.sigMm,Ru.sigMh,Ru.epsMm,Ru.epsMh,Ru.mrow,Ru.Me,F,cr(k)); [~,si] = failCalc(Ri.sigMm,Ri.sigMh,Ri.epsMm,Ri.epsMh,Ri.mrow,Ri.Me,F,cr(k));
    g(k) = min(si)/min(su);
end
yr = Ri.Me.Yt(Ri.mrow(4))/M1.Yt;
rows(end+1,:) = rec('DA4 H.insitu reaches every criterion: [0/90/0] AS4/3501-6 in Nx, the thin embedded 90 ply cracks first: the maximum-stress strength ratio grows by in-situ Yt / Yt (1e-9); Tsai-Hill, Tsai-Wu, Hashin and Puck grow too (reported) (relative error; 1 if one does not grow)',0, ...
    abs(g(1)/yr - 1) + any(g(2:end) <= 1),1e-9,sprintf('Yt ratio %.4f; SR ratios crit 1 3 4 5 7: %s',yr,mat2str(round(g,4))));
% Puck criterion 7 against puckIFF and the fibre effort (no hygrothermal stress), then with a fixed hygrothermal stress
rng(7); Ma = libraryMaterial({m.AS4}); sM = [Ma.Xt*(2*rand(40,1) - 1) 150*(2*rand(40,1) - 1) 90*(2*rand(40,1) - 1)]; z3 = zeros(40,3); F7 = defaultFail(7);
[FI,SR,md] = failCalc(sM,z3,z3,z3,ones(40,1),Ma,F7,7);
eff = @(s) max((s(:,1) >= 0).*s(:,1)/Ma.Xt - (s(:,1) < 0).*s(:,1)/Ma.Xc,puckIFF(s(:,2),s(:,3),Ma.Yt,Ma.Yc,Ma.S,[Ma.pp Ma.pm]));
[fI,mI] = puckIFF(sM(:,2),sM(:,3),Ma.Yt,Ma.Yc,Ma.S,[Ma.pp Ma.pm]); ff = abs(sM(:,1))./(Ma.Xt*(sM(:,1) >= 0) + Ma.Xc*(sM(:,1) < 0));
lt = 'ABC'; want = cell(40,1); for q = 1:40, if ff(q) >= fI(q), want{q} = 'Fibre'; else, want{q} = ['mode ' lt(mI(q))]; end, end
e5 = max(abs(FI./eff(sM) - 1)) + max(abs(SR.*FI - 1)) + ~all(cellfun(@(a,b) contains(a,b),md,want));
rows(end+1,:) = rec('DA5 Puck (criterion 7) in failCalc: 40 random plane stress states of an AS4/3501-6 ply: index = max(fibre effort, puckIFF) (1e-12), strength ratio = 1 / index, the mode names the governing part (largest relative error; 1 if a mode differs)',0, ...
    e5,1e-12,sprintf('largest index %.3f; %d inter-fibre governed',max(FI),nnz(ff < fI)));
sH = repmat([10 25 0],40,1); [FIh,SRh] = failCalc(sM,sH,z3,z3,ones(40,1),Ma,F7,7); [~,S0] = failCalc(sM(1,:),[0 1.2*Ma.Yt 0],z3(1,:),z3(1,:),1,Ma,F7,7);
e6 = max(abs(eff(sH + SRh.*sM) - 1)) + max(abs(FIh - eff(sH + sM))) + (S0 ~= 0);   % index at the total stress too (mutation, X56)
rows(end+1,:) = rec('DA6 Puck with a fixed hygrothermal stress (10, 25, 0 MPa): the effort at sH + SR sM equals 1 (1e-9); SR = 0 when the hygrothermal stress alone breaks the ply (largest error; 1 if SR is not 0)',0, ...
    e6,1e-9,sprintf('SR %.3f-%.3f',min(SRh),max(SRh)));
% DA7 left out (X56): Puck and Schuermann 2002 Fig. 10 (E-glass/LY556, Yt 35, Yc 114, S 72, p 0.30 / 0.25, the thin Theory line through
% the provided strengths, digitised at 250 dpi): tau at s2 = 10 -10 -30 -40 -60 -70 MPa read 67.43 73.84 77.84 79.32 79.79 77.65, ours
% 66.73 74.46 79.15 81.39 84.07 81.97 (up to 5.6 % against 2 %). The drawn curve fits p(-) = p(+) = 0.20 away from its peak, not the
% stated 0.25 / 0.30: it cannot test the implementation (benchmarks/puck.source.txt).
% DA7r regression against an independent implementation of the same equations (the data audit of 2026-11-16: a separate Python code of
% Puck-Schuermann 2002 Table 1, modes A, B, C, p_TT = p(-) R_A / S): tau on the fracture curve at the DA7 stresses, values to 0.01 MPa.
% Added after the code agreed (no RED possible): it guards the curve against later changes of puckIFF.
s2 = [10 -10 -30 -40 -60 -70]; tR = [66.73 74.46 79.15 81.39 84.07 81.97]; tQ = arrayfun(@(s) fzero(@(x) puckIFF(s,x,35,114,72,[0.30 0.25]) - 1,[1 150]),s2);
rows(end+1,:) = rec('DA7r Puck inter-fibre curve of E-glass/LY556 (S 72, Yt 35, Yc 114, p 0.30 / 0.25) at s2 = 10 ... -70 MPa (modes A, B, C) equals an independent implementation of Puck-Schuermann 2002 Table 1 (values to 0.01 MPa; largest relative difference)',0, ...
    max(abs(tQ./tR - 1)),1e-4,sprintf('ours %s, independent %s MPa',mat2str(round(tQ,3)),mat2str(tR)));
% plate under pressure, criterion 7 with in-situ strengths: at the most stressed element the ply indices equal failAll of the laminate
% under that element's resultants (the plate takes the per-ply rows of R.mrow; first written with plateRecover's NM, which is the
% hygrothermal resultant, not a load)
Rp = cltAnalyze(M1,L3,zeros(6,1),0,Hi); P = ssPlateInput(Rp,L3,100,100,8,8); P.press = [0.05 0 0 100 100]; Res = plateSolve(P);
Rec = plateRecover(Res,Rp,L3,F7,zeros(6,1)); [~,ie] = max(abs(Rec.Mx)); ldE = [Rec.Nx(ie) Rec.Ny(ie) Rec.Nxy(ie) Rec.Mx(ie) Rec.My(ie) Rec.Mxy(ie)]';
Fa = failAll(cltAnalyze(M1,L3,ldE,0,Hi),F7); e8 = max(abs(Rec.FIply(ie,:)./Fa.plyFI(:,7)' - 1));
rows(end+1,:) = rec('DA8 plate under pressure, [0/90/0] AS4/3501-6, criterion 7 with in-situ strengths: at the element with the largest Mx the ply indices equal failAll of the laminate under that element''s resultants (largest relative error)',0, ...
    e8,1e-9,sprintf('ply indices %s (Puck, in-situ)',mat2str(round(Fa.plyFI(:,7)',4))));
Mal = libraryMaterial({m.Al2024,m.CFab}); Mal.GIc(1) = 0; Mal.GIIc(1) = 0; La = makeLaminate(Mal,[1 2 1],[0 0 0],0.5); Ra = cltAnalyze(Mal,La,ld,0,Hi);   % GIc, GIIc = 0 must not stop H.insitu
[F7a,~,mda] = failCalc(Ra.sigMm,Ra.sigMh,Ra.epsMm,Ra.epsMh,Ra.mrow,Ra.Me,F7,7); [F1a] = failCalc(Ra.sigMm,Ra.sigMh,Ra.epsMm,Ra.epsMh,Ra.mrow,Ra.Me,F7,1);
ok9 = max(abs(F7a - F1a)) < 1e-12 && all(contains(mda,'no Puck parameters')) && Ra.Me.Yt(Ra.mrow(4)) == Mal.Yt(2) && contains(Ra.insitu.why{2},'unidirectional');
rows(end+1,:) = rec('DA9 plies without Puck parameters (aluminium, carbon fabric) under criterion 7 get the maximum-stress index and the mode says so; the fabric ply keeps its strengths with H.insitu and the result says why (1 if a check fails)',0, ...
    ~ok9,0,sprintf('aluminium mode: %s; fabric: %s',mda{1},Ra.insitu.why{2}));
ws = struct();
end
