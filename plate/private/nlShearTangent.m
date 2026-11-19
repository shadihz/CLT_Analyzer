function Kc = nlShearTangent(d,hx,hy,T,dr)
% Module: plate (private)  |  used by: plateNLAssemble
% consistent-tangent part of nonlinear in-plane shear with large deflection (roadmap X43), elements of one size: the element force
% f(d, r(gamma(d))) depends on the ply secant ratios r of the centroid shear strains, so df/dd gains sum_k dr_k v_k w_k' with
% v_k = int Bbar' C_k eps dA (force per unit ratio of ply k, C_k its ABD part) and w_k = d gamma_k / d d = [te3_k, zm_k te3_k] Bbar(0,0)
% (von Karman rows included). d: Eq x 20 element displacements, dr: Eq x n slopes (secantSlope). Kc: 20 x 20 x Eq.
[Eq,~] = size(d); n = numel(T.Ge); gp = 1/sqrt(3); V = zeros(Eq,20,n);
for xi = [-gp gp]
    for et = [-gp gp]
        [Bmb,tx,ty,G1,G2] = vkTerms(d,xi,et,hx,hy);
        e = [d*Bmb(1:3,:)' + 0.5*[tx.^2, ty.^2, 2*tx.*ty], d*Bmb(4:6,:)'];
        for k = 1:n
            s = e*reshape(T.C(:,k),6,6)';
            V(:,:,k) = V(:,:,k) + hx*hy*(s*Bmb + (tx.*s(:,1) + ty.*s(:,3))*G1 + (ty.*s(:,2) + tx.*s(:,3))*G2);
        end
    end
end
[B0,tx,ty,G1,G2] = vkTerms(d,0,0,hx,hy);
Rm = {B0(1,:) + tx.*G1, B0(2,:) + ty.*G2, B0(3,:) + ty.*G1 + tx.*G2};   % membrane rows of Bbar at the centroid (Eq x 20 each)
Kc = zeros(20,20,Eq);
for k = 1:n
    t = T.te3(k,:); W = t(1)*Rm{1} + t(2)*Rm{2} + t(3)*Rm{3} + T.zm(k)*(t*B0(4:6,:));
    Kc = Kc + pagemtimes(permute(dr(:,k).*V(:,:,k),[2 3 1]),permute(W,[3 2 1]));
end
end
