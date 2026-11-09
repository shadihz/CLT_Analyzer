function [fixed,owner,mpc,w_] = consPoint(c,cs,pt,L,g,fixed,owner,mpc)
% Module: plate (private)  |  used by: plateConstraints
% one point pt of constraint c: on a mesh node it fixes the flagged DOF, between nodes it adds multi-point constraints;
% w_ = warning text when the point is ignored (outside the plate or in a cutout), '' otherwise
tol = g.tol; a = g.a; b = g.b; xs = g.xs; ys = g.ys; w_ = '';
if pt(1) < -tol || pt(1) > a+tol || pt(2) < -tol || pt(2) > b+tol
    w_ = sprintf('C%d lies (partly) outside the plate; that part is ignored.',cs.row); return
end
pt = min(max(pt,0),[a b]);
[~,ix] = min(abs(xs-pt(1))); [~,iy] = min(abs(ys-pt(2)));
if abs(pt(1)-xs(ix)) < tol && abs(pt(2)-ys(iy)) < tol
    [fixed,owner] = consNode(ix + (iy-1)*(g.nx+1),c,cs,pt,L,g,fixed,owner);
else
    [mpc,w_] = consOff(c,cs,pt,L,g,mpc);
end
end
