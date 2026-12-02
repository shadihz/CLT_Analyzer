function frames = plvAnim(fig,record)
% PLVANIM  animation in the 3-D view: a vibration mode oscillates, a buckling mode grows, a static result is ramped up (large
% deflection: the solved load steps; transient: the time history). record: frames drawn in a hidden figure and returned (Export)
% (old GUI playAnim).
% Module: gui (private)  |  used by: plvTools, plvExport
m = getappdata(fig,'model'); pr = m.res.plate; s = plvState(fig);
isMode = s.field == 22 && ~isempty(pr) && ~isempty(pr.eig);
if ~isMode && (isempty(pr) || isempty(pr.Res)), error('Animation: solve the plate or run Natural frequencies / Buckling first.'); end
[vals,nl,note] = plvAnimPlan(pr,isMode,round(s.frames)); hf = []; setappdata(fig,'plAnimStop',false);
if record, hf = figure('Visible','off','Position',[0 0 900 600],'Color','w'); a = plvAnimState(fig); a.ax = axes(hf); setappdata(fig,'plAnim',a); end
plv3D(fig); [frames,k,note] = plvAnimLoop(fig,pr,vals,nl,axis(plvAxes(fig)),hf,s.fps,note);
if ~isempty(hf), delete(hf); end
setappdata(fig,'plAnim',struct('f',1,'res',[],'ax',[])); plv3D(fig);
setStatus(fig,sprintf('Animation: %d frames%s.',k,note),'ok');
end
