function [P,grew] = adaptMeshQ(kind,P,m,eta,etaG,target,o)
% Module: plate (private)  |  used by: plateMeshAdaptQ
% next mesh of an adaptive round on a general mesh (kind 1 free outline, 2 four-sided plate, 3 exact hole / notch mesh) from the
% element errors eta (plateErrorQ); grew = false when the element limit o.maxEl allows no larger mesh.
% shortcut: convergence order p = 1 also on 9-node meshes (refines more than needed there); use p = 2 if 9-node rounds get slow
switch kind
    case 1      % Zienkiewicz-Zhu 1987 eqs. 24-26: permissible element error e_m, new size h / (eta / e_m), change limited to [1/4, 2]
        h = sqrt(4*m.area/sqrt(3)); em = target*sqrt(sum(eta.^2)/etaG^2/m.E); hn = h.*min(2,max(0.25,em./eta));
        nP = sum(m.area./(sqrt(3)/4*hn.^2)); lim = nP > o.maxEl;
        if lim, hn = hn*sqrt(nP/o.maxEl); end
        grew = ~lim || o.maxEl > 1.1*m.E; P.triField = [m.xc m.yc hn]; P.tri(1) = max(hn);
    case 2      % each column / row of the parameter grid gets an equal share of the error, as on the rectangular grid
        if ~isfield(P,'st') || isempty(P.st), P.st = {linspace(0,1,P.map(1) + 1),linspace(0,1,P.map(2) + 1)}; end
        n0 = P.map(1:2); n = adaptCount(n0,@prod,etaG,target,o.maxEl); grew = prod(n) > prod(n0);
        P.st = adaptLines(P.st,reshape(eta.^2,n0(1),n0(2)),n,o.ratio); P.map = n;
    otherwise   % element counts per sector and radial layers scaled, the radial grading kept
        nelF = @(n) (2*n(1) + (1 + (P.cut(1,1) == 2))*n(2))*n(3); n0 = P.map(1:3);
        n = adaptCount(n0,nelF,etaG,target,o.maxEl); grew = nelF(n) > nelF(n0); P.map(1:3) = n;
end
end
