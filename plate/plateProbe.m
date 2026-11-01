function out = plateProbe(Res,v,kind,p1,p2,n)
% PLATEPROBE  value of a plate result field at a point or along a line (probe / path plot, roadmap C4).
%   out = plateProbe(Res,v,'node',[x y])            nodal field v, size (nx+1) x (ny+1): bilinear interpolation
%   out = plateProbe(Res,v,'elem',[x y])            element field v (E x 1): value of the element containing the point
%   out = plateProbe(Res,v,kind,[x1 y1],[x2 y2],n)  n equally spaced points on the line from p1 to p2
% out.s distance along the line [mm], out.x, out.y coordinates, out.v values (NaN outside the plate or in a cutout),
% out.elem element number (0 for nodal fields). Element values are CENTROID values: along a line they form a staircase,
% and values next to singularities (point loads, supports, re-entrant corners) depend on the mesh.
% Module: plate (public)  |  used by: <GUI>
if nargin < 5 || isempty(p2), p2 = p1; n = 1; end
if nargin < 6, n = 1; end
if n > 1, t = linspace(0,1,n); else, t = 0; end
x = p1(1) + t*(p2(1) - p1(1)); y = p1(2) + t*(p2(2) - p1(2));
out.s = t(:)*hypot(p2(1) - p1(1),p2(2) - p1(2)); out.x = x(:); out.y = y(:);
out.v = NaN(numel(x),1); out.elem = zeros(numel(x),1);
tol = 1e-9*max(Res.a,Res.b);
inside = x(:) >= -tol & x(:) <= Res.a + tol & y(:) >= -tol & y(:) <= Res.b + tol;
x = min(max(x(:),0),Res.a); y = min(max(y(:),0),Res.b);
switch kind
    case 'node'
        F = griddedInterpolant({Res.X(:,1),Res.Y(1,:)'},v,'linear','none');
        vq = F(x,y); out.v(inside) = vq(inside);
    case 'elem'
        nd = Res.nodes; xn = Res.X(:); yn = Res.Y(:);
        xmin = min(xn(nd),[],2); xmax = max(xn(nd),[],2); ymin = min(yn(nd),[],2); ymax = max(yn(nd),[],2);
        xc = (xmin + xmax)/2; yc = (ymin + ymax)/2;
        act = true(size(nd,1),1); if isfield(Res,'active'), act = Res.active(:); end
        for k = 1:numel(x)
            if ~inside(k), continue; end
            cand = find(x(k) >= xmin - tol & x(k) <= xmax + tol & y(k) >= ymin - tol & y(k) <= ymax + tol);
            if isempty(cand), continue; end
            [~,j] = min((xc(cand) - x(k)).^2 + (yc(cand) - y(k)).^2); e = cand(j);   % point on an element edge: nearest centroid
            out.elem(k) = e;
            if act(e), out.v(k) = v(e); end
        end
    otherwise
        error('plateProbe:kind','kind must be ''node'' or ''elem''.');
end
end
