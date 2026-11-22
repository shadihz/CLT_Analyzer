function Kc = nlShearTangent(d,d0,gp,c0,T,dr,gl)
% Module: plate (private)  |  used by: plateNLAssemble, plateNLAssembleQ
% consistent-tangent part of nonlinear in-plane shear with large deflection (roadmap X43; any element since X44): the element force
% f(d, r(gamma(d))) depends on the ply secant ratios r of the centre shear strains, so df/dd gains sum_k dr_k v_k w_k' with
% v_k = int Bbar' C_k eps dA (force per unit ratio of ply k, C_k its ABD part) and w_k = d gamma_k / d d = [te3_k, zm_k te3_k] Bbar(centre)
% (von Karman rows included). d: E x ne element displacements, dr: E x n slopes (secantSlope); gp(q) per integration point: B
% (6 x ne, one matrix or E pages), G1, G2 (w,x and w,y rows: 1 x ne or E x ne), w (weight: scalar or E x 1); c0: B, G1, G2 at the
% element centre; d0: element DOF of the initial imperfection (zeros without; X79); gl: finite membrane strain (X86: glTerms, glAdd).
% Kc: ne x ne x E.
[E,ne] = size(d); n = numel(T.Ge); V = zeros(E,ne,n); dc = reshape(d.',ne,1,E);
for q = 1:numel(gp)
    g = gp(q); [tx,ty,vk] = vkTotal(sum(d.*g.G1,2),sum(d.*g.G2,2),d0,g.G1,g.G2);
    [vg,F] = glTerms(d,g.G1,g.G2,gl); e = reshape(pagemtimes(g.B,dc),6,E).'; e(:,1:3) = e(:,1:3) + vk + vg;
    for k = 1:n
        s = e*reshape(T.C(:,k),6,6)'; sB = reshape(pagemtimes(reshape(s.',1,6,E),g.B),ne,E).';
        V(:,:,k) = V(:,:,k) + g.w.*(sB + (tx.*s(:,1) + ty.*s(:,3)).*g.G1 + (ty.*s(:,2) + tx.*s(:,3)).*g.G2 + glAdd(F,s));
    end
end
[tx,ty] = vkTotal(sum(d.*c0.G1,2),sum(d.*c0.G2,2),d0,c0.G1,c0.G2); B0 = permute(c0.B,[3 2 1]);   % rows of B at the centre: (1 or E) x ne x 6
[~,Fc] = glTerms(d,c0.G1,c0.G2,gl); [~,R1,R2,R3] = glAdd(Fc,zeros(E,3));   % u, v rows of finite membrane strain (X86; 0 without)
Rm = {B0(:,:,1) + tx.*c0.G1 + R1, B0(:,:,2) + ty.*c0.G2 + R2, B0(:,:,3) + ty.*c0.G1 + tx.*c0.G2 + R3};   % membrane rows of Bbar (E x ne each)
Kc = zeros(ne,ne,E);
for k = 1:n
    t = T.te3(k,:); W = t(1)*Rm{1} + t(2)*Rm{2} + t(3)*Rm{3} + T.zm(k)*(t(1)*B0(:,:,4) + t(2)*B0(:,:,5) + t(3)*B0(:,:,6));
    Kc = Kc + pagemtimes(permute(dr(:,k).*V(:,:,k),[2 3 1]),permute(W,[3 2 1]));
end
end
