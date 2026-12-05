function r = studyDoe(m,opt,oName,~)
% STUDYDOE  design of experiments (old GUI stDoe): the rows of the random-input table are the factors, low / high = current value
% -/+ CoV; the design from the kind (2-level, 3-level, central composite, Box-Behnken); runs table and the fitted surface.
% Module: gui (private)  |  used by: modelStudy
s = m.study; e = m.res; fac = studyRv(s.rv); k = numel(fac);
for i = 1:k
    switch fac(i).kind
        case 'mat',   v0 = e.M.(fac(i).prop)(fac(i).mat);
        case 'load',  v0 = e.R.loads(fac(i).comp);
        case 'thick', v0 = e.L.t(fac(i).plies(1));
        otherwise,    v0 = abs(e.L.th(fac(i).plies(1)));
    end
    fac(i).lo = v0*(1 - fac(i).cov); fac(i).hi = v0*(1 + fac(i).cov);
end
tp = {'full2','full3','ccd','bbd'}; tp = tp{cellfun(@(w) contains(s.kind,w),{'2-level','3-level','composite','Box'})};
o = opt; o.out = s.out; Rd = doeStudy(e.M,e.L,e.R.loads,e.H,e.F,fac,tp,o); Sf = Rd.fit; T = Rd.runs;
msg = sprintf('Study: design of experiments, %d runs of %d factors; %s fitted with R2 %.4f, adjusted %.4f, predicted %.4f.',height(T),k,oName,Sf.R2,Sf.R2adj,Sf.R2pred);
if isnan(Sf.R2), msg = sprintf('Study: design of experiments, %d runs of %d factors; %s does not change with these factors.',height(T),k,oName); end
r = struct('T',T,'data',{num2cell(T{:,:})},'colN',{T.Properties.VariableNames},'msg',msg,'plot',struct('tp',tp,'fit',Sf,'fac',fac,'Rd',Rd,'oName',oName));
end
