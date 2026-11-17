function re = branchEntry(sm,sh,sg)
% Module: failure (private)  |  used by: branchSRV
% load factor of every row at which the sign conditions sg (+1, -1, 0 per component 1, 2) start to hold on the ray s = r sm + sh:
% 0 when they hold already at r = 0, Inf when they never hold
re = zeros(size(sm,1),1);
for k = find(sg ~= 0)
    v = sg(k)*sh(:,k); w = sg(k)*sm(:,k); out = v < -1e-9;
    re(out & w <= 0) = Inf; e = out & w > 0; re(e) = max(re(e),-v(e)./w(e));
end
end
