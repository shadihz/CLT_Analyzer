function [symGeom,antisym] = layupSymmetry(L,h)
% Module: core (private)  |  used by: classifyLaminate
% geometric symmetry of the layup about the midplane (same material and thickness, angle th(k) = th(n+1-k)), antisymmetry
% (th(k) = -th(n+1-k)); angles compared modulo 180 deg
n = numel(L.t); th = L.th(:); t = L.t(:); m = L.mat(:);
wrap = @(x) abs(mod(x+90,180)-90);            % distance to nearest multiple of 180 deg
symGeom = true; antisym = true;
for k = 1:n
    j = n+1-k;
    same = (m(k) == m(j)) && abs(t(k)-t(j)) < 1e-9*h;
    symGeom = symGeom && same && wrap(th(k)-th(j)) < 1e-6;
    antisym = antisym && same && wrap(th(k)+th(j)) < 1e-6;
end
end
