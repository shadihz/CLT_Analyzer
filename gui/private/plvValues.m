function [v,elem,note] = plvValues(pr,f,s,smooth)
% PLVVALUES  values of field f of the plate result for the maps and the probe: nodal displacements (1-5); element fields smoothed
% to the nodes when smooth (patch recovery on a general mesh, nodal average on the grid) or as element values. A field that picks
% a ply per element (ply stresses with the critical ply, critical ply number, governing mechanism) is never smoothed: averaging
% values of different plies made the needles of review finding H1. elem = values per element; note = title note.
% Module: gui (private)  |  used by: plvMap, plvTrue, plvHeight, plvSolidField, plvPath
Res = pr.Res; note = ''; elem = false; gen = isfield(Res,'quad') && Res.quad;
if f <= 5, c = {Res.w,Res.u,Res.v,Res.bx,Res.by}; v = c{f}(:); return; end
v = plateElemField(Res,pr.Rec,f,s.ply,s.surf); v = v(:);
if any(f == [20 27]) || (any(f == 12:17) && s.ply == 0)
    elem = true; note = ' (element values: the critical ply changes between elements)';
    if any(f == [20 27]), note = ' (element values: a number per element, not averaged)'; end
elseif ~smooth
    elem = true;
elseif gen
    v = reshape(plateSPR(Res.mesh,v),[],1); note = ' (smoothed: patch recovery)';
else
    v = reshape(elem2node(v,Res.nx,Res.ny),[],1); note = ' (nodal average)';
end
end
