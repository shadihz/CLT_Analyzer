function doeDesignCheck(k,type)
% Module: study (private)  |  used by: doeDesign
% refuse a factor count the design cannot take: fewer than two; more than 6 for full3 and ccd (run count); Box-Behnken pairs only k = 3..5
if ~isscalar(k) || k ~= round(k) || k < 2, error('doeDesign:k','A designed experiment needs at least two factors (k = %g).',k); end
if k > 6 && any(strcmp(type,{'full3','ccd'})), error('doeDesign:k','%s with %d factors has too many runs (at most 6 factors).',type,k); end
if strcmp(type,'bbd') && (k < 3 || k > 5), error('doeDesign:k','Box-Behnken designs of all pairs are for 3 to 5 factors (k = %d).',k); end
end
