function [frames,k,note] = plvAnimLoop(fig,pr,vals,nl,lim,hf,fps,note)
% PLVANIMLOOP  draws the animation frames (the axis limits of the full result kept, so the view does not jump); hf = recording
% figure or []; Stop or a failing frame ends the loop (with a note) (old GUI animLoop).
% Module: gui (private)  |  used by: plvAnim
frames = {}; k = 0;
try
    for k = 1:numel(vals)
        if getappdata(fig,'plAnimStop'), break; end
        a = plvAnimState(fig); if nl == 2, a.res = plateAtStep(pr.Res,vals(k),'step'); elseif nl, a.res = plateAtStep(pr.Res,vals(k)); else, a.f = vals(k); end; setappdata(fig,'plAnim',a);
        plv3D(fig); axis(plvAxes(fig),lim); drawnow;
        if ~isempty(hf), fr = getframe(hf); frames{end+1} = fr.cdata; else, pause(1/fps); end %#ok<AGROW>
    end
catch ME
    note = [' - stopped: ' ME.message];
end
end
