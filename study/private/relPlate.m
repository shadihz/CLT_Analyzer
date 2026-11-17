function lam = relPlate(P,M,L,H,F,rv,x,o)
% Module: study (private)  |  used by: reliability
% the plate's first-ply load factor (o.out {'fpf'}) or buckling factor (o.out {'buckle'}) at the input values x (pmcOne)
y = pmcOne(P,M,L,H,F,rv,x,o); lam = y(2); if strcmp(o.out{1},'buckle'), lam = y(4); end
end
