function tf = hasField(r,f)
% Module: study (private)  |  used by: mcBase, mcMatBase, mcPlyBase, mcDist, mcWeibull
% true when struct r has a non-empty field f
tf = isfield(r,f) && ~isempty(r.(f));
end
