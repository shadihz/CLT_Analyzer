function cls = blSym(R,L,r)
% symmetry class of each mode of a square plate L x L (group BZ): 'S' or 'A' about x = L/2 and about y = L/2, from w at 12 points on a
% circle of radius r around the centre and at their mirror images
X = R.mesh.X; w = R.modal.U(3:5:end,:); th = (0:11)*pi/6; xs = L/2 + r*cos(th); ys = L/2 + r*sin(th); sa = 'AS'; cls = strings(1,size(w,2));
for k = 1:size(w,2)
    F = scatteredInterpolant(X(:,1),X(:,2),w(:,k)); w0 = F(xs,ys);
    cls(k) = string(sa(1 + ([dot(w0,F(L - xs,ys)) dot(w0,F(xs,L - ys))] > 0)));
end
end
