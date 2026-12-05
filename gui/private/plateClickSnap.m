function [x,y] = plateClickSnap(p,mode,x,y,snap)
% PLATECLICKSNAP  a point support on the four-sided plate or the free outline moves to the nearest node of its mesh; otherwise,
% when snap is on, a support or point load on the grid moves to the nearest grid node (old GUI clickSnap, snapToMesh).
% Module: gui (private)  |  used by: plateClick
if strcmp(mode,'support') && (p.quad(1) || p.tri(1))
    try, X = plateMeshNodes(p).X; catch, return; end %#ok<NOCOMMA> a mesh that cannot be built yet: the click point is kept
    [~,k] = min(hypot(X(:,1) - x,X(:,2) - y)); x = X(k,1); y = X(k,2);
elseif ~strcmp(mode,'delete') && snap && ~p.quad(1) && ~p.tri(1)
    xs = gradedLines(p.a,round(p.nx),p.gr,p.gx); ys = gradedLines(p.b,round(p.ny),p.gr,p.gy);
    [~,i] = min(abs(xs - x)); [~,j] = min(abs(ys - y)); x = xs(i); y = ys(j);
end
end
