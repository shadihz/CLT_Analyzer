function ax = plvAxes(fig)
% PLVAXES  the axes the 3-D view draws into: the recording axes of an animation export, else the page's 3-D axes.
% Module: gui (private)  |  used by: plv3D, plvAnim
ax = plvAnimState(fig).ax; if isempty(ax), ax = findall(fig,'Tag','v3PlAx3'); end
end
