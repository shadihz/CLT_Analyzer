function N = plateSPR(m,V)
% PLATESPR  nodal values from element-centre values by superconvergent patch recovery on a general mesh (roadmap X52).
%   N = plateSPR(m,V)   m = mesh of plateSolveQ (4-node, 9-node or triangle), V = E x k values at the element centres (m.xc, m.yc),
%   for example the generalised strains or the resultants. N = nn x k values at the nodes.
%   Zienkiewicz and Zhu 1992: around every interior corner node a plane a1 + a2 x + a3 y is fitted by least squares to the values
%   of the elements that meet there (the patch; at least three elements); that node takes the value of its own patch. Boundary
%   nodes, and the mid-side and centre nodes of 9-node elements, take the average of the planes of all patches that contain them
%   (their Section 2.3: boundary values from interior patches). A node in no patch (a corner element with all nodes on the boundary)
%   takes the plane of the nearest patch; without any patch (a mesh one element thick) the mean of
%   its elements. The element centre is the superconvergent point of the linear triangle and the bilinear quadrilateral; for the
%   9-node element it is only one sample per element, so the gain is smaller there.
% Module: plate (public)  |  used by: plateErrorQ, validation
E = m.E; nn = m.nn; if size(V,1) ~= E, error('plateSPR:size','Give one row of values per element (%d rows).',E); end
C = quadElementType(m); Cc = m.quads; if size(C,2) == 3, Cc = C; end               % corner nodes (the triangle's m.quads repeats a node)
nc = size(Cc,2); ed = sort([reshape(Cc,[],1) reshape(Cc(:,[2:nc 1]),[],1)],2); [u,~,j] = unique(ed,'rows');
bnd = false(nn,1); bnd(u(accumarray(j,1) == 1,:)) = true;                          % an edge that belongs to one element is on the boundary
Ic = sparse(Cc(:),repmat((1:E)',nc,1),1,nn,E) > 0; Ia = sparse(C(:),repmat((1:E)',size(C,2),1),1,nn,E) > 0;
own = false(nn,1); N = zeros(nn,size(V,2)); acc = N; num = zeros(nn,1); hs = sqrt(mean(m.area)); pl = zeros(3,size(V,2),nn);
for p = find(~bnd & sum(Ic,2) >= 3)'
    el = find(Ic(p,:)); P = [ones(numel(el),1) (m.xc(el) - m.X(p,1))/hs (m.yc(el) - m.X(p,2))/hs];
    if rank(P) < 3, continue; end
    A = P\V(el,:); N(p,:) = A(1,:); own(p) = true; pl(:,:,p) = A;
    nd = unique(C(el,:)); acc(nd,:) = acc(nd,:) + [ones(numel(nd),1) (m.X(nd,1) - m.X(p,1))/hs (m.X(nd,2) - m.X(p,2))/hs]*A; num(nd) = num(nd) + 1;
end
av = ~own & num > 0; N(av,:) = acc(av,:)./num(av);
io = find(own);
for p = find(~own & num == 0)'                                                      % in no patch: the plane of the nearest patch
    if isempty(io), N(p,:) = mean(V(Ia(p,:),:),1); continue; end
    [~,k] = min(hypot(m.X(io,1) - m.X(p,1),m.X(io,2) - m.X(p,2))); q = io(k); N(p,:) = [1 (m.X(p,:) - m.X(q,:))/hs]*pl(:,:,q);
end
end
