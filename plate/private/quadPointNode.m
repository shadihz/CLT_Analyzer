function [n,d] = quadPointNode(m,x,y,id,r,what)
% Module: plate (private)  |  used by: quadPointLoads, quadMass
% the node n nearest to the point (x, y) of a general mesh and its distance d [mm]; a point not on the material (in a hole or notch,
% or outside) is refused (error id, row r; what: 'Point load' or 'Point mass')
[d2,n] = min((m.X(:,1) - x).^2 + (m.X(:,2) - y).^2); d = sqrt(d2);
hN = sqrt(min(m.area(any(m.quads == n,2)))); inMesh = d <= 0.5*hN;       % on or next to a node: covers points on a curved rim, just outside its straight element sides
xq = reshape(m.X(m.quads,1),[],4); yq = reshape(m.X(m.quads,2),[],4); cand = find(x >= min(xq,[],2) & x <= max(xq,[],2) & y >= min(yq,[],2) & y <= max(yq,[],2));
for e = transpose(cand)
    inMesh = inMesh || inpolygon(x,y,xq(e,:),yq(e,:));
end
if ~inMesh, error(id,'%s %d at (%g, %g) is not on the plate (in a hole or notch, or outside): there is no material there. Move it.',what,r,x,y); end
end
