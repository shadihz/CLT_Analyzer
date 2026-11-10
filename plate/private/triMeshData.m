function m = triMeshData(X,T)
% Module: plate (private)  |  used by: plateTriMesh
% mesh object of a triangle mesh (fields as plateQuadMesh, see plateTriMesh); unused points dropped, elements turned counter-clockwise
used = unique(T(:)); map = zeros(size(X,1),1); map(used) = 1:numel(used); X = X(used,:); T = map(T);
ar = @(T) ((X(T(:,2),1) - X(T(:,1),1)).*(X(T(:,3),2) - X(T(:,1),2)) - (X(T(:,3),1) - X(T(:,1),1)).*(X(T(:,2),2) - X(T(:,1),2)))/2;
cw = ar(T) < 0; T(cw,[2 3]) = T(cw,[3 2]);
m.X = X; m.elems = T; m.type = 'tri3'; m.quads = [T T(:,3)]; m.nn = size(X,1); m.E = size(T,1);
m.xc = mean(reshape(X(T,1),[],3),2); m.yc = mean(reshape(X(T,2),[],3),2); m.area = ar(T); m.minJ = 2*min(m.area);
m.edges = unique(sort([T(:,[1 2]); T(:,[2 3]); T(:,[3 1])],2),'rows');
L = @(i,j) hypot(X(T(:,i),1) - X(T(:,j),1),X(T(:,i),2) - X(T(:,j),2)); s = [L(2,3) L(3,1) L(1,2)];
ang = acosd(min(1,max(-1,(s(:,[2 3 1]).^2 + s(:,[3 1 2]).^2 - s.^2)./(2*s(:,[2 3 1]).*s(:,[3 1 2])))));
m.minAngle = min(ang(:)); m.maxAngle = max(ang(:)); m.a = max(X(:,1)) - min(X(:,1)); m.b = max(X(:,2)) - min(X(:,2));
end
