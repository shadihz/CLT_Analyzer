function out = notchIntoOutline(out,c)
% Module: plate (private)  |  used by: plateTriOutlineMesh
% the outline with a V-notch cut into it (roadmap X59): plateNotchOutline on the bounding box [0 a] x [0 b] of the outline (cutout row
% [3 xroot yroot alpha rho edge]); the notch chain (mouth, flank, root arc, flank, mouth) replaces the outline edge between the mouth points
g = plateNotchOutline(max(out(:,1)),max(out(:,2)),c(2),c(3),c(4),c(5),c(6));
P = out; Q = out([2:end 1],:); tol = 1e-9*max(abs(out(:)));
on = @(M) abs((Q(:,1) - P(:,1)).*(M(2) - P(:,2)) - (Q(:,2) - P(:,2)).*(M(1) - P(:,1))) <= tol*vecnorm(Q - P,2,2) & dot(M - P,Q - P,2) > 0 & dot(M - Q,P - Q,2) > 0;
k = find(on(g.M1) & on(g.M2),1);
if isempty(k), error('plateSolveTri:notch','The V-notch must open on an edge of the outline: edge %d of the bounding box has no outline edge at the notch mouth.',g.edge); end
ch = g.poly([true; any(diff(g.poly),2)],:);                  % a sharp root (rho = 0) repeats the tip point
if norm(g.M1 - P(k,:)) < norm(g.M2 - P(k,:)), ch = flipud(ch); end   % the mouth point nearer the edge start comes first
out = [out(1:k,:); ch; out(k+1:end,:)];
end
