function t = adaptLines(t,e2,n,ratio)
% Module: plate (private)  |  used by: plateMeshAdapt, adaptMeshQ
% node lines t = {xs, ys} of a structured mesh regraded so that every column (row) of elements gets the same share of the error;
% e2 = squared element errors (nx x ny, element (i,j) = i + (j-1)*nx), n = new element counts, ratio = largest / smallest size
ce = {sum(e2,2),sum(e2,1)};
for k = 1:2
    rho = ce{k}(:)'.^(1/3)./diff(t{k});              % equal error per element: size ~ (error density)^(-1/3)
    if max(rho) > 0, rho = max(rho,max(rho)/ratio); else, rho = ones(size(rho)); end
    t{k} = equiLines(t{k},rho,n(k));
end
end
