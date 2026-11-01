function I = plateInertia(R,L,M)
% Module: plate (public)  |  used by: <GUI>
% mass per unit area: I0 = int rho dz, I1 = int rho z dz, I2 = int rho z^2 dz   [tonne/mm^2, ...]
I = zeros(1,3);
for k = 1:numel(L.t)
    rho = M.rho(L.mat(k))*1e-12;                 % kg/m^3 -> tonne/mm^3
    z1 = R.z(k); z2 = R.z(k+1);
    I(1) = I(1) + rho*(z2 - z1);
    I(2) = I(2) + rho*(z2^2 - z1^2)/2;
    I(3) = I(3) + rho*(z2^3 - z1^3)/3;
end
end
