function [o,elem,note] = plvSample(pr,s,varargin)
% PLVSAMPLE  the shown field of the plate result at a point or along a path (plateProbe / plateProbeQ arguments after the values):
% element values on the grid, smoothed values on a general mesh, the H1 rule of plvValues; elem = element values, note = title note.
% Module: gui (private)  |  used by: plvPath, plvProbe
Res = pr.Res; gen = isfield(Res,'quad') && Res.quad; [v,elem,note] = plvValues(pr,s.field,s,gen); kind = ternary(elem,'elem','node');
if gen, o = plateProbeQ(Res,v,kind,varargin{:}); return; end
if ~elem, v = reshape(v,size(Res.X)); end                       % plateProbe interpolates nodal values on the node grid
o = plateProbe(Res,v,kind,varargin{:});
end
