function studyParCheck(par,M,n)
% Module: study (private)  |  used by: paramStudy
% refuse a study parameter that does not fit the model (n plies, material table M)
switch par.kind
    case {'angle','thick'}, studyPliesCheck(par,n);
    case 'mat', studyMatCheck(par,M);
    case 'load'
        if ~isfield(par,'comp') || ~ismember(par.comp,1:6), error('paramStudy:par','Load component must be 1 to 6 (Nx Ny Nxy Mx My Mxy).'); end
    case {'T','M'}
    otherwise, error('paramStudy:par','%s',sprintf('Unknown study parameter ''%s''.',par.kind));
end
end
