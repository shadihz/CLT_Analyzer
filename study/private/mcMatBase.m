function [base,name,isStr] = mcMatBase(r,M)
% Module: study (private)  |  used by: mcBase
% a random material property: row r.mat, property r.prop (a strength Xt, Xc, Yt, Yc or S sets isStr)
nm = numel(M.name);
if ~hasField(r,'mat') || r.mat < 1 || r.mat > nm || ~hasField(r,'prop') || ~isfield(M,r.prop) || numel(M.(r.prop)) ~= nm
    error('monteCarlo:rv','Unknown material row or property.');
end
base = M.(r.prop)(r.mat); name = [M.name{r.mat} ' ' r.prop]; isStr = ismember(r.prop,{'Xt','Xc','Yt','Yc','S'});
end
