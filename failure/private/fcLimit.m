function [FI,SR,mode] = fcLimit(xm,xh,At,Ac)
% Module: failure (private)  |  used by: failCalc
% limit criteria on 3 components (1, 2, 12) of every row with tensile (At) / compressive (Ac) allowables (rows x 3; maxLimit for all
% rows at once): FI = largest ratio, SR = smallest load factor reaching an allowable (0 when the hygrothermal part alone fails)
x = xm + xh; ratio = (x >= 0).*x./At - (x < 0).*x./Ac;
Ri = inf(size(xm)); p = xm > 0; n = xm < 0;
Ri(p) = (At(p) - xh(p))./xm(p); Ri(n) = (-Ac(n) - xh(n))./xm(n); Ri(xh >= At | -xh >= Ac) = 0;
[FI,j] = max(ratio,[],2); SR = max(min(Ri,[],2),0);
xs = x(sub2ind(size(x),(1:size(x,1))',j));
names = {'Fibre tension','Matrix tension','In-plane shear'; 'Fibre compression','Matrix compression','In-plane shear'};
mode = reshape(names(sub2ind([2 3],1 + ~(xs >= 0),j)),[],1);
end
