function y = modTransform(x,b)
% Module: study (private)  |  used by: poolNorm
% data of one environment transformed to the modified CV (NCAMP 2.1.4.1, eqns 17-22): each batch scaled about its mean to its own
% modified CV, then all batches by one factor about their means so that the environment has the modified CV of its own CV
x = x(:); [~,~,gi] = unique(b(:)); ni = accumarray(gi,1); xb = accumarray(gi,x)./ni; sb = sqrt(accumarray(gi,(x - xb(gi)).^2)./(ni - 1));
y = xb(gi) + (x - xb(gi)).*(modCV(100*sb(gi)./xb(gi)).*xb(gi)/100)./sb(gi);                                 % step 1, eqns 17-18
m = mean(x); n = numel(x); sse = (n - 1)*(modCV(100*std(x)/m)*m/100)^2 - sum(ni.*(xb - m).^2);       % eqn 21
y = xb(gi) + (y - xb(gi))*sqrt(sse/sum((y - xb(gi)).^2));                                           % step 2, eqns 19-20, 22
end
