function r = studyMC(m,opt,~,o)
% STUDYMC  Monte Carlo of the laminate (monteCarlo; old GUI stMonteCarlo): probability of failure at the applied load, basis load
% factors (nonparametric), drivers; first-ply or, with result 'ultimate' and ultimate on, ultimate load factors. o.progress optional.
% Module: gui (private)  |  used by: modelStudy
s = m.study; e = m.res; rv = studyRv(s.rv);
oM = opt; oM.seed = s.seed; oM.ult = s.ult; oM.corr = studyCorr(s.corr,numel(rv)); if isfield(o,'progress'), oM.progress = o.progress; end
Rm = monteCarlo(e.M,e.L,e.R.loads,e.H,e.F,rv,s.mcN,oM);
lam = Rm.lam; lbl = 'first-ply'; if strcmp(s.out,'ult') && ~isempty(Rm.ult), lam = Rm.ult; lbl = 'ultimate'; end
[sP,pof,B,A] = studyBasisLam(lam); nP = numel(sP);
bTxt = @(v,nn) ternary(isnan(v),sprintf('needs at least %d samples',nn),sprintf('%.4g',v));
d = [{'samples',sprintf('%d',nP); 'probability of failure at the applied load',sprintf('%.4g',pof); ...
    'mean load factor',sprintf('%.4g',mean(sP)); 'CoV of the load factor',sprintf('%.3g %%',100*std(sP)/mean(sP)); ...
    'B-basis load factor (nonparametric, 90 % / 95 %)',bTxt(B,29); 'A-basis load factor (99 % / 95 %)',bTxt(A,299)}; ...
    [strcat({'driver (correlation): '},Rm.names) arrayfun(@(c) sprintf('%.3f',c),Rm.drivers(:),'UniformOutput',false)]];
vn = matlab.lang.makeUniqueStrings(matlab.lang.makeValidName(Rm.names(:)'));
T = array2table([Rm.X Rm.lam],'VariableNames',[vn {'lambda'}]); if ~isempty(Rm.ult), T.lambdaUlt = Rm.ult; end
msg = sprintf('Study: Monte Carlo, %d samples, probability of failure at the applied load %.3g (%s).',nP,pof,lbl);
if ~isempty(oM.corr), msg = sprintf('%s Inputs correlated (%d pair(s)).',msg,nnz(triu(oM.corr,1))); end
r = struct('T',T,'data',{d},'colN',{{'quantity','value'}},'msg',msg,'plot',struct('s',sP,'B',B,'xl',sprintf('%s load factor on the applied loads',lbl), ...
    'title',sprintf('Monte Carlo, %d samples: probability of failure at the applied load = %.3g',nP,pof)));
end
