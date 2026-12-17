function i = gaPick(rs,f)
% Module: study (private)  |  used by: gaRun
% tournament of two: the fitter of two random members
j = randi(rs,numel(f),1,2); [~,k] = max(f(j)); i = j(k);
end
