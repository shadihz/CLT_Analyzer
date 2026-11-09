function [opt,roP] = pfOptions(opt,crit,L)
% Module: failure (private)  |  used by: progressiveFailure
% defaults dm = df = 0.01, ply criterion 1 to 5 only, nonlinear shear law [K n] per ply (NaN rows: linear)
if ~isfield(opt,'dm'), opt.dm = 0.01; end
if ~isfield(opt,'df'), opt.df = 0.01; end
if crit < 1 || crit > 5, error('progressiveFailure:crit','Use a ply criterion 1 to 5: the mechanism-based one does not say which ply property to discount.'); end
roP = NaN(numel(L.t),2); if isfield(opt,'ro') && ~isempty(opt.ro), roP = opt.ro(L.mat(:),:); end
end
