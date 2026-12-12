function mpc = railMpc(c,cs,g,mpc)
% Module: plate (private)  |  used by: plateConstraints
% rigid rail (roadmap X98): the grid nodes on segment cs move as one rigid line, u(p) = u1 + theta k x (p - p1): along the line t.u
% is uniform and n.u linear (n = k x t), as multi-point constraints with d = 0 (internal, no reaction); the reference point
% cs.rail = [xm ym] (the fixture's load pin) holds u (flag 1) and v (flag 2) with d = 1, 2, so mpcPrescribed and plateReactions
% give it the prescribed value cs.disp (the pin force comes from plateReactions: the nodal residuals of the rail nodes, mpc.railC /
% railK). The segment must lie on a grid line.
p1 = [cs.x1 cs.y1]; L = norm([cs.x2 cs.y2] - p1); t = ([cs.x2 cs.y2] - p1)/max(L,eps); n = [-t(2) t(1)];
s = (g.X(:) - p1(1))*t(1) + (g.Y(:) - p1(2))*t(2); off = abs((g.X(:) - p1(1))*n(1) + (g.Y(:) - p1(2))*n(2));
k = find(off < g.tol & s > -g.tol & s < L + g.tol); [s,o] = sort(s(k)); k = k(o);
if L < g.tol || numel(k) < 2 || abs(s(end) - L) > g.tol || abs(s(1)) > g.tol
    error('plateSolve:railSegment','Rigid rail C%d must lie along a grid line of the plate (an edge or a mesh line), with a node at each end.',cs.row);
end
uv = @(i) [5*(k(i) - 1) + 1, 5*(k(i) - 1) + 2]; N = numel(k); mpc.railC(end+1) = c; mpc.railK{end+1} = k;
D = {}; W = {}; dd = [];
for i = 2:N                                                     % tangential motion uniform
    D{end+1} = [uv(i) uv(1)]; W{end+1} = [t -t]; dd(end+1) = 0; %#ok<AGROW>
end
for i = 2:N - 1                                                 % normal motion linear between the end nodes
    sg = s(i)/s(N); D{end+1} = [uv(i) uv(1) uv(N)]; W{end+1} = [n -(1 - sg)*n -sg*n]; dd(end+1) = 0; %#ok<AGROW>
end
rp = [-(cs.rail(2) - p1(2)), cs.rail(1) - p1(1)];               % k x (pin - p1): pin motion u1 + theta rp, theta = n.(uN - u1)/sN
for j = find(cs.dof(1:2))
    ej = [0 0]; ej(j) = 1; D{end+1} = [uv(1) uv(N)]; W{end+1} = [ej - rp(j)*n/s(N), rp(j)*n/s(N)]; dd(end+1) = j; %#ok<AGROW>
end
mpc.dofs = [mpc.dofs cellfun(@(x) x(:),D,'UniformOutput',false)]; mpc.w = [mpc.w cellfun(@(x) x(:),W,'UniformOutput',false)];
mpc.own = [mpc.own c*ones(1,numel(dd))]; mpc.d = [mpc.d dd];
end
