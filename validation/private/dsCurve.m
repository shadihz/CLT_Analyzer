function Nq = dsCurve(S,Nfull,uq,corner)
% group DS (roadmap X79): edge load N [kN/cm] at the end shortenings uq [cm] (negative) from the load history of a large-deflection
% result S under the edge load Nfull [N/mm]: u_x = u at x = a minus u at x = 0 of every converged step, either the edge means or
% (corner true) the corners at y = 0 (Hu 1995 Fig. 4 fits the corner after buckling; restated after the first run), interpolated linearly
x = S.X(:); y = S.Y(:); iR = abs(x - S.a) < 1e-9; iL = abs(x) < 1e-9;
if corner, iR = iR & abs(y) < 1e-9; iL = iL & abs(y) < 1e-9; end
k = numel(S.nl.Uhist); u = zeros(1,k + 1);
for j = 1:k, uj = S.nl.Uhist{j}(1:5:end); u(j + 1) = (mean(uj(iR)) - mean(uj(iL)))/10; end
Nq = interp1(u,[0 S.nl.lambda(2:end)]*Nfull/100,uq);
end
