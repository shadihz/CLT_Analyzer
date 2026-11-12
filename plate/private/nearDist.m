function d = nearDist(A,B)
% Module: plate (private)  |  used by: triGraded
% distance of every point of A (n x 2) to the nearest point of B (k x 2): a distance matrix when small, else the Delaunay
% nearest-neighbour search of base MATLAB (it needs B not all on one line, true for the lattice levels that are large)
if numel(A)*numel(B) < 4e6
    d = sqrt(max(0,min(sum(A.^2,2) + sum(B.^2,2)' - 2*A*B',[],2)));
else
    [~,d] = nearestNeighbor(delaunayTriangulation(B),A);
end
end
