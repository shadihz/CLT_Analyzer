function row = studyCase(M,L,loads,H,F,opt)
% Module: study (private)  |  used by: paramStudy, sensitivity
% one analysis: [Ex Ey Gxy nuxy fpf ult firstPly]; fpf, ult = load factors of the progressive damage (NaN if it cannot run, e.g. no load)
R = cltAnalyze(M,L,loads,0,H); fpf = NaN; ult = NaN; ply = NaN;
try
    P = progressiveFailure(M,L,loads,H,F,F.crit,opt); fpf = P.fpf; ult = P.ult; if ~isempty(P.events), ply = P.events(1,2); end
catch
end
row = [R.Ex R.Ey R.Gxy R.nuxy fpf ult ply];
end
