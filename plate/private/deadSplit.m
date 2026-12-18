function [Kl,Ka] = deadSplit(Kf,Kg,Kgw,id)
% Module: plate (private)  |  used by: plateBuckling, quadBuckle
% dead weight in the buckling analysis (P.gravDead, roadmap X105): the geometric stiffness of the weight Kgw stays with K and the load
% factor acts on the other loads only, (K + Kgw) phi = -lambda (Kg - Kgw) phi; refused when no other load is left or when the weight
% alone buckles the plate (K + Kgw not positive definite)
Ka = Kf + Kgw; Kl = Kg - Kgw;
if max(abs(Kl),[],'all') <= 1e-9*max(abs(Kg),[],'all')
    error([id ':gravDead'],'With the weight held (dead weight) there is no other in-plane load for the buckling factor: add one, or switch the dead weight off.');
end
[~,p] = chol((Ka + Ka')/2);
if p, error([id ':gravDead'],'The weight alone buckles the plate (it is above its own critical weight): no factor on the other loads exists.'); end
end
