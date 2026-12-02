function ttl = plvSolidField(ax,m,pr,s,Sd,ttl)
% PLVSOLIDFIELD  real thickness coloured by field: ply fields (12-18) per ply through the thickness with the top face at depth z,
% other fields the same at every depth (old GUI solidFieldColour).
% Module: gui (private)  |  used by: plvSolid
r = m.res; Res = pr.Res; N = numel(Res.X); n = numel(r.L.t); f = ternary(s.field == 22,1,s.field); V = Sd.V; F = Sd.F;
if isfield(Res,'quad') && Res.quad, nodal = @(v) reshape(plateSPR(Res.mesh,v(:)),[],1); else, nodal = @(v) reshape(elem2node(v,Res.nx,Res.ny),[],1); end
if any(f == 12:18)
    C = zeros(size(V,1),1); zi = r.R.z;
    for k = 1:n
        C((2*k - 2)*N + (1:N)) = nodal(plateFieldAtZ(pr.Rec,r.R,f,zi(k),k)); C((2*k - 1)*N + (1:N)) = nodal(plateFieldAtZ(pr.Rec,r.R,f,zi(k + 1),k));
    end
    zc = zi(end); if ~isempty(s.solidZ), zc = min(max(s.solidZ,zi(1)),zi(end)); end; nt = nnz(~Sd.wall)/2;
    V = [V; V(end - N + 1:end,:)]; F(1:nt,:) = F(1:nt,:) + N; C = [C; nodal(plateFieldAtZ(pr.Rec,r.R,f,zc))];
    info = plateFieldInfo(f); ttl = sprintf('%s through the plies, top at z = %.3g mm | %s',info.name,zc,ttl);
else
    Cn = plvValues(pr,f,s,true); C = Cn(Sd.node); ttl = sprintf('%s (same at every depth) | %s',plvTitle(f,s),ttl);
end
patch(ax,'Faces',F,'Vertices',V,'FaceVertexCData',C,'FaceColor','interp','EdgeColor',[.3 .3 .3],'EdgeAlpha',0.2);
info = plateFieldInfo(f); colormap(ax,plvColormap(f,ternary(s.bands,12,256))); clim(ax,plvLimits(f,C,pr,r.L,s.cs));
cb = colorbar(ax); cb.Label.String = sprintf('%s [%s]',info.name,info.unit); cb.Label.Interpreter = 'none';
end
