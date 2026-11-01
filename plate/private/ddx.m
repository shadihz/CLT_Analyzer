function D = ddx(A,xc)
% Module: plate (private)  |  used by: plateRecover
% derivative along dimension 1 at the element centroids xc (vector of centroid coordinates, or a scalar uniform spacing).
% NaN entries (removed elements) are skipped: central difference where both neighbours exist, one-sided next to a cutout
% or at the plate edge. Identical to gradient() on a uniform mesh without cutouts; valid for graded meshes.
n1 = size(A,1); n2 = size(A,2);
if isscalar(xc), xc = xc*(1:n1)'; end
Xc = repmat(xc(:),1,n2); Xp = [Xc(2:end,:); nan(1,n2)]; Xm = [nan(1,n2); Xc(1:end-1,:)];
Ap = [A(2:end,:); nan(1,n2)]; Am = [nan(1,n2); A(1:end-1,:)];
hp = Xp - Xc; hm = Xc - Xm;                                                % three-point formula: exact for quadratics, equals the central difference when hp = hm
D = (hm.^2.*Ap - hp.^2.*Am + (hp.^2 - hm.^2).*A)./(hp.*hm.*(hp + hm));
fw = isnan(D) & ~isnan(Ap) & ~isnan(A); D(fw) = (Ap(fw) - A(fw))./(Xp(fw) - Xc(fw));
bw = isnan(D) & ~isnan(Am) & ~isnan(A); D(bw) = (A(bw) - Am(bw))./(Xc(bw) - Xm(bw));
iso = isnan(D) & ~isnan(A); D(iso) = 0;
end
