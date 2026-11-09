function O = loEvaluate(ev,st,lamBof)
% Module: study (private)  |  used by: layupOptimise
% evaluate the given half layups ev.opt.designs instead of searching: lam (objective), lamB, lamF, si, ok (rules), details
ds = ev.opt.designs; nd = numel(ds); O = struct('designs',{ds},'lam',zeros(nd,1),'lamB',zeros(nd,1),'lamF',zeros(nd,1),'si',zeros(nd,1),'ok',false(nd,1));
for k = 1:nd
    h = ds{k}(:)'; full = [h fliplr(h)]; L = makeLaminate(ev.M,ev.mat*ones(1,numel(full)),full,ev.t); R = cltAnalyze(ev.M,L,zeros(6,1),0,ev.H);
    O.lamB(k) = lamBof([R.D(1,1) R.D(1,2) + 2*R.D(3,3) R.D(2,2)]); O.lamF(k) = loFpf(ev,full,ev.t); O.si(k) = loStiffIndex(ev,full);
    O.lam(k) = loScore(ev.opt.objective,O.lamB(k),O.lamF(k),O.si(k)); O.ok(k) = loRulesOk(h,ev.opt,ev.angs);
end
O = loDetails(O,cellfun(@(h) [h(:)' fliplr(h(:)')],ds,'UniformOutput',false),ev); O.stacks = st;
end
