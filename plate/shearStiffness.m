function As = shearStiffness(R,L,kappa,varargin)
% Module: plate (public)  |  used by: <GUI>
% transverse shear stiffness [gxz;gyz] -> [Qx;Qy] from the material inputs G13, G23 (environment-adjusted, R.Me)
% Laminate with a sandwich core (material with Ez > 0, roadmap D2) or kappa = 'equilibrium': kappa is not used, the stiffness per direction comes from the equilibrium shear stress
% distribution of cylindrical bending, 1/As = int(g^2/G dz)/Dt^2, g(z) = int(Qbar*(z - zn) dz) from the bottom face. For one homogeneous layer this gives exactly 5/6 G h.
% kappa = 'abaqus' (roadmap X85): the ABAQUS rule (Theory Guide 3.6.8: bending about one axis with the other section forces zero, layer
% shear compliance, coupled K12; private abqShear); equals 'equilibrium' for cross-ply laminates, softer for angle plies.
% kappa = '3d' with the plate sides [a b] in mm as 4th input (roadmap X92): the ABAQUS-rule matrix scaled so that FSDT gives the exact
% 3-D cylindrical-bending deflection (cylBend3D, Pagano 1970) in x at a / h and in y at b / h (private shear3D).
if any(strcmp(kappa,{'abaqus','3d'})), As = namedShear(R,L,kappa,varargin{:}); return; end
nl = numel(L.t); q55 = zeros(nl,1); q44 = q55; As = zeros(2);
for k = 1:nl
    i = L.mat(k);
    G13 = R.Me.G13(i)*1e3; G23 = R.Me.G23(i)*1e3;
    c = cosd(R.th(k)); s = sind(R.th(k));
    q55(k) = G13*c^2 + G23*s^2; q44(k) = G23*c^2 + G13*s^2; q45 = (G13 - G23)*c*s;
    As = As + [q55(k) q45; q45 q44(k)]*(R.z(k+1) - R.z(k));
end
if ~ischar(kappa) && ~any(R.Me.Ez(L.mat) > 0), As = kappa*As; return; end
gp = [-sqrt(3/5) 0 sqrt(3/5)]/2; gw = [5 8 5]/18; fac = [1 1];                      % 3-point Gauss rule on a layer: g^2 is a polynomial of degree 4
for d = 1:2
    zn = R.B(d,d)/R.A(d,d); Dt = R.D(d,d) - R.B(d,d)^2/R.A(d,d); g0 = 0; I = 0; G = q55; if d == 2, G = q44; end
    for k = 1:nl
        z1 = R.z(k); dz = R.z(k+1) - z1; Qk = R.Qb(d,d,k);
        for p = 1:3
            zg = z1 + (gp(p) + 0.5)*dz; g = g0 + Qk*((zg - zn)^2 - (z1 - zn)^2)/2; I = I + gw(p)*dz*g^2/G(k);
        end
        g0 = g0 + Qk*((R.z(k+1) - zn)^2 - (z1 - zn)^2)/2;
    end
    fac(d) = (Dt^2/I)/As(d,d);
end
As = As.*[fac(1) sqrt(fac(1)*fac(2)); sqrt(fac(1)*fac(2)) fac(2)];
end
