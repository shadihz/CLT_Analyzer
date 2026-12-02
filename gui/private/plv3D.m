function plv3D(fig)
% PLV3D  the 3-D view: a mode shape, or the static result as true deformed shape, height map or real thickness; then the camera
% (old GUI drawDeformed). During an animation it draws into the recording axes (appdata plAnim.ax).
% Module: gui (private)  |  used by: plvDraw, plvAnim
m = getappdata(fig,'model'); pr = m.res.plate; s = plvState(fig); ax = plvAxes(fig);
s = plvReset(fig,ax,s);
if s.field == 22 && ~isempty(pr) && ~isempty(pr.eig), plvMode(fig,ax,pr.eig,s);
elseif isempty(pr) || isempty(pr.Res) || isempty(pr.Rec)
    text(ax,0.5,0.5,'Solve the plate to see the 3-D view','Units','normalized','HorizontalAlignment','center'); return
elseif s.view3 == 1, plvTrue(fig,ax,m,pr,s);
elseif s.view3 == 2, plvHeight(fig,ax,m,pr,s);
else, plvSolid(fig,ax,m,pr,s);
end
plvCamera(ax,s); grid(ax,'on'); box(ax,'on');
end
