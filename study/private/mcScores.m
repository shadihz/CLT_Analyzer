function x = mcScores(Z,dist,par)
% Module: study (private)  |  used by: mcCorrelated
% normal scores Z -> each input's distribution (Gaussian copula)
x = zeros(size(Z));
for jj = 1:size(Z,2)
    switch dist{jj}
        case 'normal',    x(:,jj) = par(jj,1) + par(jj,2)*Z(:,jj);
        case 'lognormal', x(:,jj) = exp(par(jj,1) + par(jj,2)*Z(:,jj));
        case 'weibull',   x(:,jj) = par(jj,1)*(-log(0.5*erfc(Z(:,jj)/sqrt(2)))).^(1/par(jj,2));   % 1 - Phi(z) = Phi(-z)
    end
end
end
