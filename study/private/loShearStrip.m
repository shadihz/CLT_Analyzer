function lam = loShearStrip(Dv,b,Nxy,lamN,isBound)
% Module: study (private)  |  used by: loBuckle
% Jing et al. 2015 (Compos Struct 121): shear factor of the infinitely long strip of width b, Eq. 14, with beta_1 against
% Gamma = sqrt(D11 D22)/(D12+2D66) from Liu et al. 2000 Table 1 (linear in Gamma up to 40, then linear in 1/Gamma to 8.13 at inf),
% combined with the normal modal factors lamN by Eq. 24 (1/lam_c = 1/lam_n + 1/lam_s^2) and Eq. 25 (lam = min(|lam_s|, lam_c)), as printed.
% Dv = [D11 D12+2D66 D22]. isBound: the largest beta_1 and the larger Eq. 14 form (each grows with D): an upper bound for the search.
Gt = [0 0.2 0.5 1 2 3 5 10 20 40]; Bt = [11.71 11.80 12.20 13.17 10.80 9.95 9.25 8.70 8.40 8.25]; Binf = 8.13;
f = [(Dv(1)*Dv(3)^3)^0.25, sqrt(Dv(3)*Dv(2))];                                      % Eq. 14: Gamma >= 1, Gamma <= 1
Gam = sqrt(Dv(1)*Dv(3))/Dv(2);
if isBound
    beta = max(Bt); g = max(f);
elseif Gam <= 40
    beta = interp1(Gt,Bt,Gam); g = f(1 + (Gam < 1));
else
    beta = Binf + (Bt(end) - Binf)*40/Gam; g = f(1);
end
ls = 4*beta*g/(b^2*abs(Nxy));
lam = min([ls; 1./(1./lamN(:) + 1/ls^2)]);
end
