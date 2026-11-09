function K = plateStiffnessE(P,g,ABDe)
% Module: plate (private)  |  used by: secantStep
% global stiffness with one ABD per element (E x 36); elements of one size and (within 1e-12) one ABD share their element matrix,
% so a uniform state costs one build; removed elements carry none
mesh = g.mesh; sc = max(abs(ABDe(:)));
[~,ia,grp] = unique([mesh.sizeId(:) round(ABDe/sc*1e12)],'rows');
Kall = zeros(400,numel(ia));
for q = 1:numel(ia)
    e = ia(q); s = mesh.sizes(mesh.sizeId(e),:);
    Ku = plateElemStiff(s(1),s(2),reshape(ABDe(e,:),6,6),P.As); Kall(:,q) = Ku(:);
end
K = sparse(g.iK,g.jK,reshape(Kall(:,grp).*g.aE,400*g.E,1),g.nd,g.nd);
end
