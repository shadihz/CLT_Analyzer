function [e2,u2] = cornerEnergy(sn,s,nodes,ABD)
% Module: plate (private)  |  used by: plateErrorIndicator
% error and total energy densities per element from the nodal resultants sn and the element resultants s, measured with the laminate
% compliance at the four corners: d inv(ABD) d' with d/ABD (ABD symmetric; roadmap X42: no inv)
e2 = zeros(size(s,1),1); u2 = e2;
for i = 1:4
    si = sn(nodes(:,i),:); d = si - s;
    e2 = e2 + sum((d/ABD).*d,2)/4; u2 = u2 + sum((si/ABD).*si,2)/4;
end
end
