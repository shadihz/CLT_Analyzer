function pr = plateEigen(pr,m)
% PLATEEIGEN  natural frequencies or linear buckling of the plate (old GUI runModal, runBuckling); pr.eig: kind, X, Y, W, titles,
% val, nrigid, ref, F (faces of a general mesh), I.
% Module: gui (private)  |  used by: modelPlateSolve
P = pr.P; r = m.res; P.analysis = pr.kind; P.nmodes = max(1,round(m.plate.nmodes));
if strcmp(pr.kind,'modal') && P.I(1) <= 0, error('Densities are missing (rho = 0): set rho [kg/m3] in the materials table.'); end
tic; Res = plateRunMesh(P); pr.tt = toc; F = []; if isfield(Res,'quad') && Res.quad, F = Res.mesh.quads; end
if strcmp(pr.kind,'modal')
    Mo = Res.modal; if isempty(Mo.f), error('No elastic modes found (check constraints).'); end
    ti = arrayfun(@(k) sprintf('Mode %d: f = %.2f Hz (%s)',k,Mo.f(k),Mo.type{k}),1:numel(Mo.f),'UniformOutput',false);
    pr.eig = struct('kind','modal','X',Res.X,'Y',Res.Y,'W',Mo.W,'titles',{ti},'val',Mo.f,'nrigid',Mo.nrigid,'ref',[],'F',F);
else
    Res.tt = pr.tt; Res.sig = plateSig(m,P); pr.Res = Res; pr.Rec = []; if isempty(P.zones), pr.Rec = plateRecover(Res,r.R,r.L,r.F,P.NM); end; Bk = Res.buck;
    if isempty(Bk.lambda)
        error(['No buckling mode for this reference load: the in-plane prestress is tensile everywhere ' ...
            '(or zero). Apply compression / shear, or reverse the load direction.']);
    end
    ti = arrayfun(@(k) sprintf('Buckling mode %d: load factor = %.4g',k,Bk.lambda(k)),1:numel(Bk.lambda),'UniformOutput',false);
    pr.eig = struct('kind','buckle','X',Res.X,'Y',Res.Y,'W',Bk.W,'titles',{ti},'val',Bk.lambda,'nrigid',0,'ref',Bk.N0ext,'F',F);
end
pr.eig.I = plateInertia(r.R,r.L,r.M); pr.P = P; pr.sig = plateSig(m,P);
end
