function [d,p,lim] = edArch(L,D,A,e)
% exact von Karman path of a shallow sinusoidal arch (group ED, roadmap X91): plate strip in cylindrical bending, span L, pinned
% immovable ends, initial shape e sin(pi x / L), uniform pressure p towards the chord. D w'''' - N w'' = q with the constant axial
% force N = (A / 2L) int (w,x^2 - w0,x^2) dx; sine series (200 odd terms), parametrised by the first amplitude a1 (e ... -2 e): for
% each a1 the axial force N solves the compatibility condition. d = midspan deflection towards the chord, p the pressure along the
% path; lim = [p d] of the upper and lower limit points (fminbnd on the path). Independent of the solver; checked against Fung and
% Kaplan 1952 (NACA TN 2840) in row ED1.
n = (1:2:399)'; k = n*pi/L; c = 4./(n*pi); s = sin(n*pi/2);
a1 = linspace(e,-2*e,3001); p = zeros(size(a1)); d = p;
for i = 1:numel(a1), [p(i),d(i)] = edPoint(a1(i)); end
[~,iu] = max(p(1:find(a1 < 0,1))); [~,il] = min(p(iu:end)); il = il + iu - 1;
au = fminbnd(@(a) -edPoint(a),a1(iu + 1),a1(iu - 1)); al = fminbnd(@(a) edPoint(a),a1(il + 1),a1(il - 1));
[pu,du] = edPoint(au); [pl,dl] = edPoint(al); lim = [pu du; pl dl];
    function [pp,dd] = edPoint(a)
        pf = @(N) (D*k(1)^4*e - (D*k(1)^4 + N*k(1)^2)*a)/c(1);
        f = @(N) A/4*(k(1)^2*a^2 + sum(k(2:end).^2.*(pf(N)*c(2:end)./(D*k(2:end).^4 + N*k(2:end).^2)).^2)) - A/4*k(1)^2*e^2 - N;
        N = fzero(f,[-D*k(2)^2*(1 - 1e-9), 1e3*D*k(1)^2]); pp = pf(N);
        an = -pp*c./(D*k.^4 + N*k.^2); an(1) = a; dd = e - sum(an.*s);
    end
end
