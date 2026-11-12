function [q,us] = errNorm(rN,rh,C,W,Cm)
% Module: plate (private)  |  used by: plateErrorQ
% per unit area: q = integral of (recovered - finite element) in the norm with compliance Cm, us = the same for the recovered
% field; rN nodal recovered values, rh{i} the element values at its node i (E x k), C connectivity, W integration weights of
% the nodal interpolation (exact: integral(f g) = area f' W g)
ne = size(C,2); q = zeros(size(C,1),1); us = q; d = cell(1,ne); g = d;
for i = 1:ne, g{i} = rN(C(:,i),:); d{i} = g{i} - rh{i}; end
for i = 1:ne
    for j = find(W(i,:))
        q = q + W(i,j)*sum((d{i}/Cm).*d{j},2); us = us + W(i,j)*sum((g{i}/Cm).*g{j},2);
    end
end
end
