function springF = plateSprings(P,U,F,uv,ks)
% Module: plate (private)  |  used by: plateSolve
% in-plane loads must be carried by constraints, not by the weak stabilisation springs (uv spring DOF, ks spring stiffness):
% springF = force the springs exert on the plate; an error when they carry a real share of the net in-plane load
springF = [0 0];
if P.stab
    ux = uv(mod(uv-1,5) == 0); vy = uv(mod(uv-1,5) == 1);
    springF = -ks*[sum(U(ux)) sum(U(vy))];
end
Lip = [sum(F(1:5:end)) sum(F(2:5:end))];
if norm(Lip) > 1e-9*(1+norm(F)) && norm(springF) > 1e-3*norm(Lip)
    error(['In-plane loads (net Fx = %.4g N, Fy = %.4g N) are not carried by any in-plane constraint - only the weak ' ...
        'stabilisation springs hold the plate, so the displacements and stresses would be meaningless. Constrain u and v ' ...
        'on a support (type "Fixed (all DOF)" or "In-plane fixed (u,v)"); note that "Clamped" locks only w, bx, by.'],Lip(1),Lip(2));
end
end
