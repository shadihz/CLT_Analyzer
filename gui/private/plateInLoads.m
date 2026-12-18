function l = plateInLoads(p,NM)
% PLATEINLOADS  pressure, point loads, patch and edge line loads of the plate inputs, hygrothermal resultants NM (old GUI readLoads),
% self-weight and masses (plateInMass, X105).
% Module: gui (private)  |  used by: modelPlateInput
dp = p.pointLoads;
if isempty(dp), l.pts = zeros(0,7); else, l.pts = cell2mat(dp); end
if p.p ~= 0, l.press = [p.p 0 0 p.a p.b]; else, l.press = zeros(0,5); end
l.ipatch = zeros(0,6); l.lines = zeros(0,6); dq = p.distLoads;
for r = 1:size(dq,1)
    if ~dq{r,1}, continue; end
    v = cell2mat(dq(r,4:10)); ty = dq{r,2};
    rect = [min(v(1),v(3)) min(v(2),v(4)) max(v(1),v(3)) max(v(2),v(4))];
    if startsWith(ty,'Pressure')
        l.press(end+1,:) = [v(7) rect];
    elseif startsWith(ty,'In-plane')
        l.ipatch(end+1,:) = [v(5) v(6) rect];
    else
        l.lines(end+1,:) = [find(strcmp({'Left','Right','Bottom','Top'},dq{r,3}),1) v(1) v(3) v(5) v(6) v(7)];
    end
end
l.NM = NM;
l = plateInMass(l,p);                                   % self-weight and masses (X105)
end
