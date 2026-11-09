function studyMatCheck(par,M)
% Module: study (private)  |  used by: studyParCheck
% material study: a row of the table and a numeric property with one value per material
if ~isfield(par,'mat') || ~isscalar(par.mat) || par.mat < 1 || par.mat > numel(M.name), error('paramStudy:par','%s',sprintf('Material row must be 1 to %d.',numel(M.name))); end
if ~isfield(par,'prop') || ~isfield(M,par.prop) || ~isnumeric(M.(par.prop)) || numel(M.(par.prop)) ~= numel(M.name), error('paramStudy:par','Unknown material property.'); end
end
