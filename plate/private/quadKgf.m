function Kgf = quadKgf(m,N0,T,free)
% Module: plate (private)  |  used by: quadBuckle
% geometric stiffness of the prestress N0 on the free DOF (edge frames), symmetric
[~,Kg] = quadMG(m,[],N0); Kgp = T'*Kg*T; Kgf = Kgp(free,free); Kgf = (Kgf + Kgf')/2;
end
