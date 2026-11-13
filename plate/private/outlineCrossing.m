function ij = outlineCrossing(V)
% Module: plate (private)  |  used by: plateTriOutlineMesh
% first pair [i j] of non-adjacent edges of the closed polygon V (n x 2; edge k from vertex k to k + 1) that cross or touch, [] when
% the polygon is simple (roadmap X60: an outline drawn by clicks or dragged can fold over itself); orientation test, no polyshape
n = size(V,1); P = V; Q = V([2:n 1],:); ij = [];
o = @(a,b,c) sign((b(1) - a(1))*(c(2) - a(2)) - (b(2) - a(2))*(c(1) - a(1)));
for i = 1:n - 2
    for j = i + 2:n - (i == 1)                                   % edge 1 and edge n share vertex 1
        box = all(max(min(P(i,:),Q(i,:)),min(P(j,:),Q(j,:))) <= min(max(P(i,:),Q(i,:)),max(P(j,:),Q(j,:))));   % X64: collinear edges touch only if they overlap
        if o(P(i,:),Q(i,:),P(j,:))*o(P(i,:),Q(i,:),Q(j,:)) <= 0 && o(P(j,:),Q(j,:),P(i,:))*o(P(j,:),Q(j,:),Q(i,:)) <= 0 && box
            ij = [i j]; return;
        end
    end
end
end
