function studyDrawMc(ax,P)
% STUDYDRAWMC  probability of failure against the load factor of a Monte Carlo run (sorted samples P.s), the applied load and the
% B-basis load factor (old GUI stMonteCarlo / stPlateMC plots).
% Module: gui (private)  |  used by: studyDraw
n = numel(P.s); plot(ax,P.s,(1:n)/n,'-','LineWidth',1.6); xline(ax,1,'k--','applied load');
if ~isnan(P.B), xline(ax,P.B,'r:','B-basis'); end
xlabel(ax,P.xl); ylabel(ax,'probability of failure'); title(ax,P.title);
end
