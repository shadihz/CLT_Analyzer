function [X,T] = triSmooth(P,Xi,Cn,nf)
% Module: plate (private)  |  used by: plateTriMesh
% constrained Delaunay triangulation of the fixed points P (first nf nodes, boundary and required points) and the interior nodes Xi,
% triangles inside the domain only; 8 passes of Laplacian smoothing of the interior nodes, each followed by a new triangulation
X = [P; Xi];
for it = 0:8
    if it > 0
        A = sparse(T(:,[1 2 3 2 3 1]),T(:,[2 3 1 1 2 3]),1,size(X,1),size(X,1)) > 0; nbr = full(sum(A,2));
        Xs = (A*X)./max(nbr,1); X(nf+1:end,:) = Xs(nf+1:end,:);
    end
    dt = delaunayTriangulation(X,Cn); T = dt.ConnectivityList(isInterior(dt),:); X = dt.Points;
end
end
