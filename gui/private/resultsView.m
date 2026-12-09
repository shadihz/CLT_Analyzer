function resultsView(fig)
% RESULTSVIEW  draw every Results > Laminate page from the current results of the model (after each successful analysis).
% Module: gui (private)  |  used by: refreshLaminate
m = getappdata(fig,'model'); r = m.res; tg = @(t) findall(fig,'Tag',t);
set(findall(fig,'Tag','v3Report'),'Value',r.report);              % the report first: a drawing error below must not leave it stale
lamStress(tg('v3StressTab'),tg('v3StressG'),tg('v3StressM'),r.R,r.L);
lamFailTable(tg('v3FailTab'),tg('v3MechTab'),r.R,r.L,r.F);
lamFailBar(tg('v3FailBar'),r.R,numel(r.L.t));
envs = cell(1,7);
for cc = 1:7
    [X,Y,psi,rad] = failEnvelope(r.M,r.L,r.H,r.F,cc); envs{cc} = struct('X',X,'Y',Y,'psi',psi,'rad',rad);
end
setappdata(fig,'envs',envs); lamEnvelope(fig);
lamStiffness(tg('v3StiffLine'),tg('v3StiffPolar'),tg('v3StiffTab'),r.R,r.L,r.M,r.H);
lamEnvironment(fig);
dd = tg('v3LaySel'); n = numel(r.L.t); old = dd.Value;
dd.ItemsData = []; dd.Items = [{'All layers'}, arrayfun(@(q) sprintf('Layer %d (%g%s)',q,r.L.th(q),char(176)),1:n,'UniformOutput',false)]; dd.ItemsData = 0:n;
dd.Value = ternary(old <= n,old,0);
lamLayupViews(fig);
if strcmp(get(tg('v3Res7'),'Visible'),'on'), lamFreeEdge(fig); end   % free edge only while its page is open (about 1 s per run)
plateResultsView(fig);                                               % a kept plate result: its text follows the new laminate
studyResults(fig);                                                   % no study after a new analysis: the page is emptied
loResults(fig);                                                      % an optimisation whose inputs changed is not shown
end
