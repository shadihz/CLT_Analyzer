function [d,good] = nlArcRoot(DU,dr,q,dl)
% Module: plate (private)  |  used by: nlArcStep
% load-factor correction d of an arc-length iteration (Crisfield 1981): |DU + dr + d q| = dl, a quadratic in d; of the two roots the
% one whose new increment points closest to the current one DU (largest dot product). good false for complex roots (no real d)
v = DU + dr; a = q'*q; b = 2*(q'*v); cc = v'*v - dl^2; disc = b^2 - 4*a*cc;
good = isfinite(disc) && disc >= 0; d = 0;
if ~good, return; end
d2 = (-b + [-1 1]*sqrt(disc))/(2*a);
[~,i] = max(v'*DU + d2*(q'*DU)); d = d2(i);
end
