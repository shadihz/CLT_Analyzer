function R = branchSRV(Pd,p,sm,sh,sg)
% Module: failure (private)  |  used by: fcTsaiWu, fcTsaiHill, fcHashin
% load factor of every row at which s'Ps + p's = 1 on the ray s = R sm + sh (Pd as qformV, p = [p1 p2] per row); sg = [sg1 sg2]
% (+1 tension, -1 compression, 0 any) counts a root only where the signs of s(1:2) match (sign-dependent strengths: residual stress
% can make the sign flip as the load grows). 0 when the hygrothermal part alone fails on this branch, Inf when never reached.
% A branch that becomes active part-way along the ray and is already >= 1 there (a criterion that jumps at a sign change, e.g.
% Hashin's fibre tension with its shear term) fails at that entry point (found by row FV2, roadmap X28).
c = qformV(Pd,sh,sh) + p(:,1).*sh(:,1) + p(:,2).*sh(:,2) - 1;
a = qformV(Pd,sm,sm); b = 2*qformV(Pd,sm,sh) + p(:,1).*sm(:,1) + p(:,2).*sm(:,2); d = b.^2 - 4*a.*c;
lin = abs(a) < 1e-30; sd = sqrt(d); sd(d < 0) = NaN;
r1 = (-b + sd)./(2*a); r2 = (-b - sd)./(2*a); r1(lin) = -c(lin)./b(lin); r2(lin) = NaN;
ok = @(r) r > 0 & isfinite(r) & sg(1)*(r.*sm(:,1) + sh(:,1)) >= -1e-9 & sg(2)*(r.*sm(:,2) + sh(:,2)) >= -1e-9;
r1(~ok(r1)) = Inf; r2(~ok(r2)) = Inf; re = branchEntry(sm,sh,sg);
R = min(r1,r2); jump = ok(re) & a.*re.^2 + b.*re + c >= 0; R(jump) = min(R(jump),re(jump));   % ok: every sign holds at the entry
R(c >= 0 & sg(1)*sh(:,1) >= -1e-9 & sg(2)*sh(:,2) >= -1e-9) = 0;
end
