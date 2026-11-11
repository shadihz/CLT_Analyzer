function out = plateProbeQ(Res,v,kind,p1,p2,n)
% PLATEPROBEQ  value of a result field at a point or along a line on a quadrilateral mesh (probe / path plot, roadmap C4 for roadmap B3 meshes).
%   out = plateProbeQ(Res,v,'node',[x y])             nodal field v (nn x 1): isoparametric interpolation in the element that contains the point
%   out = plateProbeQ(Res,v,'elem',[x y])             element field v (E x 1): value of the element containing the point
%   out = plateProbeQ(Res,v,kind,[x1 y1],[x2 y2],n)   n equally spaced points on the line
% Same output fields as plateProbe; NaN outside the plate or inside the hole. Element values are centroid values.
% Module: plate (public)  |  used by: <GUI>
if nargin < 5 || isempty(p2), p2 = p1; n = 1; end
if nargin < 6, n = 1; end
[out,x,y] = probePoints(p1,p2,n);                                 % n points on the line p1 -> p2, values NaN
m = Res.mesh; X = m.X; q = m.quads; tol = 1e-9*max(Res.a,Res.b);
xmin = min(reshape(X(q,1),[],4),[],2); xmax = max(reshape(X(q,1),[],4),[],2); ymin = min(reshape(X(q,2),[],4),[],2); ymax = max(reshape(X(q,2),[],4),[],2);
if ~any(strcmp(kind,{'node','elem'})), error('plateProbeQ:kind','kind must be ''node'' or ''elem''.'); end
if isfield(m,'type') && strcmp(m.type,'tri3'), out = probeTri(out,m,v,kind,x,y,tol); return; end   % triangles: barycentric (roadmap X51)
for k = 1:numel(x)
    cand = find(x(k) >= xmin - tol & x(k) <= xmax + tol & y(k) >= ymin - tol & y(k) <= ymax + tol);
    best = 0; bxi = 0; bet = 0; bd = Inf;
    for e = cand'
        xy = X(q(e,:),:); xi = 0; et = 0; ok = true;
        for it = 1:30
            [N,Nxi,Net] = plateQuadShape(xi,et); J = [Nxi*xy(:,1), Nxi*xy(:,2); Net*xy(:,1), Net*xy(:,2)];
            res = [N*xy(:,1) - x(k); N*xy(:,2) - y(k)]; dd = J'\(-res); xi = xi + dd(1); et = et + dd(2);
            if norm(dd) < 1e-12, break; end
            if it == 30, ok = false; end
        end
        if ok
            d = max(abs([xi et])); if d < bd, bd = d; best = e; bxi = xi; bet = et; end
        end
    end
    if best > 0 && bd <= 1 + 1e-7
        out.elem(k) = best;
        if strcmp(kind,'node'), out.v(k) = plateQuadShape(bxi,bet)*v(q(best,:)); else, out.v(k) = v(best); end
    end
end
end
