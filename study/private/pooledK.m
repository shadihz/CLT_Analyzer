function [kB,kA] = pooledK(nj,f)
% Module: study (private)  |  used by: basisPooled
% tolerance factors of the pooling-across-environments method for environments with nj specimens, f = N - r degrees of freedom
% (CMH-17 8.3.5.5.1.1, NCAMP eqns 7-13)
q = 1 - 2.323/sqrt(f) + 1.064/f + 0.9157/f^1.5 - 0.6530/f^2;
bB = 1.1372/sqrt(f) - 0.49162/f + 0.18612/f^1.5; cB = 0.36961 + 0.0040342/sqrt(f) - 0.71750/f + 0.19693/f^1.5;
bA = 2.0643/sqrt(f) - 0.95145/f + 0.51251/f^1.5; cA = 0.36961 + 0.0026958/sqrt(f) - 0.65201/f + 0.011320/f^1.5;
kB = 1.2816/sqrt(q) + sqrt(1./(cB*nj) + (bB/(2*cB))^2) - bB/(2*cB);
kA = 2.3263/sqrt(q) + sqrt(1./(cA*nj) + (bA/(2*cA))^2) - bA/(2*cA);
end
