function out = probeTri(out,m,v,kind,x,y,tol)
% Module: plate (private)  |  used by: plateProbeQ
% probe on a triangle mesh: the element that contains each point (barycentric coordinates >= 0), linear interpolation of a nodal
% field or the element value; NaN outside the mesh (outside the outline, inside a hole)
T = m.elems; X1 = m.X(T(:,1),:); d2 = m.X(T(:,2),:) - X1; d3 = m.X(T(:,3),:) - X1; dt = d2(:,1).*d3(:,2) - d2(:,2).*d3(:,1);
for k = 1:numel(x)
    px = x(k) - X1(:,1); py = y(k) - X1(:,2);
    s = (px.*d3(:,2) - py.*d3(:,1))./dt; t = (d2(:,1).*py - d2(:,2).*px)./dt; b = min([1 - s - t, s, t],[],2);
    [bm,e] = max(b);
    if bm < -tol/sqrt(mean(m.area)), continue; end
    out.elem(k) = e;
    if strcmp(kind,'node'), out.v(k) = [1 - s(e) - t(e), s(e), t(e)]*v(T(e,:)); else, out.v(k) = v(e); end
end
end
