function S = fsSearch(g,n,o)
% Module: study (private)  |  used by: formSorm
% improved HL-RF search of the design point from the origin: S.u, S.dg (gradient there), S.gu (g there), S.g0 (g at the origin),
% S.sc (scale |g(0)|), S.conv, S.msg, S.it, S.nE (evaluations)
u = zeros(1,n); g0 = g(u); nE = 1; sc = max(abs(g0),realmin); conv = false; msg = 'no convergence within maxit iterations';
for it = 1:o.maxit
    [gu,dg,ne] = fsGrad(g,u,o.h); nE = nE + ne;
    if ~all(isfinite(dg)) || norm(dg) == 0, msg = 'zero or undefined gradient: the limit state may never fail'; break; end
    [un,gn,ne] = fsStep(g,u,gu,dg); nE = nE + ne;
    done = norm(un - u) < o.tol*max(1,norm(un)) && abs(gn) < o.tol*sc; u = un; gu = gn;
    if done, conv = true; msg = ''; break; end
end
S = struct('u',u,'dg',dg,'gu',gu,'g0',g0,'sc',sc,'conv',conv,'msg',msg,'it',it,'nE',nE);
end
