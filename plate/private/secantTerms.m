function T = secantTerms(R,L)
% Module: plate (private)  |  used by: plateSecant, secantRecover
% the part of the laminate stiffness that follows the ply shear moduli (roadmap E9). Q66 enters Qbar linearly, so a ply with secant
% ratio r has Qbar_s = Qbar + (r - 1) G12 D(theta), D = Qbar of a unit Q66 (built as in cltAnalyze; it has no hygrothermal part
% because the free strain has no shear in the ply axes). T: Ge (1 x n) initial ply moduli [MPa], Dq (3 x 3 x n) = Ge D,
% C (36 x n) the ABD part of each ply per unit (r - 1), te3 (n x 3) ply shear row of the strain transformation, zm (1 x n) mid-ply z,
% ABD0 (1 x 36) initial ABD
n = numel(L.t); z = R.z(:); T.Ge = zeros(1,n); T.Dq = zeros(3,3,n); T.C = zeros(36,n); T.te3 = zeros(n,3); T.zm = (z(1:n) + z(2:n+1))'/2;
for k = 1:n
    c = cosd(R.th(k)); s = sind(R.th(k));
    Tk  = [c^2, s^2, 2*c*s; s^2, c^2, -2*c*s; -c*s, c*s, c^2-s^2];
    Tek = [c^2, s^2, c*s; s^2, c^2, -c*s; -2*c*s, 2*c*s, c^2-s^2];
    Dk = (Tk\diag([0 0 1]))*Tek; Dk = (Dk + Dk')/2;
    T.Ge(k) = R.Me.G12(L.mat(k))*1e3; T.Dq(:,:,k) = T.Ge(k)*Dk; T.te3(k,:) = Tek(3,:);
    dz1 = z(k+1) - z(k); dz2 = (z(k+1)^2 - z(k)^2)/2; dz3 = (z(k+1)^3 - z(k)^3)/3;
    Ck = [T.Dq(:,:,k)*dz1, T.Dq(:,:,k)*dz2; T.Dq(:,:,k)*dz2, T.Dq(:,:,k)*dz3]; T.C(:,k) = Ck(:);
end
T.ABD0 = R.ABD(:)';
end
