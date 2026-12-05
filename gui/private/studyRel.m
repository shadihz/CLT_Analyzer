function r = studyRel(m,~,~,~)
% STUDYREL  FORM / SORM reliability (reliability; old GUI stReliability) of the analysed laminate or, for 'Reliability (plate)', of
% the solved plate: beta, the probabilities of failure, evaluations, importance factors and the design point.
% Module: gui (private)  |  used by: modelStudy
s = m.study; e = m.res; rv = studyRv(s.rv); oR = struct('corr',studyCorr(s.corr,numel(rv))); mdl = 'laminate';
if endsWith(s.kind,'(plate)')
    oR.plate = studyPlateIn(m); oR.solve = @plateRunMesh; oR.kappa = plateShearK(m.plate); mdl = 'plate';
end
Rr = reliability(e.M,e.L,e.R.loads,e.H,e.F,rv,oR); f4 = @(v) sprintf('%.4g',v);
d = [{'reliability index beta',f4(Rr.beta); 'probability of failure, FORM',f4(Rr.pfForm); 'probability of failure, SORM (Breitung)',f4(Rr.pfSorm); ...
    'probability of failure, SORM (Hohenbichler-Rackwitz)',f4(Rr.pfSormHR); 'limit-state evaluations',sprintf('%d',Rr.nEval); ...
    'converged',ternary(Rr.converged,'yes',['no: ' Rr.message])}; ...
    [strcat({'design point: '},Rr.names) arrayfun(@(v,a) sprintf('%.4g (importance %.3f)',v,a^2),Rr.x(:),Rr.alpha(:),'UniformOutput',false)]];
r = struct('T',cell2table(d,'VariableNames',{'quantity','value'}),'data',{d},'colN',{{'quantity','value'}}, ...
    'msg',sprintf('Study: reliability of the %s, beta %.3f, probability of failure %.3g (SORM), %d evaluations.',mdl,Rr.beta,Rr.pfSorm,Rr.nEval), ...
    'plot',struct('a2',Rr.alpha.^2,'names',{Rr.names},'title',sprintf('FORM / SORM (%s): beta = %.3f, pf = %.3g (SORM)',mdl,Rr.beta,Rr.pfSorm)));
end
