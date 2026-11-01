function [FI,SR,mode] = maxLimit(xm,xh,At,Ac)
% Module: failure (private)  |  used by: failCalc
% limit criteria on 3 components (1, 2, 12) with tensile (At) / compressive (Ac) allowables
nm = {'Fibre','Matrix','Shear'};
x = xm + xh; ratio = zeros(3,1); Ri = inf(3,1);
for j = 1:3
    if x(j) >= 0, ratio(j) = x(j)/At(j); else, ratio(j) = -x(j)/Ac(j); end
    if xm(j) > 0
        Ri(j) = (At(j) - xh(j))/xm(j);
    elseif xm(j) < 0
        Ri(j) = (-Ac(j) - xh(j))/xm(j);
    end
    if xh(j) >= At(j) || -xh(j) >= Ac(j), Ri(j) = 0; end   % failed by hygrothermal load alone
end
[FI,j] = max(ratio);
SR = max(min(Ri),0);
if j == 3
    mode = 'In-plane shear';
elseif x(j) >= 0
    mode = [nm{j} ' tension'];
else
    mode = [nm{j} ' compression'];
end
end
