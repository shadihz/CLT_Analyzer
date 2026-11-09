function lfo = loFpf(ev,th,tt)
% Module: study (private)  |  used by: layupOptimise, loCountBounds, loEvaluate, loThickness
% first-ply load factor (criterion F.crit, divided by opt.sf) of the full laminate th with ply thickness tt, min over the load sets
Lf = makeLaminate(ev.M,ev.mat*ones(1,numel(th)),th,tt); lfo = Inf;
for s2 = 1:size(ev.loads,2)
    Rf = cltAnalyze(ev.M,Lf,ev.loads(:,s2),0,ev.H); [~,SRf] = failCalc(Rf.sigMm,Rf.sigMh,Rf.epsMm,Rf.epsMh,Rf.mrow,Rf.Me,ev.F,ev.F.crit); lfo = min(lfo,min(SRf)/ev.opt.sf);
end
end
