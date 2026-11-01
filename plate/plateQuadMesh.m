function m = plateQuadMesh(X,quads)
% PLATEQUADMESH  mesh object of a general quadrilateral plate mesh (roadmap B2): coordinates, connectivity and quality data.
%   m = plateQuadMesh(X,quads)  X = nn x 2 node coordinates [mm], quads = E x 4 node numbers, counter-clockwise.
%   m.X, m.quads, m.nn, m.E;  m.xc, m.yc, m.area (E x 1);  m.minJ smallest Jacobian determinant at the corners and the centre;
%   m.minAngle, m.maxAngle  smallest and largest interior angle [degrees];  m.a, m.b  extent of the mesh.
% An inverted or degenerate element (determinant <= 0) is an error.
% Module: plate (public)  |  used by: plateSolveQ, plateHoleMesh
E = size(quads,1); m.X = X; m.quads = quads; m.nn = size(X,1); m.E = E;
m.xc = zeros(E,1); m.yc = m.xc; m.area = m.xc; minJ = Inf; amin = 180; amax = 0;
for e = 1:E
    xy = X(quads(e,:),:); m.xc(e) = mean(xy(:,1)); m.yc(e) = mean(xy(:,2));
    m.area(e) = 0.5*abs(sum(xy(:,1).*xy([2 3 4 1],2) - xy(:,2).*xy([2 3 4 1],1)));
    for p = [-1 -1; 1 -1; 1 1; -1 1; 0 0]'
        [~,Nxi,Net] = plateQuadShape(p(1),p(2)); J = [Nxi*xy(:,1), Nxi*xy(:,2); Net*xy(:,1), Net*xy(:,2)]; minJ = min(minJ,det(J));
    end
    for i = 1:4
        v1 = xy(mod(i,4)+1,:) - xy(i,:); v2 = xy(mod(i-2,4)+1,:) - xy(i,:);
        ang = acosd(max(-1,min(1,dot(v1,v2)/norm(v1)/norm(v2)))); amin = min(amin,ang); amax = max(amax,ang);
    end
end
m.minJ = minJ; m.minAngle = amin; m.maxAngle = amax; m.a = max(X(:,1)) - min(X(:,1)); m.b = max(X(:,2)) - min(X(:,2));
if minJ <= 0, error('plateQuadMesh:inverted','The mesh has an inverted or degenerate element (smallest Jacobian determinant %.3g).',minJ); end
end
