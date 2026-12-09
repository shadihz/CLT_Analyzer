function m = loKeep(m,old)
% LOKEEP  the layup optimisation of the results old into m.res.lo while its inputs are unchanged (loSig), otherwise none.
% Module: gui (private)  |  used by: refreshLaminate, plateChanged
m.res.lo = [];
if isfield(old,'lo') && ~isempty(old.lo) && isequal(old.lo.sig,loSig(m)), m.res.lo = old.lo; end
end
