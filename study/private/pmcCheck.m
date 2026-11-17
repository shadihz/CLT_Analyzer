function pmcCheck(o,P,M,N)
% Module: study (private)  |  used by: pmcOptions
% refuses an unknown output, N < 1, and (pmcCheckModel) buckling without an in-plane load and frequencies without mass
bad = setdiff(o.out,{'w','fpf','fi','buckle','freq'});
if ~isempty(bad), error('plateMonteCarlo:out','%s',sprintf('Unknown output ''%s'' (w, fpf, fi, buckle, freq).',bad{1})); end
if ~(isscalar(N) && N >= 1 && N == round(N)), error('plateMonteCarlo:N','The number of samples must be a whole number of 1 or more.'); end
pmcCheckModel(o,P,M);
end
