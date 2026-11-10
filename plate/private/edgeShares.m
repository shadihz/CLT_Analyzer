function [nodes,sh] = edgeShares(m,i1,i2,t1,t2,p_,q_)
% Module: plate (private)  |  used by: quadEdgeLoads
% consistent nodal shares of a unit line load on the part [p_, q_] of the straight boundary edge i1 (at t1) - i2 (at t2): linear shape
% functions on a 4-node mesh (as in plateSolve), quadratic ones with the mid-side node on a 9-node mesh (plateQuad9; exact 3-point Gauss)
Lk = t2 - t1;
if ~isfield(m,'type') || ~strcmp(m.type,'quad9')
    nodes = [i1 i2]; sh = [((t2 - p_)^2 - (t2 - q_)^2)/(2*Lk), ((q_ - t1)^2 - (p_ - t1)^2)/(2*Lk)];
    return
end
[~,k] = ismember(sort([i1 i2]),m.cedges,'rows'); nodes = [i1 m.cmid(k) i2];
tp = (p_ - t1)/Lk; tq = (q_ - t1)/Lk; g = sqrt(3/5)*[-1 0 1]; w = [5 8 5]/9; t = (tp + tq)/2 + (tq - tp)/2*g;
Nq = [2*(t - 1/2).*(t - 1); 4*t.*(1 - t); 2*t.*(t - 1/2)];
sh = (Nq*w')'*Lk*(tq - tp)/2;
end
