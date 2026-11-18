function M = mat3D(name,E1,E2,G12,G23,n12,n23)
% transversely isotropic ply for the free-edge rows: E3 = E2, G13 = G12, nu13 = nu12, given G23 and nu23
M = isotropicMaterial(name,E1,n12,1); M.E1 = E1; M.E2 = E2; M.G12 = G12; M.G13 = G12; M.G23 = G23; M.nu12 = n12; M.nu23 = n23;
end
