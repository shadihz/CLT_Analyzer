function c = modCV(cv)
% Module: study (private)  |  used by: poolNorm, poolBasis
% modified coefficient of variation [%] (CMH-17 8.4.4): 6 below 4, cv/2 + 4 from 4 to 8, cv above 8
c = cv; c(cv < 8) = cv(cv < 8)/2 + 4; c(cv < 4) = 6;
end
