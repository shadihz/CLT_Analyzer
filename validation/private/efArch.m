function E = efArch(L,D,A,e,pf)
% exact von Karman antisymmetric branch of a shallow sinusoidal arch (group EF, roadmap X102): the arch of edArch (span L, pinned
% immovable ends, initial shape e sin(pi x / L), uniform pressure p towards the chord, sine series of 200 odd terms). On the branch the
% axial force stays at the Euler load of the antisymmetric mode, N = -D (2 pi / L)^2, the odd amplitudes are linear in p and a2^2
% follows from compatibility (A / 4) (sum k_n^2 a_n^2 + k_2^2 a2^2 - k_1^2 e^2) = N. Own derivation, independent of the solver.
% E.pb / E.pr = pressure at the bifurcation (a1 > 0) and where the branch meets the symmetric path again (a1 < 0); E.loop = [d; p;
% |a2|] along the branch (d = midspan deflection towards the chord, a2 = amplitude of sin(2 pi x / L)); E.lim = symmetric limit
% points of edArch; E.dF = midspan deflection at the pressure pf on the inverted symmetric branch
n = (1:2:399)'; k = n*pi/L; c = 4./(n*pi); s = sin(n*pi/2); k2 = 2*pi/L; Nb = -D*k2^2; g = D*k.^4 + Nb*k.^2;
pa = @(a) (D*k(1)^4*e - g(1)*a)/c(1);
an = @(a) [a; -pa(a)*c(2:end)./g(2:end)];
a2sq = @(a) (4*Nb/A + k(1)^2*e^2 - sum(k.^2.*an(a).^2))/k2^2;
ab = fzero(a2sq,[0 e]); ar = fzero(a2sq,[-e 0]); a = ab + (ar - ab)*(1 - cos(pi*(0:4000)/4000))/2;   % dense at the square-root ends
E.pb = pa(ab); E.pr = pa(ar);
E.loop = [arrayfun(@(x) e - sum(an(x).*s),a); arrayfun(pa,a); sqrt(max(arrayfun(a2sq,a),0))];
[dc,pc,E.lim] = edArch(L,D,A,e); i = find(dc > E.lim(2,2),1); E.dF = interp1(pc(i:end),dc(i:end),pf);
end
