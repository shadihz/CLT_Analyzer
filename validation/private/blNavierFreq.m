function om = blNavierFreq(ABD,As,a,I,m,n,keep)
% lowest circular frequency of the Navier term (m, n) of the same plate; I = [I0 I1 I2] with I1 = 0; keep = [in-plane, w, rotary] inertia on (1) or off (0)
S = blNavierS(ABD,As,m*pi/a,n*pi/a); Mm = diag([I(1)*keep(1) I(1)*keep(1) I(1)*keep(2) I(3)*keep(3) I(3)*keep(3)]); d = eig(S,Mm); om = sqrt(min(d(isfinite(d) & d > 0)));
end
