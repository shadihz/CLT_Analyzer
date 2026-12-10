function [un,fin] = nmNewton(nl,u,v,a,Ft,M,C,dt,ft)
% Module: plate (private)  |  used by: plateNewmark
% one Newmark step (average acceleration) with large deflection: Newton iterations on R = Ft - fint(un) - M an - C vn, tangent
% KT + 4/dt^2 M + 2/dt C (roadmap X60); nl.f(u,ft) = [fint, KT] on the free DOF at load factor ft, nl.tol relative residual, nl.maxit iterations
un = u;
for it = 1:nl.maxit
    [fin,KT] = nl.f(un,ft); an = 4/dt^2*(un - u) - 4/dt*v - a; vn = v + dt/2*(a + an);
    R = Ft - fin - M*an - C*vn;
    if norm(R) <= nl.tol*max([norm(Ft) norm(fin) eps]), return; end
    un = un + (KT + 4/dt^2*M + 2/dt*C)\R;
end
error('plateSolve:nlTransient','The large-deflection time step did not converge in %d iterations: reduce the time step.',nl.maxit);
end
