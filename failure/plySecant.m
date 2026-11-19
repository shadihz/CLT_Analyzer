function [ratio,gam] = plySecant(T,rp,e6)
% PLYSECANT  secant / initial shear modulus of every ply of every plate element from its centroid strains (roadmap E9).
%   [ratio,gam] = plySecant(T,rp,e6)  (gam: the mid-ply shear strains, E x n)  e6 (E x 6) = [eps0 kappa] per element; T: Ge (1 x n) initial ply moduli [MPa], te3 (n x 3) shear row
%   of the ply strain transformation, zm (1 x n) mid-ply z; rp (n x 2) Ramberg-Osgood [K n] per ply. The ply shear strain is the mean
%   of its bottom and top faces (= its mid-ply value), as in cltSecant, and the rule is core/secantShear.
% Module: failure (public)  |  used by: <plate>
n = numel(T.Ge); gam = zeros(size(e6,1),n);
for k = 1:n, gam(:,k) = (e6(:,1:3) + T.zm(k)*e6(:,4:6))*T.te3(k,:)'; end
ratio = secantShear(gam,T.Ge,rp);
end
