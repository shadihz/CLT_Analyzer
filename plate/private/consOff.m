function [mpc,w_] = consOff(c,cs,pt,L,g,mpc)
% Module: plate (private)  |  used by: consPoint
% a constraint point between nodes: one multi-point constraint per flagged DOF (shape-function weights of the active element);
% a point support in a cutout is an error, a segment point there is ignored with warning w_
w_ = ''; tol = g.tol;
[iex,iey,xiL,etL] = plateLocate(g.mesh,pt(1),pt(2)); onMat = g.active(iex+(iey-1)*g.nx);
if L < tol, [iex,iey,xiL,etL,onMat] = plateLocateActive(g.mesh,g.active,g.nx,g.a,g.b,pt(1),pt(2),tol); end
if ~onMat
    if L < tol, error('plateSolve:pointSupport','Point support C%d at (%g, %g) is in a cutout: there is no material there. Move it.',cs.row,pt(1),pt(2)); end
    w_ = sprintf('C%d has a point inside a cutout (ignored there).',cs.row); return
end
Nw = shp(xiL,etL,1,1);
nd4 = g.nodes(iex+(iey-1)*g.nx,:);
for d = find(cs.dof)
    mpc.dofs{end+1} = 5*(nd4-1)+d; mpc.w{end+1} = Nw; mpc.own(end+1) = c; mpc.d(end+1) = d;
end
end
