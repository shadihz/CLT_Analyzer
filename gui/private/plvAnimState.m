function a = plvAnimState(fig)
% PLVANIMSTATE  animation state (appdata plAnim): f = displacement factor of the frame, res = the stored state of the frame (load step,
% time) or [], ax = recording axes of an export or [].
% Module: gui (private)  |  used by: plv3D, plvAxes, plvTrue, plvHeight, plvSolid, plvMode, plvAnim
a = struct('f',1,'res',[],'ax',[]); if isappdata(fig,'plAnim'), a = getappdata(fig,'plAnim'); end
end
