function plvCamera(ax,s)
% PLVCAMERA  camera of the 3-D view by the view preset: iso, top, front, side, keep mine, from below. With a section cut the iso
% camera looks at the cut face (x cut from +x, y cut from +y; review finding V1: the old camera always looked from -x, -y, so the
% cut face and the bottom face pointed away and the layers seemed not to bend).
% Module: gui (private)  |  used by: plv3D
iso = {[-35 30],[55 30],[-145 30]};
switch s.preset
    case 2, v = [0 90];
    case 3, v = [0 0];
    case 4, v = [90 0];
    case 5, v = s.keep; if isempty(v), v = iso{s.cut}; end
    case 6, v = [-35 -30];
    otherwise, v = iso{s.cut};
end
view(ax,v);                                             % view first, then the up vector (never parallel to the view)
if abs(abs(v(2)) - 90) < 1e-6, ax.CameraUpVector = [0 1 0]; else, ax.CameraUpVector = [0 0 1]; end
end
