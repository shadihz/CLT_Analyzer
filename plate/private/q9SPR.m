function N = q9SPR(m,rg,xg,Nc)
% Module: plate (private)  |  used by: plateErrorQ
% patch recovery for 9-node meshes (Zienkiewicz and Zhu 1992 Part 1: sampling at the 2 x 2 Gauss points, quadratic fit): around
% every interior corner node a quadratic in x, y is fitted by least squares to the element values rg{g} at the points xg{g}
% (g = 1..4) of the elements that meet there; that node takes its own patch value, the other nodes the mean of the patches that
% contain them; a node in no patch (a mesh one element thick) keeps Nc, the recovery from the element centres (plateSPR)
E = m.E; nn = m.nn; k = size(rg{1},2); Cc = m.quads; hs = sqrt(mean(m.area));
ed = sort([Cc(:) reshape(Cc(:,[2 3 4 1]),[],1)],2); [u,~,j] = unique(ed,'rows'); bnd = false(nn,1); bnd(u(accumarray(j,1) == 1,:)) = true;
Ic = sparse(Cc(:),repmat((1:E)',4,1),1,nn,E) > 0; X = cat(3,xg{:}); V = cat(3,rg{:});
N = Nc; acc = zeros(nn,k); num = zeros(nn,1); own = false(nn,1);
for p = find(~bnd & sum(Ic,2) >= 2)'
    el = find(Ic(p,:)); b = @(Y) [ones(size(Y,1),1) (Y - m.X(p,:))/hs, ((Y - m.X(p,:))/hs).^2, prod(Y - m.X(p,:),2)/hs^2];
    A = b(reshape(permute(X(el,:,:),[1 3 2]),[],2))\reshape(permute(V(el,:,:),[1 3 2]),[],k);
    nd = unique(m.elems(el,:)); acc(nd,:) = acc(nd,:) + b(m.X(nd,:))*A; num(nd) = num(nd) + 1; N(p,:) = A(1,:); own(p) = true;
end
av = ~own & num > 0; N(av,:) = acc(av,:)./num(av);
end
