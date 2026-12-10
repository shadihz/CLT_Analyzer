function [fi,KT] = nlFree(uf,free,nd,mesh,ABD,As,act,edof,Kc,U0t)
% Module: plate (private)  |  used by: plateStaticSolve, quadSolve
% von Karman internal force and tangent on the free DOF (roadmap X60: large-deflection transient), as plateNLSolve assembles them:
% grid (plateNLAssemble) or general mesh with mesh.pre (plateNLAssembleQ); Kc = constant part (weak springs, constraint penalties); U0t prescribed displacement at this time (X96)
U = zeros(nd,1); if nargin > 9, U = U0t; end; U(free) = uf;
if isfield(mesh,'pre'), [f,K] = plateNLAssembleQ(U,mesh,ABD,As,act,edof); else, [f,K] = plateNLAssemble(U,mesh,ABD,As,act,edof); end
fi = f(free) + Kc*uf; KT = K(free,free) + Kc;
end
