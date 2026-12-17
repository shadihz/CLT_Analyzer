function [fixed,owner] = consFixOwn(consFn,cs)
% Module: plate (private)  |  used by: prescribedU, prescribedClash
% plateConstraints gives [fixed, owner], quadConstraints [owner, fixed]: the logical one is fixed
[p,q] = consFn(cs); if islogical(p), fixed = p; owner = q; else, fixed = q; owner = p; end
fixed = fixed(1:numel(owner));
end
