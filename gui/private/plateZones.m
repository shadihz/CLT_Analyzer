function Z = plateZones(m,P)
% PLATEZONES  laminate zones of the plate (roadmap X33 stage B, ply drops): the enabled rows of m.plate.zones {on, x1, y1, x2, y2,
% block angles, repeats} as P.zones (rect, ABD, As) plus the laminate L of each (the block repeated, bottom to top, in the material
% and ply thickness of the first layer). Grid meshes only (the exact hole, four-sided and free-outline meshes refuse zones).
% Module: gui (private)  |  used by: modelPlateInput
Z = struct('rect',{},'ABD',{},'As',{},'L',{}); z = m.plate.zones; r = m.res; p = m.plate;
if isempty(z) || ~any(cell2mat(z(:,1))), return; end
if p.map(1) || p.quad(1) || p.tri(1), error('Laminate zones work on the rectangular grid mesh only (not with the exact hole, four-sided or free-outline mesh).'); end
for k = find(cell2mat(z(:,1)))'
    ang = sscanf(char(z{k,6}),'%f')'; n = z{k,7};
    if isempty(ang) || ~(isscalar(n) && n >= 1 && n == round(n)), error('Laminate zone %d: give the block angles (e.g. 20 -20 66 -66) and a whole number of repeats.',k); end
    L = makeLaminate(r.M,r.L.mat(1),repmat(ang,1,n),r.L.t(1)); R = cltAnalyze(r.M,L,zeros(6,1),0,r.H);
    Z(end+1) = struct('rect',[z{k,2:5}],'ABD',R.ABD,'As',shearStiffness(R,L,plateShearK(p),plateSpan(P)),'L',L); %#ok<AGROW>
end
end
