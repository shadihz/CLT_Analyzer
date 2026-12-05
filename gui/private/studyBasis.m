function r = studyBasis(m,~,~,~)
% STUDYBASIS  basis values from one sample of test data (CMH-17 single sample, basisValues; old GUI stBasis): the four models, the
% modified CV when asked, the chosen value, the outliers and, with ties at the bottom, why the nonparametric value is NaN.
% Module: gui (private)  |  used by: modelStudy
s = m.study;
x = str2double(regexp(strjoin(cellstr(s.data),' '),'[^\s,;]+','match'));
if isempty(x) || any(isnan(x)), error('Test data: only numbers separated by spaces, commas or new lines.'); end
B = basisValues(x,struct('modcv',s.modcv)); f4 = @(v) sprintf('%.4g',v); n = numel(x);
c = {'normal',f4(B.normal.osl),sprintf('mean %.4g, sd %.4g',B.mean,B.sd),f4(B.normal.B),f4(B.normal.A); ...
    'lognormal',f4(B.lognormal.osl),sprintf('mu %.4g, sigma %.4g',B.lognormal.mu,B.lognormal.sigma),f4(B.lognormal.B),f4(B.lognormal.A); ...
    'Weibull',f4(B.weibull.osl),sprintf('scale %.4g, shape %.4g',B.weibull.scale,B.weibull.shape),f4(B.weibull.B),f4(B.weibull.A); ...
    'nonparametric','',sprintf('%s, B rank %d',B.nonpar.method,B.nonpar.rB),f4(B.nonpar.B),f4(B.nonpar.A)};
if s.modcv, c(end+1,:) = {'normal, modified CV','',sprintf('CV* %.3g %%',B.modcv.cv),f4(B.modcv.B),f4(B.modcv.A)}; end
o = 'none'; if ~isempty(B.outliers), o = strjoin(arrayfun(@(v) sprintf('%g',v),x(B.outliers),'UniformOutput',false),', '); end
c = [c; {'chosen (CMH-17 8.3.6.5.4)','',B.chosen,f4(B.B),f4(B.A); 'outliers (max normed residual, 5 %; investigate, not removed)','',o,'',''}];
if ~isempty(B.nonpar.note), c(end+1,:) = {'nonparametric: why NaN','',B.nonpar.note,'',''}; end   % ties at the bottom (X74)
colN = {'model','OSL','parameters','B-basis','A-basis'};
msg = sprintf('Study: Basis values (CMH-17 single sample, n = %d): %s, B-basis %.4g, A-basis %.4g.%s',n,B.chosen,B.B,B.A,ternary(isempty(B.nonpar.note),'',[' ' B.nonpar.note '.']));
r = struct('T',cell2table(c,'VariableNames',colN),'data',{c},'colN',{colN},'msg',msg,'plot',struct('B',B,'x',x));
end
