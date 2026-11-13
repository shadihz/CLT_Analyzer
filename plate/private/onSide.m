function S = onSide(C,c)
% Module: plate (private)  |  used by: quadSideAttract, quadAttract
% S(r, j) true when the edge constraint c(r) lies on side j of the four-sided plate with corners C (side j runs from C(j) to C(j+1))
S = false(numel(c),4); L = max(max(C) - min(C));
for r = 1:numel(c)
    for j = 1:4
        sd = [C(j,:) C(mod(j,4) + 1,:)]; S(r,j) = max(ptSegDist([c(r).x1 c(r).y1],sd),ptSegDist([c(r).x2 c(r).y2],sd)) < 1e-6*L;
    end
end
end
