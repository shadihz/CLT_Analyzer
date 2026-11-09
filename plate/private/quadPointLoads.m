function [F,snap] = quadPointLoads(F,pts,m)
% Module: plate (private)  |  used by: plateQuadAssemble
% point loads [x y Fx Fy Fz Mbx Mby] snapped to the nearest node (snap = distance [mm]); a point not on the material (in a hole or
% notch, or outside) is refused
snap = zeros(0,1);
for r = 1:size(pts,1)
    [d2,n] = min((m.X(:,1) - pts(r,1)).^2 + (m.X(:,2) - pts(r,2)).^2); snap(end+1,1) = sqrt(d2); %#ok<AGROW>
    hN = sqrt(min(m.area(any(m.quads == n,2)))); inMesh = sqrt(d2) <= 0.5*hN;       % on or next to a node: covers points on a curved rim, just outside its straight element sides
    xq = reshape(m.X(m.quads,1),[],4); yq = reshape(m.X(m.quads,2),[],4); cand = find(pts(r,1) >= min(xq,[],2) & pts(r,1) <= max(xq,[],2) & pts(r,2) >= min(yq,[],2) & pts(r,2) <= max(yq,[],2));
    for e = transpose(cand)
        inMesh = inMesh || inpolygon(pts(r,1),pts(r,2),xq(e,:),yq(e,:));
    end
    if ~inMesh, error('plateQuadAssemble:pointLoad','Point load %d at (%g, %g) is not on the plate (in a hole or notch, or outside): there is no material there. Move it.',r,pts(r,1),pts(r,2)); end
    F(5*(n-1) + (1:5)) = F(5*(n-1) + (1:5)) + pts(r,3:7)';
end
end
