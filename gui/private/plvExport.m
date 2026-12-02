function plvExport(fig)
% PLVEXPORT  Export GIF / MP4: the animation recorded frame by frame and written (animWrite) to the chosen file (old GUI exportAnim).
% Module: gui (private)  |  used by: plvTools
[f,p] = uiputfile({'*.gif','GIF animation';'*.mp4','MP4 video'},'Export animation','animation.gif'); if isequal(f,0), return; end
frames = plvAnim(fig,true); if isempty(frames), return; end
animWrite(fullfile(p,f),frames,plvState(fig).fps);
setStatus(fig,sprintf('Animation saved: %s (%d frames).',fullfile(p,f),numel(frames)),'ok');
end
