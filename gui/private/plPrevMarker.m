function mk = plPrevMarker(fl)
% PLPREVMARKER  marker of a point support: fixed square, w-only triangle, free circle, other diamond (old GUI ppMarker).
% Module: gui (private)  |  used by: plPrevCons
if all(fl), mk = 's'; elseif isequal(double(fl),[0 0 1 0 0]), mk = '^'; elseif ~any(fl), mk = 'o'; else, mk = 'd'; end
end
