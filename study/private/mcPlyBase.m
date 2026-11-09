function [base,name] = mcPlyBase(r,L)
% Module: study (private)  |  used by: mcBase
% a random thickness or angle of plies r.plies: mean thickness, or mean absolute angle (angles keep their signs)
n = numel(L.t);
if ~hasField(r,'plies') || any(r.plies ~= round(r.plies)) || any(r.plies < 1 | r.plies > n), error('monteCarlo:rv','%s',sprintf('Plies must be numbers 1 to %d.',n)); end
if strcmp(r.kind,'thick'), base = mean(L.t(r.plies)); w = 'thickness'; else, base = mean(abs(L.th(r.plies))); w = 'angle'; end
name = sprintf('%s of plies %s',w,num2str(r.plies(:)'));
end
