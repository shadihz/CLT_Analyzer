function z = plateZoneRow(m,P,row,k)
% PLATEZONEROW  one laminate zone of the plate table (roadmap X33): rect, ABD, As and laminate L of row k {on, x1, y1, x2, y2,
% block angles, repeats}: the block repeated in the material and ply thickness of the first layer.
% Module: gui (private)  |  used by: plateZones
r = m.res; ang = sscanf(char(row{6}),'%f')'; n = row{7};
if isempty(ang) || ~(isscalar(n) && all([n >= 1, n == round(n)])), error('Laminate zone %d: give the block angles (e.g. 20 -20 66 -66) and a whole number of repeats.',k); end
L = makeLaminate(r.M,r.L.mat(1),repmat(ang,1,n),r.L.t(1)); R = cltAnalyze(r.M,L,zeros(6,1),0,r.H);
z = struct('rect',[row{2:5}],'ABD',R.ABD,'As',shearStiffness(R,L,plateShearK(m.plate),plateSpan(P)),'L',L,'I',plateInertia(R,L,r.M));   % I: the zone's own mass (X105)
end
