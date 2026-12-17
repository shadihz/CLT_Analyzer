function K = plateStiffnessE(P,g,ABDe,Ase)
% Module: plate (private)  |  used by: secantStep, plateStiffness
% global stiffness with one ABD per element (E x 36) and, optionally, one As per element (E x 4, laminate zones X33; default P.As); elements of one size and (within 1e-12) one ABD share their element matrix,
% so a uniform state costs one build; removed elements carry none
mesh = g.mesh; if nargin < 4, Ase = repmat(P.As(:)',g.E,1); end
sc = max(abs(ABDe(:))); ss = max(abs(Ase(:)));
[~,ia,grp] = unique([mesh.sizeId(:) round(ABDe/sc*1e12) round(Ase/ss*1e12)],'rows');
Kall = zeros(400,numel(ia));
for q = 1:numel(ia)
    e = ia(q); s = mesh.sizes(mesh.sizeId(e),:);
    Ku = plateElemStiff(s(1),s(2),reshape(ABDe(e,:),6,6),reshape(Ase(e,:),2,2)); Kall(:,q) = Ku(:);
end
K = sparse(g.iK,g.jK,reshape(Kall(:,grp).*g.aE,400*g.E,1),g.nd,g.nd);
end
