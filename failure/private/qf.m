function R = qf(P,p,sm,sh)
% Module: failure (private)  |  used by: failCalc
% smallest R >= 0 with  f(R*sm + sh) = 1  for  f(s) = s'Ps + p's
a = sm'*P*sm; b = 2*sm'*P*sh + p'*sm; c = sh'*P*sh + p'*sh - 1;
R = quadSR(a,b,c);
end
