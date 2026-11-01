function s = plateDeformScale(Res,sc)
% PLATEDEFORMSCALE  scale factor of the deformed-shape view (roadmap C1).
%   sc > 0: used as given.  sc <= 0 or empty: automatic, the largest displacement is drawn as 10 percent of the longer plate side.
% Module: plate (public)  |  used by: <GUI>
if nargin >= 2 && ~isempty(sc) && sc > 0, s = sc; return; end
d = max(max(sqrt(Res.u.^2 + Res.v.^2 + Res.w.^2)));
if ~(d > 0), s = 1; else, s = 0.1*max(Res.a,Res.b)/d; end
end
