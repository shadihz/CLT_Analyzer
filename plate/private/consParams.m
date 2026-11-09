function t = consParams(p1,p2,L,g)
% Module: plate (private)  |  used by: plateConstraints
% parameters t in [0 1] of the points that represent the segment p1 -> p2: half-element spacing plus every mesh node on it
% (graded meshes are constrained exactly); one point for a point constraint
tol = g.tol; mesh = g.mesh; X = g.X; Y = g.Y;
if L < tol, t = 0; else, t = linspace(0,1,ceil(L/(0.5*min([mesh.dxv mesh.dyv])))+1); end
if L >= tol
    dv_ = p2 - p1; tn_ = ((X(:)-p1(1))*dv_(1) + (Y(:)-p1(2))*dv_(2))/(L*L);
    dn_ = hypot(X(:) - (p1(1) + tn_*dv_(1)), Y(:) - (p1(2) + tn_*dv_(2)));
    on_ = dn_ < tol & tn_ > -1e-9 & tn_ < 1 + 1e-9;
    t = uniquetol([t, min(max(tn_(on_),0),1)'],1e-12);
end
end
