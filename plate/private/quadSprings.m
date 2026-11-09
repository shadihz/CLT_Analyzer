function springF = quadSprings(F,T,Up,free,inpl,ks,nd)
% Module: plate (private)  |  used by: plateSolveQ
% in-plane loads must be carried by constraints, not by the weak springs: springF = their global force; an error when they carry
% a real share of the net in-plane load
Fsp = zeros(nd,1); Fsp(free(inpl)) = ks*Up(free(inpl)); Fsp = T*Fsp; springF = [sum(Fsp(1:5:end)) sum(Fsp(2:5:end))];
Lip = [sum(F(1:5:end)) sum(F(2:5:end))];
if norm(Lip) > 1e-9*(1 + norm(F)) && norm(springF) > 1e-3*norm(Lip)
    error('plateSolveQ:inplane','In-plane loads (net Fx = %.4g N, Fy = %.4g N) are not carried by any in-plane constraint - only the weak stabilisation springs hold the plate. Constrain u and v on a support (type "Fixed (all DOF)" or "In-plane fixed (u,v)"); note that "Clamped" locks only w, bx, by.',Lip(1),Lip(2));
end
end
