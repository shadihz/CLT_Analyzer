function ri = matchEdge(xy,A,B)
% Module: plate (public)  |  used by: <GUI>
% index of the plate edge (1 left, 2 right, 3 bottom, 4 top) equal to segment xy, else 5
tl = 1e-9*max(A,B);
E = [0 0 0 B; A 0 A B; 0 0 A 0; 0 B A B];
ri = 5;
for k = 1:4
    if all(abs(xy - E(k,:)) < tl) || all(abs(xy([3 4 1 2]) - E(k,:)) < tl), ri = k; return; end
end
end
