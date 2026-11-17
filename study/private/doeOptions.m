function [j,mdl,lg] = doeOptions(opt,type)
% Module: study (private)  |  used by: doeStudy
% the output fitted (column j of studyCase: Ex Ey Gxy nuxy fpf ult; default fpf), the rsFit model (default 'interaction' for 'full2',
% else 'quadratic') and whether ln(output) is fitted
o = 'fpf'; if isfield(opt,'out'), o = opt.out; end
j = find(strcmp({'Ex','Ey','Gxy','nuxy','fpf','ult'},o)); if isempty(j), error('doeStudy:out','Unknown output ''%s'' (Ex Ey Gxy nuxy fpf ult).',o); end
mdl = 'quadratic'; if strcmp(type,'full2'), mdl = 'interaction'; end
if isfield(opt,'model'), mdl = opt.model; end
lg = isfield(opt,'log') && opt.log;
end
