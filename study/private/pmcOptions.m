function o = pmcOptions(opt,P,M,N)
% Module: study (private)  |  used by: plateMonteCarlo
% checked options of plateMonteCarlo with their defaults; refuses an unknown output, buckling without an in-plane load, frequencies
% without mass and N < 1
o = struct('out',{{'w','fpf'}},'solve',@plateSolve,'kappa',5/6,'seed',1,'prog',[],'path','auto','corr',[]);
map = {'out','out'; 'solve','solve'; 'kappa','kappa'; 'seed','seed'; 'progress','prog'; 'path','path'; 'corr','corr'};
for k = 1:size(map,1), if isfield(opt,map{k,1}), o.(map{k,2}) = opt.(map{k,1}); end, end
o.out = cellstr(o.out);
bad = setdiff(o.out,{'w','fpf','fi','buckle','freq'});
if ~isempty(bad), error('plateMonteCarlo:out','%s',sprintf('Unknown output ''%s'' (w, fpf, fi, buckle, freq).',bad{1})); end
if ~(isscalar(N) && N >= 1 && N == round(N)), error('plateMonteCarlo:N','The number of samples must be a whole number of 1 or more.'); end
inPlane = (isfield(P,'lines') && any(P.lines(:,4:5),'all')) || (isfield(P,'ipatch') && any(P.ipatch(:,1:2),'all'));
if ismember('buckle',o.out) && ~inPlane, error('plateMonteCarlo:buckle','Buckling needs an in-plane load (edge line load or in-plane patch).'); end
if ismember('freq',o.out) && any(M.rho <= 0), error('plateMonteCarlo:mass','Natural frequencies need the density of every material.'); end
end
