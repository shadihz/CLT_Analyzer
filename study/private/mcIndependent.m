function X = mcIndependent(st,N,dist,par,rv)
% Module: study (private)  |  used by: monteCarlo
% independent samples, one column after the other (runs before F4 repeat exactly); non-positive normal draws of a material property
% or thickness are drawn again
nr = numel(rv); X = zeros(N,nr);
for j = 1:nr
    switch dist{j}
        case 'normal'
            x = par(j,1) + par(j,2)*randn(st,N,1);
            if ~any(strcmp(rv(j).kind,{'load','angle'}))
                while any(x <= 0), i = x <= 0; x(i) = par(j,1) + par(j,2)*randn(st,nnz(i),1); end
            end
        case 'lognormal', x = exp(par(j,1) + par(j,2)*randn(st,N,1));
        case 'weibull',   x = par(j,1)*(-log(rand(st,N,1))).^(1/par(j,2));
    end
    X(:,j) = x;
end
end
