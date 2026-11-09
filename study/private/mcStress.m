function S = mcStress(M,L,H,LD,X,rv,isStr,stiff,R0,prog,doUlt)
% Module: study (private)  |  used by: monteCarlo
% ply stresses and strains of every sample: superposed unit-load solutions when only strengths and loads are random (stresses are
% linear in the loads), else one lamination analysis per sample (progress(fraction) may stop it every 50 samples).
% S: sM, eM (mechanical), sH, eH (hygrothermal), MeS (environmental material table per sample), done (samples evaluated)
N = size(LD,1); nS = size(R0.sigMm,1);
S.sM = zeros(N*nS,3); S.eM = S.sM; S.done = N;
if ~stiff
    for k = find(any(LD ~= 0,1))
        e = zeros(6,1); e(k) = 1; Ru = cltAnalyze(M,L,e,0,H);
        S.sM = S.sM + kron(LD(:,k),Ru.sigMm); S.eM = S.eM + kron(LD(:,k),Ru.epsMm);
    end
    S.sH = repmat(R0.sigMh,N,1); S.eH = repmat(R0.epsMh,N,1); S.MeS = repmat({R0.Me},N,1);
    return
end
S.sH = S.sM; S.eH = S.sM; S.MeS = cell(N,1);
for i = 1:N
    [Mi,Li] = mcSampleModel(M,L,rv,X(i,:),isStr); Ri = cltAnalyze(Mi,Li,LD(i,:)',0,H); q = (i - 1)*nS + (1:nS);
    S.sM(q,:) = Ri.sigMm; S.eM(q,:) = Ri.epsMm; S.sH(q,:) = Ri.sigMh; S.eH(q,:) = Ri.epsMh; S.MeS{i} = Ri.Me;
    if ~isempty(prog) && mod(i,50) == 0 && prog(i/N/(1 + doUlt)), S.done = i; break; end
end
end
