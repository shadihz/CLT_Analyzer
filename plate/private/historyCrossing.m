function [lambda,exact] = historyCrossing(lam,FI)
% Module: plate (private)  |  used by: plateFailureLoad
% load factor where the maximum failure index of a load history reaches 1: power law FI ~ lambda^p between the neighbouring steps,
% extrapolated below the first step when it has failed already (exact false); NaN when not reached. Linear between two steps where
% the load falls (arc-length path past a maximum, X91: the power law needs a rising load)
lambda = NaN; exact = true; K = numel(FI);
i = find(FI >= 1,1);
if isempty(i), return; end
if i == 1
    exact = false;
    if K >= 2 && FI(2) > FI(1) && FI(1) > 0 && lam(2) > lam(1)
        p = max(log(FI(2)/FI(1))/log(lam(2)/lam(1)),0.1); lambda = lam(1)*(1/FI(1))^(1/p);
    else
        lambda = lam(1)/FI(1);
    end
    return
end
a = FI(i-1); b = FI(i);
if a > 0 && lam(i) > lam(i-1), p =max(log(b/a)/log(lam(i)/lam(i-1)),0.1); lambda = lam(i-1)*(1/a)^(1/p);
else, lambda = lam(i-1) + (lam(i) - lam(i-1))*(1 - a)/(b - a); end
end
