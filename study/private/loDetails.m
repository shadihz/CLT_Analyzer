function Ou = loDetails(Ou,fulls,ev)
% Module: study (private)  |  used by: layupOptimise, loEvaluate
% per design: all five criteria (factor, critical ply from the bottom, mode) and the required ply thickness (loThickness)
nd2 = numel(fulls); Ou.fpfAll = Inf(nd2,5); Ou.critPly = NaN(nd2,5); Ou.modes = repmat({''},nd2,5); Ou.treq = NaN(nd2,1);
for q = 1:nd2
    th = fulls{q}; Lq = makeLaminate(ev.M,ev.mat*ones(1,numel(th)),th,ev.t);
    for s2 = 1:size(ev.loads,2)
        Rq = cltAnalyze(ev.M,Lq,ev.loads(:,s2),0,ev.H);
        for c2 = 1:5
            [~,SRq,mdq] = failCalc(Rq.sigMm,Rq.sigMh,Rq.epsMm,Rq.epsMh,Rq.mrow,Rq.Me,ev.F,c2); [v2,i2] = min(SRq);
            if v2/ev.opt.sf < Ou.fpfAll(q,c2), Ou.fpfAll(q,c2) = v2/ev.opt.sf; Ou.critPly(q,c2) = ceil(i2/2); Ou.modes{q,c2} = mdq{i2}; end
        end
    end
    Ou.treq(q) = loThickness(Ou.lamB(q),Ou.lamF(q),th,ev);
end
end
