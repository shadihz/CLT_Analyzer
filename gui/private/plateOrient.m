function o = plateOrient(p,xy)
% PLATEORIENT  edge orientation for the support flags; inclined edges of a four-sided plate or free outline use the edge frame
% (flags of a horizontal edge; old GUI orientG).
% Module: gui (private)  |  used by: platePreset, plateSyncEdges, plateEditC
o = orientOf(xy);
if o == 'p' && (p.quad(1) || p.tri(1)) && hypot(xy(3) - xy(1),xy(4) - xy(2)) > 1e-9, o = 'h'; end
end
