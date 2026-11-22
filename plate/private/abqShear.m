function K = abqShear(R,L)
% Module: plate (private)  |  used by: shearStiffness
% transverse shear stiffness [Qx;Qy] = K [gxz;gyz] by the ABAQUS rule (Theory Guide 2016, 3.6.8): bending about one axis with all other
% section forces zero (column 4 / 5 of the 6 x 6 section flexibility H = ABD^-1), sigma_xx(z) = Qbar(1,:) (H(1:3,4) + z H(4:6,4)) per
% unit Mxx, tau_xz(z) = -int_bottom^z d sigma_xx/dx dz per unit Vx (dMxx/dx = Vx); same for y with row 2 and column 5;
% F^s_ab = sum int g_a g_b F^i_ab dz, F^i = layer transverse-shear flexibility (rotated, full 2 x 2); K = (F^s)^-1. No f_p factor.
H = inv(R.ABD); nl = numel(L.t); gp = [-sqrt(3/5) 0 sqrt(3/5)]/2; gw = [5 8 5]/18;
g0 = [0 0]; Fs = zeros(2);
for k = 1:nl
    i = L.mat(k); G13 = R.Me.G13(i)*1e3; G23 = R.Me.G23(i)*1e3; c = cosd(R.th(k)); s = sind(R.th(k));
    Fi = inv([G13*c^2 + G23*s^2, (G13 - G23)*c*s; (G13 - G23)*c*s, G23*c^2 + G13*s^2]);
    z1 = R.z(k); z2 = R.z(k+1); Q = R.Qb(:,:,k);
    b1 = [Q(1,:)*H(1:3,4), Q(2,:)*H(1:3,5)]; b2 = [Q(1,:)*H(4:6,4), Q(2,:)*H(4:6,5)];   % sigma = b1 + z b2 per unit M (x, y)
    gz = @(z) g0 - (b1*(z - z1) + b2*(z^2 - z1^2)/2);                                   % tau per unit V at z in layer k
    for p = 1:3
        g = gz(z1 + (gp(p) + 0.5)*(z2 - z1)); Fs = Fs + gw(p)*(z2 - z1)*(g'*g).*Fi;
    end
    g0 = gz(z2);
end
K = inv(Fs);
end
