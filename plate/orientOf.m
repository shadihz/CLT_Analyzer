function o = orientOf(xy)
% Module: plate (public)  |  used by: <GUI>
tl = 1e-9*max(1,max(abs(xy)));
if abs(xy(2)-xy(4)) < tl && abs(xy(1)-xy(3)) >= tl
    o = 'h';
elseif abs(xy(1)-xy(3)) < tl && abs(xy(2)-xy(4)) >= tl
    o = 'v';
else
    o = 'p';
end
end
