function refreshLaminate(fig)
% REFRESHLAMINATE  analyse the model on the figure and redraw step 1 and Results > Laminate ("updates as you type").
% Until the analysis succeeds the results are marked stale (appdata 'stale'); the shown results then belong to older inputs.
% Module: gui (private)  |  used by: every callback that changes the model
setappdata(fig,'stale',true);
layupView(fig); modelView(fig);                                      % the controls show the inputs even when the analysis fails
m = getappdata(fig,'model');
[R,L,M,H,F] = modelLaminate(m);
old = m.res; m.res = struct('R',R,'L',L,'M',M,'H',H,'F',F,'report',{modelReport(m,R,L,M)},'plate',[],'plateCv',[],'study',[],'lo',[]);   % a study belongs to the inputs it ran on (user, S5)
m = plateKeep(m,old); m = loKeep(m,old);                                               % the plate result stays while its stiffness is unchanged
setappdata(fig,'model',m); setappdata(fig,'stale',false);
layupView(fig); modelView(fig); resultsView(fig);
if R.H.on && R.H.aboveTg
    setStatus(fig,'Analysis OK - WARNING: service T is above the (wet) glass transition temperature!','warn');
else
    setStatus(fig,'Analysis OK','ok');
end
end
