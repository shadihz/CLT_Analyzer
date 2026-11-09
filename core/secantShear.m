function ratio = secantShear(gam,Ge,rp)
% SECANTSHEAR  secant / initial in-plane shear modulus of every ply from its shear strain (roadmap E3, E9; one rule for the laminate
% and the plate).
%   ratio = secantShear(gam,Ge,rp)  gam (E x n) engineering shear strain of each ply in its axes (one row per laminate state),
%   Ge (1 x n) initial shear modulus of each ply [MPa], rp (n x 2) Ramberg-Osgood [K n] per ply (shearLaw); NaN or K <= 0: linear
%   (ratio 1). Each ply is evaluated on its own, so a single state gives the same values as one shearLaw call per ply.
% Module: core (public)  |  used by: cltSecant, <plate>
ratio = ones(size(gam));
for k = find(all(isfinite(rp),2) & rp(:,1) > 0)'
    [~,Gs] = shearLaw(gam(:,k),Ge(k),rp(k,:)); ratio(:,k) = Gs/Ge(k);
end
end
