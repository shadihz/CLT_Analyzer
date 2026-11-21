function Nq = duCurve(S,C,Nfull,uq,corner)
% group DU (roadmap X84): Hu's N [MN/m] at the end displacements uq [mm] (negative) from the load history of a large-deflection result
% S of the skew plate with corners C under the full load Nfull [MN/m]: u = mean x-displacement of the nodes on the loaded edge 2 -> 3
% (the reading under test), or (corner true) of corner 2 (the reading of X80's plan); interpolated linearly
x = S.X(:); y = S.Y(:); t = (C(3,:) - C(2,:))/norm(C(3,:) - C(2,:));
on = abs((x - C(2,1))*t(2) - (y - C(2,2))*t(1)) < 1e-6;
if corner, on = hypot(x - C(2,1),y - C(2,2)) < 1e-6; end
k = numel(S.nl.Uhist); u = zeros(1,k + 1);
for j = 1:k, uj = S.nl.Uhist{j}(1:5:end); u(j + 1) = mean(uj(on)); end
Nq = interp1(u,[0 S.nl.lambda(2:end)]*Nfull,uq);
end
