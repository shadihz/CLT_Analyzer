function [un,gn,nE] = fsStep(g,u,gu,dg)
% Module: study (private)  |  used by: formSorm
% one improved HL-RF step: the HL-RF point, halved (at most 10 times) until the merit 0.5 |u|^2 + c |g| falls
% (c = 2 |u| / |grad g| + 10, Zhang and Der Kiureghian's choice)
d = (dot(dg,u) - gu)/dot(dg,dg)*dg - u; c = 2*norm(u)/norm(dg) + 10; m0 = 0.5*dot(u,u) + c*abs(gu);
s = 1; un = u + d; gn = g(un); nE = 1;
while 0.5*dot(un,un) + c*abs(gn) > m0 && nE <= 10
    s = s/2; un = u + s*d; gn = g(un); nE = nE + 1;
end
end
