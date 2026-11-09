function studyPliesCheck(par,n)
% Module: study (private)  |  used by: studyParCheck
% plies of an angle or thickness study: whole numbers 1 to n
if ~isfield(par,'plies') || isempty(par.plies) || any(par.plies ~= round(par.plies)) || any(par.plies < 1 | par.plies > n)
    error('paramStudy:par','%s',sprintf('Plies must be numbers 1 to %d.',n));
end
end
